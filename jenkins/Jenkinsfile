pipeline {
  agent { label 'docker-aws-linux' }
  options {
    timestamps()
    disableConcurrentBuilds()
    buildDiscarder(logRotator(numToKeepStr: '20'))
  }
  tools {
    jdk 'JDK17'
    maven 'Maven-3.9'
  }
  environment {
    AWS_REGION = 'ap-south-1'
    ECR_REGISTRY = '116129308996.dkr.ecr.ap-south-1.amazonaws.com'
    ECR_PREFIX = 'flight-reservation'
    GITOPS_BRANCH = 'main'
  }
  stages {
    stage('Checkout') {
      steps {
        checkout scm
        script { env.IMAGE_TAG = "${env.BUILD_NUMBER}-${env.GIT_COMMIT.take(7)}" }
      }
    }
    stage('Unit tests and quality analysis') {
      steps {
        sh '''#!/bin/bash
          set -euo pipefail
          (cd FlightReservationApplication && mvn -B clean verify)
          (cd FlightCheckInApplication && mvn -B clean verify)
          docker run --rm -v "$PWD/frontend:/workspace" -w /workspace node:22-alpine sh -lc 'npm ci && npm run lint && npm run test:coverage && npm run build'
        '''
      }
    }
    stage('SonarQube') {
      steps {
        script {
          def scannerHome = tool 'SonarScanner'
          withEnv(["SONAR_SCANNER_HOME=${scannerHome}"]) {
            withSonarQubeEnv('SonarQube') {
              sh '''#!/bin/bash
                set -euo pipefail
                "$SONAR_SCANNER_HOME/bin/sonar-scanner" \
                -Dsonar.projectKey=abhayt7_flight-repo \
                -Dsonar.organization=abhayt7 \
                -Dsonar.host.url=https://sonarcloud.io \
                -Dsonar.token="$SONAR_AUTH_TOKEN" \
                -Dsonar.sources=FlightReservationApplication/src/main,FlightCheckInApplication/src/main,frontend/src \
                -Dsonar.java.binaries=FlightReservationApplication/target/classes,FlightCheckInApplication/target/classes \
                -Dsonar.coverage.jacoco.xmlReportPaths=FlightReservationApplication/target/site/jacoco/jacoco.xml,FlightCheckInApplication/target/site/jacoco/jacoco.xml \
                -Dsonar.javascript.lcov.reportPaths=frontend/coverage/lcov.info \
                -Dsonar.sourceEncoding=UTF-8
              '''
            }
          }
        }
      }
    }
    stage('Quality Gate') {
      steps {
        withCredentials([string(
          credentialsId: 'sonarcloud-token',
          variable: 'SONAR_TOKEN'
        )]) {
          sh '''#!/bin/bash
            set -euo pipefail

            REPORT=".scannerwork/report-task.txt"
            test -f "$REPORT"

            CE_TASK_ID="$(sed -n 's/^ceTaskId=//p' "$REPORT")"
            if [ -z "$CE_TASK_ID" ]; then
              echo "SonarCloud Compute Engine task ID not found."
              exit 1
            fi

            echo "Waiting for SonarCloud analysis..."

            ANALYSIS_ID=""
            for attempt in $(seq 1 60); do
              TASK_JSON="$(curl -fsS \
                -H "Authorization: Bearer ${SONAR_TOKEN}" \
                --get --data-urlencode "id=${CE_TASK_ID}" \
                https://sonarcloud.io/api/ce/task)"

              TASK_STATUS="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["task"]["status"])' <<< "$TASK_JSON")"

              echo "SonarCloud task status: ${TASK_STATUS}"

              if [ "$TASK_STATUS" = "SUCCESS" ]; then
                ANALYSIS_ID="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["task"]["analysisId"])' <<< "$TASK_JSON")"
                break
              elif [ "$TASK_STATUS" = "FAILED" ] || [ "$TASK_STATUS" = "CANCELED" ]; then
                echo "SonarCloud analysis failed."
                exit 1
              fi

              sleep 10
            done

            if [ -z "$ANALYSIS_ID" ]; then
              echo "Timed out waiting for SonarCloud analysis."
              exit 1
            fi

            QG_JSON="$(curl -fsS \
              -H "Authorization: Bearer ${SONAR_TOKEN}" \
              --get --data-urlencode "analysisId=${ANALYSIS_ID}" \
              https://sonarcloud.io/api/qualitygates/project_status)"

            QG_STATUS="$(python3 -c 'import json,sys; print(json.load(sys.stdin)["projectStatus"]["status"])' <<< "$QG_JSON")"

            echo "SonarCloud Quality Gate: ${QG_STATUS}"

            if [ "$QG_STATUS" != "OK" ]; then
              echo "Quality Gate did not pass."
              exit 1
            fi

            echo "SonarCloud Quality Gate passed."
          '''
        }
      }
    }
    stage('Build images') {
      steps {
        sh '''#!/bin/bash
          set -euo pipefail
          docker build -t ${ECR_REGISTRY}/${ECR_PREFIX}/frontend:${IMAGE_TAG} frontend
          docker build -t ${ECR_REGISTRY}/${ECR_PREFIX}/reservation:${IMAGE_TAG} FlightReservationApplication
          docker build -t ${ECR_REGISTRY}/${ECR_PREFIX}/checkin:${IMAGE_TAG} FlightCheckInApplication
        '''
      }
    }
    stage('Trivy image scan') {
      steps {
        sh '''#!/bin/bash
          set -euo pipefail
          trivy image --exit-code 1 --severity HIGH,CRITICAL ${ECR_REGISTRY}/${ECR_PREFIX}/frontend:${IMAGE_TAG}
          trivy image --exit-code 1 --severity HIGH,CRITICAL ${ECR_REGISTRY}/${ECR_PREFIX}/reservation:${IMAGE_TAG}
          trivy image --exit-code 1 --severity HIGH,CRITICAL ${ECR_REGISTRY}/${ECR_PREFIX}/checkin:${IMAGE_TAG}
        '''
      }
    }
    stage('Push to ECR') {
      steps {
        sh '''#!/bin/bash
          set -euo pipefail
          aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${ECR_REGISTRY}
          docker push ${ECR_REGISTRY}/${ECR_PREFIX}/frontend:${IMAGE_TAG}
          docker push ${ECR_REGISTRY}/${ECR_PREFIX}/reservation:${IMAGE_TAG}
          docker push ${ECR_REGISTRY}/${ECR_PREFIX}/checkin:${IMAGE_TAG}
        '''
      }
    }
    stage('Update GitOps repository') {
      steps {
        withCredentials([usernamePassword(
          credentialsId: 'github-write-token',
          usernameVariable: 'GIT_USERNAME',
          passwordVariable: 'GIT_TOKEN'
        )]) {
          sh '''#!/bin/bash
            set -euo pipefail

            ASKPASS="$(mktemp)"
            trap 'rm -f "$ASKPASS"' EXIT

            cat > "$ASKPASS" <<'EOF'
#!/bin/sh
case "$1" in
  *Username*) printf '%s\n' "$GIT_USERNAME" ;;
  *Password*) printf '%s\n' "$GIT_TOKEN" ;;
esac
EOF

            chmod 700 "$ASKPASS"
            export GIT_ASKPASS="$ASKPASS"
            export GIT_TERMINAL_PROMPT=0

            sed -i -E "s#^  repository:.*#  repository: ${ECR_REGISTRY}/${ECR_PREFIX}/frontend#; s#^  tag:.*#  tag: \"${IMAGE_TAG}\"#" helm/frontend/values.yaml

            sed -i -E "s#^  repository:.*#  repository: ${ECR_REGISTRY}/${ECR_PREFIX}/reservation#; s#^  tag:.*#  tag: \"${IMAGE_TAG}\"#" helm/reservation/values.yaml

            sed -i -E "s#^  repository:.*#  repository: ${ECR_REGISTRY}/${ECR_PREFIX}/checkin#; s#^  tag:.*#  tag: \"${IMAGE_TAG}\"#" helm/checkin/values.yaml

            git config user.name 'jenkins-ci'
            git config user.email 'jenkins-ci@users.noreply.github.com'

            git add helm/frontend/values.yaml helm/reservation/values.yaml helm/checkin/values.yaml

            if git diff --cached --quiet; then
              echo "No GitOps changes to commit."
            else
              git commit -m "Deploy flight reservation ${IMAGE_TAG} [skip ci]"
              git push https://github.com/abhayt7/flight-repo.git HEAD:${GITOPS_BRANCH}
            fi
          '''
        }
      }
    }
  }
  post {
    always {
      sh 'docker image prune -f || true'
      cleanWs()
    }
    success { echo 'CI passed; immutable images were pushed and GitOps values were updated.' }
    failure { echo 'Pipeline failed. Review the first failing stage and its logs.' }
  }
}

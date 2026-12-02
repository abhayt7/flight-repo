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
    ECR_REGISTRY = 'REPLACE_WITH_ACCOUNT_ID.dkr.ecr.ap-south-1.amazonaws.com'
    ECR_PREFIX = 'flight-reservation'
    GITOPS_REPO = 'git@github.com:REPLACE_ORG/flight-reservation-gitops.git'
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
        sh '''
          set -euo pipefail
          (cd FlightReservationApplication && mvn -B clean verify)
          (cd FlightCheckInApplication && mvn -B clean verify)
          docker run --rm -v "$PWD/frontend:/workspace" -w /workspace node:22-alpine sh -lc 'npm ci && npm run lint && npm run build' 
        '''
      }
    }
    stage('SonarQube') {
      steps {
        withSonarQubeEnv('SonarQube') {
          sh '''
            set -euo pipefail
            (cd FlightReservationApplication && mvn -B sonar:sonar -Dsonar.projectKey=flight-reservation-api)
            (cd FlightCheckInApplication && mvn -B sonar:sonar -Dsonar.projectKey=flight-checkin-api)
          '''
        }
      }
    }
    stage('Quality Gate') {
      steps {
        timeout(time: 10, unit: 'MINUTES') {
          waitForQualityGate abortPipeline: true
        }
      }
    }
    stage('Build images') {
      steps {
        sh '''
          set -euo pipefail
          docker build -t ${ECR_REGISTRY}/${ECR_PREFIX}/frontend:${IMAGE_TAG} frontend
          docker build -t ${ECR_REGISTRY}/${ECR_PREFIX}/reservation:${IMAGE_TAG} FlightReservationApplication
          docker build -t ${ECR_REGISTRY}/${ECR_PREFIX}/checkin:${IMAGE_TAG} FlightCheckInApplication
        '''
      }
    }
    stage('Trivy image scan') {
      steps {
        sh '''
          set -euo pipefail
          trivy image --exit-code 1 --severity HIGH,CRITICAL ${ECR_REGISTRY}/${ECR_PREFIX}/frontend:${IMAGE_TAG}
          trivy image --exit-code 1 --severity HIGH,CRITICAL ${ECR_REGISTRY}/${ECR_PREFIX}/reservation:${IMAGE_TAG}
          trivy image --exit-code 1 --severity HIGH,CRITICAL ${ECR_REGISTRY}/${ECR_PREFIX}/checkin:${IMAGE_TAG}
        '''
      }
    }
    stage('Push to ECR') {
      steps {
        sh '''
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
        sshagent(credentials: ['gitops-deploy-key']) {
          sh '''
            set -euo pipefail
            rm -rf gitops
            git clone --depth 1 --branch ${GITOPS_BRANCH} ${GITOPS_REPO} gitops
            sed -i -E "s#^  repository:.*#  repository: ${ECR_REGISTRY}/${ECR_PREFIX}/frontend#; s#^  tag:.*#  tag: \\\"${IMAGE_TAG}\\\"#" gitops/helm/frontend/values.yaml
            sed -i -E "s#^  repository:.*#  repository: ${ECR_REGISTRY}/${ECR_PREFIX}/reservation#; s#^  tag:.*#  tag: \\\"${IMAGE_TAG}\\\"#" gitops/helm/reservation/values.yaml
            sed -i -E "s#^  repository:.*#  repository: ${ECR_REGISTRY}/${ECR_PREFIX}/checkin#; s#^  tag:.*#  tag: \\\"${IMAGE_TAG}\\\"#" gitops/helm/checkin/values.yaml
            cd gitops
            git config user.name 'jenkins-ci'
            git config user.email 'jenkins-ci@users.noreply.github.com'
            git add helm/*/values.yaml
            git commit -m "Deploy flight reservation ${IMAGE_TAG} [skip ci]"
            git push origin HEAD:${GITOPS_BRANCH}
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

# Jenkins setup

## Jenkins agent requirements

Create a Linux agent with label `docker-aws-linux` and install:

- JDK 17 and Maven 3.9 (configure Jenkins tools exactly as `JDK17` and `Maven-3.9`)
- Docker Engine/BuildKit and permission for the Jenkins agent to use the Docker daemon
- AWS CLI v2, Trivy, Git, `jq`, and OpenSSH client
- SSH Agent plugin support

The frontend lint/build runs in a disposable Node 22 container, so Node does not need to be installed on the agent. The agent needs outbound access to Maven Central, npm registry, SonarQube, ECR and the GitOps Git server.

## Jenkins plugins and global configuration

- Pipeline, Git, Credentials Binding, SSH Agent, Workspace Cleanup
- SonarQube Scanner for Jenkins / Quality Gate support
- Configure SonarQube server name exactly `SonarQube` and its webhook to Jenkins `/sonarqube-webhook/`.
- Configure JDK tool `JDK17` and Maven tool `Maven-3.9`.
- Create SSH private-key credential ID `gitops-deploy-key` with write access only to the separate GitOps repository.

## AWS access

Prefer an IAM instance profile / workload role attached to the Jenkins agent. Do not put AWS access keys in the Jenkinsfile. Apply the policy in `iam-policy-ecr-push.json` after replacing the account ID. Terraform must already have created the three ECR repositories.

## Pipeline setup

1. Push this repository to GitHub/GitLab and create a Multibranch Pipeline or Pipeline-from-SCM job using the root `Jenkinsfile`.
2. Create a separate private Git repository from the contents of `../gitops-repository/`.
3. Update the root Jenkinsfile and `jenkins/Jenkinsfile` placeholders for `ECR_REGISTRY` and `GITOPS_REPO`.
4. Configure the GitOps repository SSH deploy key in Jenkins as `gitops-deploy-key`.
5. Configure the GitOps repo's Helm values with the private RDS endpoint, domain, and secret name before the first sync.
6. Add a GitHub webhook pointing to Jenkins and protect the main branch. For production, make the GitOps update a reviewed pull request instead of direct push.

The pipeline runs Maven verification, frontend lint/build, SonarQube analysis and quality gate, builds three immutable images, scans with Trivy, pushes to ECR, and updates the separate GitOps repository. Argo CD performs the deployment; Jenkins does not run `kubectl set image`.

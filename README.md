# Flight Reservation System – End-to-End DevOps Project

## Project Overview

This project demonstrates an end-to-end DevOps implementation of a Flight Reservation System using AWS, Docker, Kubernetes, Terraform, Jenkins, GitOps, and monitoring tools.

The application consists of a React frontend, two Spring Boot backend services, and a MySQL database.

The objective is to automate infrastructure provisioning, application builds, containerization, security scanning, continuous integration, continuous deployment, and monitoring.

## Application Architecture

| Component | Technology | Responsibility |
|---|---|---|
| Frontend | React 19, Vite | User interface |
| Reservation API | Java 17, Spring Boot 3.3.5 | Flight search, bookings and user management |
| Check-in API | Java 17, Spring Boot 3.3.5 | Flight check-in |
| Database | MySQL 8 | Persistent application data |
| Database migrations | Flyway | Schema version management |

## DevOps Technology Stack

| Category | Technology |
|---|---|
| Source Control | Git, GitHub |
| Build | Maven, npm |
| Containerization | Docker |
| Container Orchestration | Kubernetes, AWS EKS |
| Infrastructure as Code | Terraform |
| Container Registry | AWS ECR |
| Cloud Provider | AWS |
| CI/CD | Jenkins |
| Code Quality | SonarQube |
| Image Security | Trivy |
| Package Management | Helm |
| GitOps | Argo CD |
| Monitoring | Prometheus, Grafana |
| Cloud Monitoring | AWS CloudWatch |
| Secrets Management | AWS Secrets Manager |
| Networking | VPC, ALB/NLB, NGINX Ingress |
| TLS | cert-manager, Let's Encrypt |

## Target AWS Architecture

The infrastructure is designed for the AWS Mumbai region (ap-south-1).

- Custom VPC with public and private subnets across two Availability Zones.
- Internet Gateway and NAT Gateway.
- Amazon EKS managed Kubernetes cluster.
- EKS managed worker nodes.
- Amazon ECR repositories for three application images.
- Private Amazon RDS MySQL database.
- AWS Secrets Manager for application credentials.
- Kubernetes Ingress for application routing.
- Prometheus and Grafana for observability.
- CloudWatch for AWS infrastructure monitoring.

## CI/CD Pipeline

The Jenkins pipeline automates the following stages:

1. Checkout application source code from GitHub.
2. Compile and test both Spring Boot applications.
3. Install frontend dependencies.
4. Run frontend linting and production build.
5. Perform SonarQube code analysis.
6. Build Docker images.
7. Scan images using Trivy.
8. Push immutable image tags to Amazon ECR.
9. Update image tags in a separate GitOps repository.
10. Argo CD detects the changes and deploys the new versions to EKS.

## Deployment Workflow

```text
Developer
   |
   v
GitHub Application Repository
   |
   v
Jenkins CI Pipeline
   |
   +--> Maven Tests
   +--> Frontend Build
   +--> SonarQube
   +--> Trivy Scan
   |
   v
Docker Images
   |
   v
Amazon ECR
   |
   v
GitOps Repository
   |
   v
Argo CD
   |
   v
Amazon EKS
   |
   +--> Frontend
   +--> Reservation API
   +--> Check-in API
   |
   v
Amazon RDS MySQL
```

## Repository Structure

```text
flight-reservation-system/
|
+-- frontend/
|   +-- src/
|   +-- Dockerfile
|   +-- nginx.conf
|   +-- package.json
|
+-- FlightReservationApplication/
|   +-- src/
|   +-- pom.xml
|   +-- Dockerfile
|
+-- FlightCheckInApplication/
|   +-- src/
|   +-- pom.xml
|   +-- Dockerfile
|
+-- database/
|   +-- init.sql
|   +-- rds-bootstrap.sql.example
|
+-- deploy/
|   +-- local/
|       +-- docker-compose.yml
|
+-- terraform/
|   +-- bootstrap-state/
|   +-- network.tf
|   +-- iam-eks.tf
|   +-- data.tf
|   +-- variables.tf
|
+-- kubernetes/
|   +-- base/
|
+-- helm/
|   +-- frontend/
|   +-- reservation/
|   +-- checkin/
|
+-- jenkins/
|   +-- Jenkinsfile
|
+-- argocd/
|
+-- monitoring/
|
+-- scripts/
|
+-- docs/
|
+-- README.md
```

## Local Development Prerequisites

- Git
- Docker Desktop
- Docker Compose
- Java 17
- Maven 3.9+
- Node.js 22
- npm

## Run Locally

Clone the repository:

```bash
git clone https://github.com/abhayt7/flight-repo.git
cd flight-repo
```

Create your local environment file:

```bash
cp .env.example .env
```

Generate a secure JWT signing key:

```bash
openssl rand -hex 32
```

Update `.env` with unique local-only passwords and the generated JWT secret.

Validate Docker Compose:

```bash
docker compose --env-file .env \
-f deploy/local/docker-compose.yml config
```

Build the containers:

```bash
docker compose --env-file .env \
-f deploy/local/docker-compose.yml build
```

Start the application:

```bash
docker compose --env-file .env \
-f deploy/local/docker-compose.yml up -d
```

Verify containers:

```bash
docker compose --env-file .env \
-f deploy/local/docker-compose.yml ps
```

Access the application:

```text
http://localhost:8088
```

## AWS Infrastructure Provisioning

Terraform provisions:

- VPC and networking
- Public and private subnets
- NAT Gateway
- IAM roles and policies
- EKS cluster and managed node group
- ECR repositories
- Private RDS MySQL

Validate the Terraform configuration before provisioning:

```bash
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan -var-file=dev.tfvars
```

Review the plan and estimated costs before applying.

## Kubernetes Deployment

The application is deployed using Kubernetes Deployments and Services.

Key capabilities:

- Separate deployments for frontend and backend services.
- Health checks and readiness probes.
- CPU and memory resource requests and limits.
- Horizontal Pod Autoscaling.
- Network policies.
- Rolling updates and rollback.
- Ingress-based routing.

## Monitoring and Observability

Prometheus collects application and cluster metrics.

Grafana provides dashboards for:

- CPU and memory usage.
- Pod health.
- Application availability.
- Request and application metrics.
- Kubernetes resource utilization.

CloudWatch provides AWS infrastructure and application log monitoring.

## Security Practices

- Store secrets outside Git.
- Use IAM roles instead of long-lived AWS access keys where possible.
- Use private RDS networking.
- Enable ECR image scanning.
- Scan Docker images using Trivy.
- Use HTTPS and TLS certificates.
- Apply Kubernetes RBAC and NetworkPolicies.
- Avoid running application containers as root.
- Use immutable image tags.
- Restrict public access to AWS infrastructure.

## Operational Validation

The project will be considered validated only after:

- Both backend applications build and pass tests.
- Frontend production build succeeds.
- All Docker containers run successfully.
- Registration, login, booking and check-in work.
- Database migrations succeed.
- Terraform validation and AWS deployment succeed.
- Kubernetes workloads become healthy.
- Jenkins pipeline completes successfully.
- Argo CD synchronization succeeds.
- Prometheus targets report healthy status.
- Grafana dashboards display metrics.
- Deployment rollback is tested.
- Database backup and restoration are tested.

## Important Note

This is a production-style DevOps learning project. A successful deployment alone does not establish production readiness. Security, availability, performance, recovery, database consistency, and cost controls must be independently verified.

AWS resources such as EKS, NAT Gateway, EC2, RDS and load balancers incur charges. Review costs before provisioning and clean up learning infrastructure after completing the exercises.

---

**Maintained by:** Abhay Tarone

**Project:** Flight Reservation System – AWS DevOps Implementation

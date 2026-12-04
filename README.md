<<<<<<< HEAD
# Flight Reservation System — DevOps Practice Project

This is an implementation workspace built from the Flight Reservation System ZIP supplied for this exercise. It retains the original React frontend and two Spring Boot backend services, then adds repeatable local container deployment and a learning path for AWS EKS, Terraform, Helm, Jenkins, Argo CD and monitoring.

## Actual application components

- `frontend/` — React 19 + Vite frontend
- `FlightReservationApplication/` — Java 17 / Spring Boot reservation API
- `FlightCheckInApplication/` — Java 17 / Spring Boot check-in API
- `database/` — Flyway migrations and RDS bootstrap example

This is one frontend plus two backend services. Do not describe it as five independently deployed microservices unless you add and verify more services.

## Start locally on Ubuntu with Docker

1. Install Docker Engine and the Docker Compose plugin. Verify `docker --version` and `docker compose version`.
2. From the repository root:

```bash
cp .env.example .env
openssl rand -hex 32
```

3. Put the generated random value into `JWT_SECRET` in `.env`; set unique local-only MySQL root and application passwords. Do not use credentials from the original ZIP.
4. Validate and start:

```bash
docker compose --env-file .env -f deploy/local/docker-compose.yml config
docker compose --env-file .env -f deploy/local/docker-compose.yml build
docker compose --env-file .env -f deploy/local/docker-compose.yml up -d
```

5. Open **http://localhost:8088**. Check status and logs:

```bash
docker compose --env-file .env -f deploy/local/docker-compose.yml ps
docker compose --env-file .env -f deploy/local/docker-compose.yml logs -f reservation checkin frontend mysql
```

6. Test the actual user flow in the browser: register, login, add/search flights, book a flight, view booking, download ticket, then check in with the booking ID.

Stop without deleting local database data:

```bash
docker compose --env-file .env -f deploy/local/docker-compose.yml down
```

Delete local database data only when you intentionally want a clean reset:

```bash
docker compose --env-file .env -f deploy/local/docker-compose.yml down -v
```

## What was added or changed

- Externalized database and JWT signing secrets to environment variables; removed the hardcoded default admin login.
- Added Flyway migrations and set Hibernate to validate the schema rather than silently altering it.
- Added Spring Boot Actuator health and Prometheus endpoints.
- Tightened user profile and booking ownership checks and prevented password hashes from being serialized in API responses.
- Added multi-stage, non-root backend Docker images.
- Added a production Nginx frontend image with same-origin reverse proxying to both APIs.
- Added Docker Compose for the complete local stack.
- Added Terraform for VPC, private EKS worker nodes, ECR and private RDS.
- Added Kubernetes base manifests and three Helm charts.
- Added a Jenkins CI pipeline that builds, tests, scans and pushes immutable ECR images, then updates a separate GitOps repository.
- Added Argo CD application definitions and Prometheus/Grafana installation material.

## Deployment stages

1. Local Compose and end-to-end application validation.
2. Review/fix business-logic and authentication issues; verify Flyway migrations against the actual MySQL schema.
3. Terraform state bootstrap, then AWS infrastructure plan/apply.
4. RDS schema/user bootstrap and AWS Secrets Manager setup.
5. EKS add-ons: Metrics Server, Nginx Ingress, cert-manager and Argo CD.
6. ECR build/push through Jenkins and image promotion through GitOps.
7. Prometheus/Grafana/Alertmanager and alert verification.
8. Failure injection, rollback, backup/restore, load and security tests.

## Critical security notice

The original archive included hardcoded database passwords, a hardcoded JWT signing key, environment secrets, public IP addresses and old Jenkins/SonarQube setup values. Those were removed from this clean copy and replaced with environment-variable configuration. If any original values are real or were ever active, rotate them immediately and remove them from the original Git history. The old archive should not be pushed to a public repository unchanged.

## Production-readiness caveats

This is a practical engineering lab baseline, not a certification that the supplied application is production-safe. The application source itself still needs code-level review and functional testing. In particular:

- Confirm the Flyway schema matches Hibernate's generated naming/types using a clean MySQL database.
- Review booking/seat allocation concurrency, transaction boundaries and validation.
- Review JWT expiry, signing algorithm/key handling and role authorization in the reservation service.
- The check-in service now validates JWTs through a filter, but the end-to-end authorization flow must be tested with real booking tokens.
- Keep the RDS instance private. Create the `checkin_db` schema and least-privilege DB user using a trusted host inside the VPC; see `database/rds-bootstrap.sql.example`.
- Keep AWS Secrets Manager values out of Git. The helper script syncs a Secrets Manager JSON secret to a Kubernetes Secret; for larger production environments, use External Secrets Operator or the Secrets Store CSI Driver with workload identity.
- The Terraform dev stack uses one NAT Gateway, two small EKS worker nodes and single-AZ small RDS. It incurs ongoing AWS charges and is not a high-availability production topology. Review costs and destroy it when finished.
- The EKS cluster version is set to 1.37 based on the current AWS supported-version page. Check AWS support and provider compatibility again before applying.
- The Jenkins agent must have Docker, AWS CLI v2, Trivy, Git, JDK 17, Maven 3.9, and SSH-agent support. Its AWS identity needs ECR push permissions. Configure SonarQube in Jenkins as `SonarQube` and tools as `JDK17` and `Maven-3.9`.
- Create a separate private GitOps repository using the contents of `gitops-repository/`; configure its SSH deploy key in Jenkins as `gitops-deploy-key` and register its repository credentials in Argo CD.

## Validation status

The ZIP contents and generated configuration files were inspected. YAML and Docker Compose files parse as YAML. This environment does not have Docker, Maven, Terraform or Helm installed, so image builds, Java compilation, Terraform validation/plan, Helm rendering, AWS deployment and browser-level business-flow tests have **not** been executed here. Run those checks on your Ubuntu workstation before treating the deployment as verified.

For the AWS phase, see `terraform/README.md`, `docs/production-deployment-flow.md`, `docs/operations-runbook.md`, `kubernetes/README.md`, and `monitoring/README.md`. The current EKS version default is 1.37; AWS lists it under standard support as of this project date. Check the lifecycle page before applying because support windows change: https://docs.aws.amazon.com/eks/latest/userguide/kubernetes-versions.html
=======
# flight-repo
>>>>>>> 6830fc523fb85f660e691d26dbc56744ac1e6bad

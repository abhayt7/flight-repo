# Implementation status and acceptance checklist

## Included in this workspace

- Original React/Vite frontend and two Spring Boot services retained.
- Externalized DB credentials and JWT signing key; removed hardcoded default admin credentials.
- Added user/booking ownership checks and prevented password hashes from being serialized in API responses.
- Flyway schema migrations added for the reservation and check-in schemas.
- Actuator and Prometheus registry dependencies added.
- Multi-stage Dockerfiles and frontend Nginx reverse proxy added.
- Docker Compose local environment added.
- Terraform dev infrastructure stack added.
- Kubernetes manifests and Helm charts added.
- Jenkins CI-to-ECR and separate GitOps repository update pipeline added.
- Argo CD applications, monitoring values and alert rules added.

## Not yet verified

- Maven compilation and unit tests.
- Flyway migration compatibility with Hibernate-generated schema.
- Frontend npm lint/build and browser workflow.
- Docker image build and Compose runtime.
- Terraform fmt/validate/plan against an AWS account.
- RDS bootstrap and app-secret synchronization.
- Helm lint/template and Kubernetes admission validation.
- Jenkins pipeline execution and GitOps credentials.
- Argo CD sync, ingress TLS issuance, monitoring scrape and alert delivery.

## Acceptance checklist before claiming production deployment

- [ ] Build and run all services locally.
- [ ] Test registration, login, flight CRUD/search, booking, ticket download and check-in.
- [ ] Verify unauthorized and cross-user booking/check-in requests return 401/403.
- [ ] Confirm DB migration on an empty database and upgrade from a previous schema.
- [ ] Run Trivy and remediate HIGH/CRITICAL findings.
- [ ] `terraform fmt -check -recursive`, `terraform validate`, and review `terraform plan`.
- [ ] Confirm RDS has no public access and DB SG allows only private EKS subnets.
- [ ] Configure and verify AWS Secrets Manager integration.
- [ ] `helm lint` and `helm template` for all charts.
- [ ] Confirm EKS pods run non-root and have probes/resources.
- [ ] Confirm rolling deployment, HPA scale-out and rollback.
- [ ] Confirm HTTPS certificate, domain routing and API reverse proxy.
- [ ] Confirm Prometheus targets are UP and Grafana dashboards show application metrics.
- [ ] Run DB backup and restore test.
- [ ] Review AWS bill and destroy lab infrastructure after practice.

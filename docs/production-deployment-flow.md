# Production-style deployment flow

## 1. Developer workflow

1. Developer creates a feature branch and opens a pull request.
2. Jenkins checks out the source and runs Maven verification for both Java services.
3. Jenkins runs frontend `npm ci`, ESLint and Vite production build.
4. SonarQube analyzes both backend projects; the quality gate must pass.
5. Docker builds three versioned images.
6. Trivy scans each image; HIGH/CRITICAL findings fail the pipeline until reviewed/remediated.
7. Jenkins authenticates to ECR using its AWS IAM role and pushes immutable image tags.
8. Jenkins clones the separate GitOps repository, updates image repository/tag values, and pushes a commit.

## 2. Deployment workflow

1. Argo CD watches the GitOps repository.
2. Argo CD detects the image tag change in Helm values.
3. Argo CD renders Helm charts and synchronizes the Kubernetes Deployments/Services/HPA/Ingress/ServiceMonitors.
4. Kubernetes performs rolling updates; startup/readiness/liveness probes gate traffic.
5. Nginx Ingress terminates TLS through cert-manager and routes browser traffic to the frontend Service.
6. The frontend Nginx reverse proxy routes `/api/*` to the reservation Service and `/api/checkin/*` to the check-in Service.
7. Backend services connect to private RDS MySQL schemas. Credentials and the shared JWT signing key are injected from Kubernetes Secrets synced from AWS Secrets Manager.

## 3. Monitoring and response

- Prometheus scrapes Spring Boot Actuator metrics.
- Grafana visualizes application and cluster metrics.
- Alertmanager evaluates rules and should be configured with a secured notification receiver.
- CloudWatch provides AWS control-plane, RDS and infrastructure logs/metrics; configure Container Insights or Fluent Bit for EKS workload logs.
- On alert: inspect `kubectl get pods`, `kubectl describe pod`, `kubectl logs`, recent deployment revisions, node pressure, HPA metrics, RDS connectivity and application traces/logs.

## 4. Rollback

- For a Helm-managed deployment: `helm history <release> -n flight-reservation` then `helm rollback <release> <revision> -n flight-reservation`.
- With Argo CD, revert the GitOps commit to the last known-good image tags and let Argo CD sync. This keeps Git as the source of truth.
- Database schema changes require backward-compatible expand/contract migrations. Rolling back an image does not automatically roll back a database migration.

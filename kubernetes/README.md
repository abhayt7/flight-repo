# Kubernetes deployment notes

1. Create namespace and config:

```bash
kubectl apply -f base/namespace.yaml
kubectl apply -f base/configmap.yaml
```

2. Create the application secret interactively. Use a DB application user, not the RDS master user. The JWT key must be the same value in both services and at least 32 random bytes for HS256:

```bash
kubectl create secret generic flight-app-secrets -n flight-reservation \
  --from-literal=username='YOUR_DB_APP_USER' \
  --from-literal=password='YOUR_DB_APP_PASSWORD' \
  --from-literal=jwt-secret='YOUR_RANDOM_32_BYTE_OR_LONGER_JWT_SECRET'
```

Never commit the Secret object or its values to Git. In a mature AWS deployment, source these values from AWS Secrets Manager using External Secrets Operator or the Secrets Store CSI Driver.

3. Update `base/configmap.yaml` with the real private RDS endpoint and public application domain. The check-in database must exist before the check-in service starts.

4. Update the ECR image references in `base/reservation.yaml`, `base/checkin.yaml`, and `base/frontend.yaml` with immutable build tags. Do not use `latest`.

5. Install EKS add-ons (Ingress Nginx, Metrics Server, cert-manager, Argo CD and CloudWatch Observability):

```bash
AWS_REGION=ap-south-1 EKS_CLUSTER_NAME=flight-reservation-dev ./scripts/install-eks-addons.sh
kubectl apply -f kubernetes/base/clusterissuer-letsencrypt.yaml
kubectl apply -f kubernetes/base/
kubectl get pods,svc,ingress,hpa -n flight-reservation
```

Point your DNS name to the Nginx Ingress Network Load Balancer hostname. Wait for cert-manager to issue the TLS certificate before expecting HTTPS to work. The raw manifests are a learning baseline. The Helm charts in `../helm` are the intended GitOps deployment path.

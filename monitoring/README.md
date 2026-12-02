# Monitoring installation

Create the Grafana admin secret without committing credentials:

```bash
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl create secret generic grafana-admin -n monitoring \
  --from-literal=admin-user='admin' \
  --from-literal=admin-password='REPLACE_WITH_A_STRONG_UNIQUE_PASSWORD'
```

Install the Prometheus Operator stack (pin a chart version for a controlled production release):

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring -f kube-prometheus-stack-values.yaml
kubectl apply -f ../kubernetes/base/servicemonitor.yaml
kubectl apply -f flight-alerts.yaml
```

The backend applications expose `/actuator/prometheus`; the ServiceMonitor selects backend services in `flight-reservation`. Restrict Grafana access using authenticated ingress or port-forward:

```bash
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
```

Do not expose Grafana or Prometheus publicly without authentication and TLS. This practice configuration does not yet provision persistent Prometheus storage or external alert receivers; configure EBS CSI-backed persistence and a secured Slack/email receiver before a production service-level objective is claimed.

#!/usr/bin/env bash
set -euo pipefail

: "${AWS_REGION:=ap-south-1}"
: "${EKS_CLUSTER_NAME:=flight-reservation-dev}"

helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/
helm repo add jetstack https://charts.jetstack.io
helm repo update

kubectl create namespace ingress-nginx --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx \
  -f "$(dirname "$0")/../monitoring/ingress-nginx-values.yaml" \
  --wait --timeout 10m

kubectl create namespace cert-manager --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace cert-manager --set crds.enabled=true --wait --timeout 10m

helm upgrade --install metrics-server metrics-server/metrics-server \
  --namespace kube-system --wait --timeout 5m

kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

if ! aws eks describe-addon --cluster-name "$EKS_CLUSTER_NAME" --addon-name amazon-cloudwatch-observability --region "$AWS_REGION" >/dev/null 2>&1; then
  aws eks create-addon --cluster-name "$EKS_CLUSTER_NAME" --addon-name amazon-cloudwatch-observability --region "$AWS_REGION" --resolve-conflicts OVERWRITE
fi

echo 'Wait for Argo CD and CloudWatch add-on pods, then configure the private GitOps repository credentials and replace repository URLs in argocd/*.yaml.'

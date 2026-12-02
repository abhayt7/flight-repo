#!/usr/bin/env bash
set -euo pipefail
: "${AWS_REGION:=ap-south-1}"
: "${SECRET_ID:?Set SECRET_ID to the Secrets Manager secret containing username, password, and jwt_secret}"
: "${NAMESPACE:=flight-reservation}"
SECRET_JSON="$(aws secretsmanager get-secret-value --region "$AWS_REGION" --secret-id "$SECRET_ID" --query SecretString --output text)"
TMP_FILE="$(mktemp)"
trap 'rm -f "$TMP_FILE"' EXIT
chmod 600 "$TMP_FILE"
printf '%s' "$SECRET_JSON" | jq -er '"username=\(.username)\npassword=\(.password)\njwt-secret=\(.jwt_secret)\nadmin-username=\(.admin_username // "")\nadmin-password=\(.admin_password // "")"' > "$TMP_FILE"
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -
kubectl create secret generic flight-app-secrets \
  --namespace "$NAMESPACE" \
  --from-env-file="$TMP_FILE" \
  --dry-run=client -o yaml | kubectl apply -f -
echo "Updated flight-app-secrets in namespace $NAMESPACE. Secret values were not printed."

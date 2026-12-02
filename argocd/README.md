# Argo CD GitOps setup

1. Install Argo CD in the `argocd` namespace with `scripts/install-eks-addons.sh`.
2. Create a repository credential for the private GitOps repo using Argo CD CLI/UI. Do not commit a repo password or private key in this directory.
3. In the GitOps repository, replace image repository placeholders and configure RDS endpoints/domain in each chart's `values.yaml`.
4. Replace `REPLACE_WITH_GITOPS_REPOSITORY_URL` in `project.yaml` and the three Application manifests.
5. Apply:

```bash
kubectl apply -f argocd/project.yaml
kubectl apply -f argocd/frontend-application.yaml
kubectl apply -f argocd/reservation-application.yaml
kubectl apply -f argocd/checkin-application.yaml
```

6. Check sync and health in the Argo CD UI/CLI. The applications use automated sync, pruning and self-healing. Revert the GitOps commit to roll back to a prior immutable image tag.

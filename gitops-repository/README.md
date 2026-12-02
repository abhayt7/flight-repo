# Flight Reservation GitOps repository

Create a separate private Git repository from this directory's contents. Jenkins updates the immutable image tags in `helm/*/values.yaml`; Argo CD watches this repository and synchronizes the cluster. Replace ECR repository placeholders, RDS endpoint, domain and repository URL before enabling sync.

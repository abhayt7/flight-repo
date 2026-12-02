# AWS infrastructure with Terraform

This Terraform stack creates a VPC with public/private subnets across two AZs, one NAT Gateway, an EKS control plane and managed node group, three immutable ECR repositories, and a private encrypted RDS MySQL instance with automated backups.

## Cost and safety warning

This is a learning/dev baseline, not a zero-cost deployment. EKS control plane, EC2 worker nodes, NAT Gateway, EIP, RDS, storage, load balancers and data transfer can incur charges while idle. The dev configuration uses one NAT Gateway and a small single-AZ RDS instance to limit cost; it is not a highly available production database topology. Review the AWS Pricing Calculator and destroy the stack when finished.

## Prerequisites

- Terraform >= 1.10
- AWS CLI v2
- An AWS IAM identity with permissions to create VPC, IAM, EKS, ECR, RDS, Secrets Manager and EC2 resources
- `kubectl` and `helm`

## Create state bucket first

```bash
cd terraform/bootstrap-state
terraform init
terraform apply -var='state_bucket_name=YOUR_GLOBALLY_UNIQUE_TF_STATE_BUCKET'
```

After it succeeds, copy `backend.tf.example` to `backend.tf`, replace the bucket name, then initialize the main stack with `terraform init -migrate-state`.

## Create infrastructure

```bash
cd ../
cp dev.tfvars.example dev.tfvars
# Set cluster_endpoint_public_access_cidrs to YOUR_PUBLIC_IP/32.
terraform init
terraform fmt -recursive
terraform validate
terraform plan -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
aws eks update-kubeconfig --region ap-south-1 --name flight-reservation-dev
kubectl get nodes
```

Check supported EKS versions before applying; this stack defaults to 1.37, which AWS currently lists as available in standard support. See the AWS EKS lifecycle documentation: https://docs.aws.amazon.com/eks/latest/userguide/kubernetes-versions.html

## Database notes

RDS creates the `flightdb` database. Create the `checkin_db` schema and a least-privilege application user using a secure SQL session from inside the VPC (for example, a temporary SSM-managed administration host). Retrieve the RDS master secret only for this bootstrap task; do not use the master account for application runtime. Store the application username/password in AWS Secrets Manager and create the Kubernetes Secret from that secret through an approved secret-sync workflow.

## Destroy

```bash
terraform destroy -var-file=dev.tfvars
```

Destroying the stack deletes the RDS instance (the dev configuration skips final snapshots) and all associated data. Export backups before destroy if you need the data.

### Bootstrap the check-in schema and runtime credentials

The RDS instance creates `flightdb`; the check-in service needs the separate `checkin_db` schema. From a trusted machine/pod that can reach the private RDS endpoint, connect with the RDS master username and password retrieved from the RDS-managed Secrets Manager secret, then run the statements in `database/rds-bootstrap.sql.example` after replacing its password placeholder. Use a newly generated app password, not the master password.

Create one Secrets Manager JSON secret containing the app DB username/password, shared JWT signing secret, and optional first-run admin credentials. The expected JSON keys are shown in `database/app-secrets-json.example`. Then sync it to Kubernetes without printing its values:

```bash
export SECRET_ID='flight-reservation/dev/app-secrets'
export AWS_REGION='ap-south-1'
./scripts/sync-k8s-secret-from-secrets-manager.sh
```

The script requires AWS CLI, `jq`, and `kubectl`, and creates/updates `flight-app-secrets` in the `flight-reservation` namespace. Rotate the bootstrap administrator password or remove its secret keys after the initial account is created.

## CloudWatch observability

The Terraform node role includes `CloudWatchAgentServerPolicy` for this lab baseline. After the EKS cluster is created, `scripts/install-eks-addons.sh` installs the `amazon-cloudwatch-observability` add-on. Verify its pods and CloudWatch log groups in the AWS console. For a stricter production design, replace node-role permissions with a dedicated EKS Pod Identity association for the CloudWatch agent.

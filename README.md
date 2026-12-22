# terraform-aws-platform

Reusable Terraform for an AWS Kubernetes platform: a production-ready VPC and an EKS cluster, split into modules and composed per environment, with remote state in S3 and CI that checks every change.

**Stack:** Terraform · AWS (VPC, EKS, EC2, IAM, KMS, S3, CloudWatch) · tflint · Checkov · GitHub Actions

## Layout

```
bootstrap/           one-time S3 state bucket (versioned, encrypted, TLS-only, never destroyed)
modules/vpc/         VPC, public + private subnets per AZ, NAT, route tables, flow logs
modules/eks/         EKS control plane, managed node group, KMS secrets encryption, IRSA, add-ons
envs/dev/            small and cheap: 2 AZs, one NAT gateway, spot nodes
envs/prod/           resilient: 3 AZs, NAT per AZ, on-demand nodes, API locked to admin CIDRs
```

## What each module does

| Module | Highlights |
|---|---|
| **vpc** | Public and private subnet per AZ with EKS load-balancer discovery tags; single NAT (dev) or one per AZ (prod); default security group locked down; VPC flow logs to CloudWatch with retention |
| **eks** | Private + optional public API endpoint limited by CIDR; Kubernetes Secrets encrypted with a rotating KMS key; all control-plane logs with retention; OIDC provider for IAM roles for service accounts; managed node group with rolling updates and autoscaler-friendly sizing; core add-ons (VPC CNI, CoreDNS, kube-proxy, Pod Identity) |

## Environments

| | dev | prod |
|---|---|---|
| AZs | 2 | 3 |
| NAT gateways | 1 | 1 per AZ |
| Nodes | t3.medium spot, 1–3 | m6i.large on-demand, 3–6 |
| API access | public | admin CIDRs only |
| Log retention | 30 days | 90 days |

## CI

| Job | Checks |
|---|---|
| `fmt` | `terraform fmt -check -recursive` |
| `validate` | `terraform init -backend=false` and `terraform validate` for bootstrap, dev and prod |
| `tflint` | tflint with the recommended Terraform ruleset across every module |
| `security-scan` | Checkov static analysis; findings are reported in the log without failing the build |

No AWS credentials are needed for CI: nothing is planned or applied against a real account.

## Use it

```bash
# 1. Create the state bucket (once)
cd bootstrap && terraform init && terraform apply

# 2. Deploy an environment
cd ../envs/dev
terraform init -backend-config="bucket=<state_bucket output>"
terraform plan
terraform apply

# 3. Connect kubectl
$(terraform output -raw kubeconfig_command)
```

For prod, set `admin_cidrs` to your office or VPN range before applying.

> **Cost note:** EKS, NAT gateways and EC2 nodes are billed by the hour. Run `terraform destroy` on an environment you are not using.

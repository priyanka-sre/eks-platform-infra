# eks-platform-infra

Terraform for a small AWS EKS platform. Cluster add-ons and apps live in
[eks-platform-gitops](https://github.com/priyanka-sre/eks-platform-gitops).

**Status:** checked in CI with a mocked AWS provider. It has not been applied to a real AWS account,
so the deploy pipeline, ECR push, autoscaling and DNS have never run.

## Architecture

```mermaid
flowchart TB
  dev[Engineer] -->|allowed CIDR| api[EKS API endpoint]
  subgraph vpc[VPC, two AZs]
    subgraph public[Public subnets]
      nat[NAT gateway]
    end
    subgraph private[Private subnets]
      nodes[Managed node group]
    end
  end
  api --- nodes
  nodes --> nat
  gha[GitHub Actions] -->|OIDC, no stored keys| ecr[ECR]
  nodes -->|pull| ecr
```

## Layout

| Path | Contents |
|---|---|
| `bootstrap/` | S3 bucket for Terraform state |
| `modules/vpc/` | VPC, public and private subnets, one NAT gateway |
| `modules/eks/` | Cluster, node group, core add-ons, secrets encryption, control plane logs |
| `modules/ecr/` | Image repository with immutable tags and scan on push |
| `modules/github-oidc/` | IAM role that lets GitHub Actions push images from `main` |
| `modules/pod-identity/` | IAM role for one service account |
| `modules/platform/` | Everything one environment needs, including access for External Secrets, Cluster Autoscaler and ExternalDNS |
| `environments/dev/`, `environments/staging/` | The two environments and their plan tests |
| `app/` | Sample image that the `image` workflow builds and tests |

## Check it without an AWS account

```bash
cd environments/dev
terraform init -backend=false
terraform validate
terraform test
```

## Deploy

This creates resources that AWS bills for, including the EKS control plane, two nodes and a NAT gateway.
Check current AWS pricing first.

```bash
cd bootstrap
terraform init
terraform apply -var state_bucket_name=<globally-unique-name>

cd ../environments/dev
cp backend.hcl.example backend.hcl            # set your bucket name
cp terraform.tfvars.example terraform.tfvars  # set your public IP
terraform init -backend-config=backend.hcl
terraform apply
```

Then install Argo CD by following the gitops repository.

## Destroy

Delete the Argo CD applications first, so Kubernetes removes any load balancers it created. Then:

```bash
cd environments/dev
terraform destroy
```

The state bucket is protected from deletion on purpose.

## Trade-offs for a dev environment

- One NAT gateway, so an AZ failure can cut outbound traffic.
- The API endpoint is public, limited to the CIDRs you list.
- No VPC flow logs, and control plane logs are kept for 7 days.

## Deploy from GitHub Actions

Run `bootstrap/` once by hand, then set these repository variables:

| Variable | Value |
|---|---|
| `TF_STATE_BUCKET` | State bucket name |
| `AWS_PLAN_ROLE_ARN`, `AWS_APPLY_ROLE_ARN` | From the `ci_role_arns` output |
| `PUBLIC_ACCESS_CIDRS` | For example `["203.0.113.10/32"]` |
| `ADMIN_PRINCIPAL_ARNS` | Your IAM user or role, so you can use a cluster that CI created |
| `AWS_ECR_ROLE_ARN` | `github_push_role_arn` from the dev environment |

Add required reviewers to the `dev` and `staging` GitHub environments before using `apply`.
Set `domain_name` to create a Route 53 zone, then point your registrar at the `name_servers` output.

## Not built yet

- A production environment.
- Node provisioning with Karpenter.

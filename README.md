# eks-platform-infra

Terraform for a small AWS EKS platform. Cluster add-ons and apps live in
[eks-platform-gitops](https://github.com/priyanka-sre/eks-platform-gitops).

**Status:** checked in CI with a mocked AWS provider. It has not been applied to a real AWS account.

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
| `environments/dev/` | Dev environment and plan tests |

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

## Not built yet

- A second environment and remote plan or apply from CI.
- A workflow that builds an application image and pushes it to ECR.
- Cluster autoscaling, ingress and DNS.

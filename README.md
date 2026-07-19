# AWS EKS GitOps Platform

> An opinionated, multi-account **Amazon EKS landing zone** provisioned with Terraform and delivered via GitOps — cluster, autoscaling, networking, security guardrails, and Argo CD bootstrap in a single, repeatable apply.

[![Terraform](https://img.shields.io/badge/Terraform-844FBA?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS EKS](https://img.shields.io/badge/AWS-EKS-FF9900?logo=amazonaws&logoColor=white)](https://aws.amazon.com/eks/)
[![Argo CD](https://img.shields.io/badge/Argo%20CD-GitOps-EF7B4D?logo=argo&logoColor=white)](https://argo-cd.readthedocs.io/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## Why this exists

Standing up a production-grade EKS cluster usually means stitching together a dozen
tutorials: the cluster itself, an autoscaler, IAM/IRSA wiring, network policy, an
ingress path, and *then* a delivery mechanism. This repo packages that whole path as
**infrastructure-as-code plus GitOps**, so a new environment is one `terraform apply`
away from a running, self-healing cluster.

It's the pattern I've used to run production EKS for 15–20 microservices across
multiple AWS accounts in financial-services environments.

## Architecture

```
 git push ─▶ CI (build · scan) ─▶ image registry
                                        │
        ┌───────────────────────────────┘
        ▼
   Argo CD  ──sync──▶  Amazon EKS
                          ├─ Karpenter        (on-demand node autoscaling)
                          ├─ IRSA             (per-workload least-privilege IAM)
                          ├─ Calico           (pod-to-pod network policy)
                          ├─ OPA / Gatekeeper (admission policy)
                          └─ Prometheus       (metrics + alerting)
```

## What's inside

| Path | Description |
|------|-------------|
| `infra/terraform/` | The Terraform root + modules: VPC, EKS control plane, node groups / Karpenter, IAM & IRSA, security groups, remote state. |
| `app/` | A sample workload deployed through the GitOps flow to validate the platform end-to-end. |

## Key design decisions

- **Karpenter over Cluster Autoscaler** — faster, bin-packing-aware scaling that
  provisions right-sized nodes on demand instead of scaling fixed node groups.
- **IRSA for workload identity** — every pod that needs AWS access gets a scoped IAM
  role, so no node-wide credentials and no long-lived keys.
- **GitOps as the only path to prod** — the cluster's desired state lives in Git;
  Argo CD reconciles it. No manual `kubectl apply` drift.
- **Remote state + workspaces** — one module, many environments, no copy-paste.

## Quick start

```bash
# 1. Configure backend + variables
cd infra/terraform
cp terraform.tfvars.example terraform.tfvars   # edit region, account, cluster name

# 2. Provision the cluster
terraform init
terraform plan
terraform apply

# 3. Point kubectl at the new cluster
aws eks update-kubeconfig --name <cluster-name> --region <region>

# 4. Argo CD then reconciles workloads from Git automatically
kubectl get applications -n argocd
```

## Requirements

- Terraform >= 1.5
- AWS CLI configured with an account that can create EKS/VPC/IAM
- `kubectl` and `helm`

## Roadmap

- [ ] Add example blue-green / canary rollout manifests
- [ ] Wire Prometheus + Grafana dashboards into the bootstrap
- [ ] Cost-visibility add-on (Kubecost / OpenCost)

---

**Author:** Parveen Shaik — Senior Cloud & DevOps Engineer
[LinkedIn](https://www.linkedin.com/in/parveenshaik07/) · [Portfolio](https://parveen1437.github.io)

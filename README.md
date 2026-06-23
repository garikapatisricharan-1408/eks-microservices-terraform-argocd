# AWS EKS Microservices Architecture with Terraform IaC & ArgoCD GitOps

![AWS](https://img.shields.io/badge/AWS-EKS%20%7C%20RDS%20%7C%20VPC-orange?logo=amazon-aws)
![Terraform](https://img.shields.io/badge/Terraform-IaC-623CE4?logo=terraform)
![Kubernetes](https://img.shields.io/badge/Kubernetes-EKS-326CE5?logo=kubernetes)
![ArgoCD](https://img.shields.io/badge/ArgoCD-GitOps-EF7B4D?logo=argo)
![Prometheus](https://img.shields.io/badge/Prometheus-Monitoring-E6522C?logo=prometheus)

## Overview

Production-grade microservices platform deployed on AWS EKS, provisioned entirely through Terraform IaC and managed via ArgoCD GitOps. Includes full observability with Prometheus and Grafana, horizontal autoscaling, and zero-downtime blue-green deployments.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        AWS VPC                              │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐  │
│  │  Public Sub  │    │ Private Sub  │    │ Private Sub  │  │
│  │  (ALB/NAT)   │    │ (EKS Nodes) │    │  (RDS/DB)    │  │
│  └──────┬───────┘    └──────┬───────┘    └──────────────┘  │
│         │                  │                                │
│         ▼                  ▼                                │
│    ┌─────────┐      ┌─────────────────────────────────┐    │
│    │   ALB   │─────▶│         EKS Cluster             │    │
│    └─────────┘      │  ┌──────────┐  ┌─────────────┐ │    │
│                     │  │ Service A│  │  Service B  │ │    │
│                     │  │ (Helm)   │  │  (Helm)     │ │    │
│                     │  └──────────┘  └─────────────┘ │    │
│                     │       HPA auto-scales pods      │    │
│                     └─────────────────────────────────┘    │
│                                │                           │
│                         ArgoCD GitOps                      │
│                     (deploys from this repo)               │
└─────────────────────────────────────────────────────────────┘
         │                                     │
    Prometheus                             Grafana
    (metrics)                            (dashboards)
```

## Tech Stack

| Layer | Technology |
|---|---|
| Cloud | AWS (EKS, EC2, RDS, VPC, IAM, ECR, S3) |
| IaC | Terraform (modules, remote state) |
| Orchestration | Kubernetes on EKS |
| Packaging | Helm Charts |
| GitOps | ArgoCD |
| CI/CD | Jenkins |
| Monitoring | Prometheus + Grafana |
| Autoscaling | HPA (CPU/Memory) |

## Project Structure

```
.
├── terraform/
│   ├── main.tf          # Root module, provider config
│   ├── vpc.tf           # VPC, subnets, IGW, NAT
│   ├── eks.tf           # EKS cluster + node groups
│   ├── iam.tf           # IAM roles and policies
│   ├── rds.tf           # RDS PostgreSQL instance
│   ├── variables.tf     # Input variables
│   └── outputs.tf       # Outputs (cluster endpoint etc.)
├── helm/
│   ├── Chart.yaml
│   ├── values.yaml      # Base values
│   ├── values-dev.yaml  # Dev overrides
│   ├── values-prod.yaml # Prod overrides
│   └── templates/
│       ├── deployment.yaml
│       ├── service.yaml
│       ├── hpa.yaml
│       └── ingress.yaml
├── k8s/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   ├── service.yaml
│   └── hpa.yaml
├── argocd/
│   ├── application.yaml
│   └── project.yaml
├── monitoring/
│   ├── prometheus-values.yaml
│   └── grafana-dashboard.json
└── Jenkinsfile
```

## Prerequisites

- AWS CLI configured (`aws configure`)
- Terraform >= 1.5
- kubectl
- Helm >= 3.x
- ArgoCD CLI

## Quick Start

### 1. Provision Infrastructure

```bash
cd terraform
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -auto-approve
```

### 2. Configure kubectl

```bash
aws eks update-kubeconfig --region ap-south-1 --name charan-eks-cluster
kubectl get nodes
```

### 3. Install ArgoCD

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl apply -f argocd/application.yaml
```

### 4. Deploy via Helm

```bash
helm upgrade --install myapp ./helm \
  -f helm/values-prod.yaml \
  --namespace production \
  --create-namespace
```

### 5. Install Monitoring

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  -f monitoring/prometheus-values.yaml \
  --namespace monitoring \
  --create-namespace
```

## Key Features

- **Zero-downtime deployments** via ArgoCD blue-green rollouts
- **Auto-scaling** with HPA on CPU (70%) and memory (80%) thresholds
- **GitOps workflow** — all changes go through Git, ArgoCD syncs automatically
- **SLI/SLO dashboards** tracking latency, error rate, and saturation
- **Least-privilege IAM** — each service has its own scoped role via IRSA

## Author

**Sri Charan Garikapati** — DevOps Engineer  
[LinkedIn](https://linkedin.com/in/Sricharan36) | [GitHub](https://github.com/garikapatisricharan-1408)

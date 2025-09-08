# Kubernetes Tool Installation Scripts

This repository contains installation and uninstallation scripts for commonly used Kubernetes tools. Each tool has its own directory with:

- `install.sh`: Script to install the tool
- `uninstall.sh`: Script to uninstall the tool

---

## 📦 Tools Included

| Tool                | Description                                     |
|---------------------|-------------------------------------------------|
| [Argo CD](./argocd)                | GitOps continuous delivery tool |
| [K6-operator](./k6-operator)       | Performance testing operator for Kubernetes |
| [Prometheus + Grafana](./prometheus-grafana) | Monitoring and visualization stack |
| [Vault](./vault)                   | Secret management and data protection |
| [Cert-manager](./cert-manager)    | X.509 certificate automation for Kubernetes |
| [Kargo](./kargo)                  | Kubernetes-native GitOps progressive delivery controller |

---

## 🛠️ Prerequisites

- Kubernetes cluster (e.g., minikube, EKS, GKE, etc.)
- `kubectl` configured to point to your cluster
- `helm` installed (version 3+)

---

## 🚀 Usage

### Install a Tool

```bash
cd <tool-name>
./install.sh

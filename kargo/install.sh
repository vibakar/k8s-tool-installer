#!/bin/bash

echo "Cert manager is required for Kargo deployment."
read -p "Do you have cert manager installed? (y/n): " choice

if [[ "$choice" == "n" ]]; then
    echo "Please install cert manager."
    exit 1
fi

# AnalysisTemplate is part of Argo Rollouts, not Argo CD or Kargo itself.
# It's used for defining custom analysis for progressive delivery strategies like canaries or blue/green deployments.
# Since we're using Kargo (from Akuity), and trying to verify promotion with an AnalysisTemplate, we're expected to have Argo Rollouts installed.
kubectl create namespace argo-rollouts
kubectl apply -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml

# Kargo controller try to perform a check to see if Argo Rollouts is present in the cluster,
# but the Role-Based Access Control (RBAC) permissions assigned to its service account are not sufficient.
# To resolve this, we need to grant the Kargo controller's service account the permissions it needs to query for Argo Rollouts resources.
# The Role and RoleBinding in the manifest gives the Kargo controller the necessary permissions.
kubectl apply -f manifest/

pass=$(openssl rand -base64 48 | tr -d "=+/" | head -c 32)
hashed_pass=$(htpasswd -bnBC 10 "" "$pass" | tr -d ':\n')
signing_key=$(openssl rand -base64 48 | tr -d "=+/" | head -c 32)

echo "$pass" > ./kargo/secrets/secret.txt

helm install kargo \
  oci://ghcr.io/akuity/kargo-charts/kargo \
  --namespace kargo \
  --create-namespace \
  --set api.adminAccount.passwordHash="$hashed_pass" \
  --set api.adminAccount.tokenSigningKey="$signing_key" \
  --wait

kubectl port-forward svc/kargo-api -n kargo 8443:443

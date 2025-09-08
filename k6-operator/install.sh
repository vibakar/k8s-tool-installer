#!/bin/bash

helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

# Creating the namespace before helm, for some reason --create-namespace flag in helm command is not working
if ! kubectl get namespace k6-operator >/dev/null 2>&1; then
  kubectl create namespace k6-operator
  kubectl annotate namespace k6-operator \
    meta.helm.sh/release-name=k6-operator \
    meta.helm.sh/release-namespace=k6-operator --overwrite
  kubectl label namespace k6-operator app.kubernetes.io/managed-by=Helm --overwrite
fi

helm install k6-operator grafana/k6-operator --namespace k6-operator

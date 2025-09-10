#!/bin/bash

helm repo add argo https://argoproj.github.io/argo-helm
helm repo update

helm install argocd argo/argo-cd --namespace argocd --create-namespace --wait
kubectl get secrets -n argocd argocd-initial-admin-secret -o json | jq -r ".data.password" | base64 -d > secrets/secret.txt

kubectl port-forward service/argocd-server -n argocd 8080:443

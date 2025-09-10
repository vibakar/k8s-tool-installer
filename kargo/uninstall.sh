#!/bin/bash

kubectl delete -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml
kubectl delete namespace argo-rollouts

kubectl delete -f manifest/

helm uninstall kargo -n kargo
kubectl delete namespace kargo

read -p "Do you want to uninstall cert manager? (y/n): " choice

if [[ "$choice" == "n" ]]; then
    exit 1
else
    helm uninstall cert-manager -n cert-manager
fi

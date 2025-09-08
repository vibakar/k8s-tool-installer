#!/bin/bash

helm uninstall kargo -n kargo
kubectl delete -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml
kubectl delete namespace argo-rollouts
helm uninstall cert-manager -n cert-manager
kubectl delete namespace kargo

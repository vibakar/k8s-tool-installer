#!/bin/bash

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install kube-prometheus-stack prometheus-community/kube-prometheus-stack --namespace monitoring --create-namespace --wait

kubectl get secrets kube-prometheus-stack-grafana -n monitoring  -o json | jq -r '.data["admin-password"]' | base64 -d > secrets/secret.txt

echo "Prometheus stack deployed successfully."
read -p "Do you want to deploy open telemetry? (y/n): " choice

if [[ "$choice" == "y" ]]; then
    kubectl apply -f otel/
    echo "Open telemetry deployed successfully"
fi

kubectl port-forward -n monitoring svc/kube-prometheus-stack-prometheus 9090 &
kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 8081:80

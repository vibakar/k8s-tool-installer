#!/bin/bash

helm uninstall kube-prometheus-stack -n monitoring
kubectl delete -f otel/
kubectl delete namespace monitoring

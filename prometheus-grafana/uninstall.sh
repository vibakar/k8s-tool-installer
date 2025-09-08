#!/bin/bash

kubectl delete -f otel/
helm uninstall kube-prometheus-stack -n monitoring

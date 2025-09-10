#!/bin/bash

helm uninstall vault -n vault
kubectl delete pvc --all -n vault
kubectl delete namespace vault

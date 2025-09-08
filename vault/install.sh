#!/bin/bash -e

VAULT_TOKEN_LIST=("VAULT_ROOT_TOKEN,Initial Root Token: " "VAULT_UNSEAL_KEY_1,Unseal Key 1: " "VAULT_UNSEAL_KEY_2,Unseal Key 2: " "VAULT_UNSEAL_KEY_3,Unseal Key 3: " "VAULT_UNSEAL_KEY_4,Unseal Key 4: " "VAULT_UNSEAL_KEY_5,Unseal Key 5: ")
VAULT_SECRET="secrets/secret.txt"
NAMESPACE="vault"

helm repo add hashicorp https://helm.releases.hashicorp.com
helm repo update
helm install vault hashicorp/vault --namespace ${NAMESPACE} --create-namespace --wait
kubectl get pods -n ${NAMESPACE}

kubectl exec -n ${NAMESPACE} -it vault-0 -- sh -c "vault operator init > /tmp/secret.txt"
kubectl exec -n ${NAMESPACE} -it vault-0 -- cat /tmp/secret.txt > ${VAULT_SECRET}

for item in "${VAULT_TOKEN_LIST[@]}"; do
    IFS=',' read -r key value <<< "$item"
    eval ${key}=$(cat ${VAULT_SECRET} | grep "${value}" | awk -F "${value}" '{print $2}')
    if [[ "${key}" != "VAULT_ROOT_TOKEN" ]]; then
        echo "Unseal with ${key}."
        kubectl exec -it vault-0 -n ${NAMESPACE} -- sh -c "vault operator unseal ${!key}"
    fi
done

 echo "Vault enable auth and secret."
 kubectl exec -n ${NAMESPACE} -it vault-0 -- sh -c "vault login ${VAULT_ROOT_TOKEN} && vault auth enable kubernetes"
 kubectl exec -n ${NAMESPACE} -it vault-0 -- sh -c "vault login ${VAULT_ROOT_TOKEN} && vault secrets enable -path=kv2 -version=2 kv"

 echo "Vault create secret."
 kubectl exec -n ${NAMESPACE} -it vault-0 -- sh -c "vault kv put kv2/secret key1=value1 key2=value2"

 echo "Vault create policy."
 kubectl cp -n ${NAMESPACE} policy/kv2_read.hcl vault-0:/tmp/kv2_read.hcl
 kubectl exec -n ${NAMESPACE} -it vault-0 -- sh -c "vault login ${VAULT_ROOT_TOKEN} && vault policy write kv2_read /tmp/kv2_read.hcl"

 echo "Vault configure kubernetes auth."
 kubectl exec -n ${NAMESPACE} -it vault-0 -- sh -c "
    vault login ${VAULT_ROOT_TOKEN} && vault write auth/kubernetes/config \
    kubernetes_host=https://kubernetes.default.svc \
    token_reviewer_jwt=@/var/run/secrets/kubernetes.io/serviceaccount/token \
    kubernetes_ca_cert=@/var/run/secrets/kubernetes.io/serviceaccount/ca.crt
"
 kubectl exec -n ${NAMESPACE} -it vault-0 -- sh -c "
    vault login ${VAULT_ROOT_TOKEN} && vault write auth/kubernetes/role/demo-role \
    bound_service_account_names='*' \
    bound_service_account_namespaces='*' \
    policies=kv2_read \
    ttl=1h
"

kubectl port-forward svc/vault -n vault 8200:8200

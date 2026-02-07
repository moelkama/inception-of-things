#!/bin/bash

CLUSTER_NAME="my-app-cluster"

run () {
  title="$1"
  shift

  echo $'\n\033[1;32m▶ '"$title" ...$'\033[0m'

  tmp=$(mktemp)

  # send output to screen AND tmp
  "$@" 2>&1 | tee "$tmp" | sed 's/^/   │ /'

  lines=$(wc -l < "$tmp")
  for i in $(seq 1 "$lines"); do
    tput cuu1
    tput el
  done

  echo $'\033[32m✔ '"$title"$' Done\033[0m'
}

run "create argocd namespace" kubectl create namespace argocd

run "waiting for ArgoCD namespace to be ready" kubectl wait -n argocd --for=condition=Ready pods --all --timeout=600s

run "create dev namespace" kubectl create namespace dev

run "install argocd" kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
run "patch argocd-server service" kubectl patch svc argocd-server -n argocd -p '{"spec":{"type":"LoadBalancer"}}'

run "waiting for dev namespace to be ready" kubectl wait -n dev --for=condition=Ready pods --all --timeout=600s
run "apply argocd config" kubectl apply -f ../confs/argocd.yaml

run "waiting for ArgoCD to be ready" kubectl wait -n argocd --for=condition=Ready pods --all --timeout=600s
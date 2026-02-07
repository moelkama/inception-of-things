#!/bin/bash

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

run "Creating GitLab namespace" kubectl create namespace gitlab

run "waiting for GitLab namespace to be ready" kubectl wait -n gitlab --for=condition=Ready pods --all --timeout=600s

run "Adding GitLab Helm repository" helm repo add gitlab https://charts.gitlab.io/
run "Updating Helm repositories" helm repo update

run "Installing GitLab" helm upgrade --install gitlab gitlab/gitlab -n gitlab -f https://gitlab.com/gitlab-org/charts/gitlab/raw/master/examples/values-minikube-minimum.yaml --set global.hosts.domain=k3d.gitlab.com --set global.hosts.externalIP=0.0.0.0 --set global.hosts.https=false --timeout 600s

run "Waiting for GitLab webservice pod to be Running" bash -c '
    until [ "$(kubectl get pod -n gitlab -l app=webservice -o jsonpath="{.items[0].status.phase}")" = "Running" ]; do
    sleep 5
    done'
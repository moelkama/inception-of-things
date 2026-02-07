#/bin/bash

CONFIG_PATH="confs/"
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

# sh scripts/init.sh

# run "Create $CLUSTER_NAME" k3d cluster create $CLUSTER_NAME --servers 1 --agents 2 

# run "switch to k3d cluster" kubectl config use-context k3d-$CLUSTER_NAME

sh ./gitlab.sh
sh ./initRepo.sh
sh ./argocd.sh

echo $'\033[32mGitLab is available in PORT : 8181\033[0m'
echo $'\033[32mArgoCD is available in PORT :8080\033[0m'

echo $'ArgoCD initial admin password: \033[32m'"$(kubectl get secret -n argocd argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)"$'\033[0m'
echo $"GitLab root password: \033[32m$(kubectl get secret -n gitlab gitlab-gitlab-initial-root-password -o jsonpath="{.data.password}" | base64 -d)\033[0m"
kubectl port-forward svc/argocd-server -n argocd 8080:443 > /dev/null 2>&1 &
kubectl port-forward -n gitlab svc/gitlab-webservice-default 8181:8181 > /dev/null 2>&1 &
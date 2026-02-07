#!/bin/bash

CONFIG_PATH="confs/"

k3d cluster create my-app-cluster \
  --servers 1 \
  --agents 1 \
  -p "8888:8888@loadbalancer"

kubectl config use-context k3d-my-app-cluster

kubectl create namespace argocd
kubectl create namespace dev

kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

kubectl patch svc argocd-server -n argocd -p '{"spec":{"type":"LoadBalancer"}}'

kubectl apply -f confs/argocd.yaml

kubectl get secret argocd-initial-admin-secret -n argocd \
  -o jsonpath="{.data.password}" | base64 -d

kubectl port-forward svc/argocd-server -n argocd 8080:443
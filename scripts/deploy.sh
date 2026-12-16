#!/bin/bash

set -e

cd "$(dirname "$0")/.."

echo "===== Starting Minikube ====="
minikube start --driver=docker --cpus=2 --memory=4096

echo "===== Creating Namespace ====="
kubectl create namespace final-project --dry-run=client -o yaml | kubectl apply -f -
kubectl config set-context --current --namespace=final-project

echo "===== Deploying Storage ====="
kubectl apply -f k8s/pv.yaml
kubectl apply -f k8s/pvc.yaml

echo "===== Deploying ConfigMap ====="
kubectl apply -f k8s/mysql-configmap.yaml

echo "===== Deploying MySQL ====="
kubectl apply -f k8s/mysql-deployment.yaml
kubectl apply -f k8s/mysql-service.yaml

echo "===== Deploying Jenkins ====="
kubectl apply -f k8s/jenkins-deployment.yaml
kubectl apply -f k8s/jenkins-service.yaml

echo "===== Deploying Nexus ====="
kubectl apply -f k8s/nexus-deployment.yaml
kubectl apply -f k8s/nexus-service.yaml

echo "===== Building Web Application Image ====="
if ! minikube image ls | grep -q 'kubernetes-webapp:1.0.0$'; then
    minikube image build -t kubernetes-webapp:1.0.0 ./webapp
fi

echo "===== Deploying Web Application ====="
kubectl apply -f k8s/webapp-deployment.yaml
kubectl apply -f k8s/service.yaml

echo "===== Checking Deployments ====="
for app in mysql jenkins nexus webapp; do
    kubectl rollout status deployment/$app --timeout=300s
done

echo "===== Checking ConfigMaps ====="
kubectl get configmaps

echo "===== Checking Deployments ====="
kubectl get deployments

echo "===== Checking Services ====="
kubectl get services

echo "===== Checking Pods ====="
kubectl get pods

echo "===== Checking Persistent Storage ====="
kubectl get pv
kubectl get pvc

echo "===== Deployment Completed Successfully ====="

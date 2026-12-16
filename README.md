# kubernetes-final-project
Spring Boot Kubernetes Deployment Final Project
# Final Kubernetes Deployment Project

## Project Overview

This project demonstrates the deployment of Jenkins, Nexus Repository Manager,
MySQL, and a Java Spring Boot web application using Kubernetes and Minikube.

Jenkins retrieves the application source code from GitHub, builds a JAR file
using Maven, and uploads the generated artifact to Nexus.

## GitHub Repository

https://github.com/fran000-collab/kubernetes-final-project

## Technologies Used

- Kubernetes
- Minikube
- Docker
- Jenkins
- Nexus Repository Manager
- MySQL
- Java 17
- Spring Boot
- Apache Maven
- GitHub Codespaces
- Bash

## Prerequisites

- Docker
- Minikube
- kubectl
- Git
- Bash
- At least 2 CPUs and 4 GB of memory available for Minikube

## Container Images

| Application | Image |
|---|---|
| Jenkins | jenkins/jenkins:lts-jdk17 |
| Nexus | sonatype/nexus3:latest |
| MySQL | mysql:8.4 |
| Web Application | kubernetes-webapp:1.0.0 |

## Initial Setup

Clone the repository:

```bash
git clone https://github.com/fran000-collab/kubernetes-final-project.git
cd kubernetes-final-project
```

Start Minikube:

```bash
minikube start --driver=docker --cpus=2 --memory=4096
```

Create and select the project namespace:

```bash
kubectl create namespace final-project
kubectl config set-context --current --namespace=final-project
```

## Automated Deployment

The deployment script starts Minikube, applies the Kubernetes manifests,
builds the web application image if needed, and checks the deployed resources.

```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh
```

## Manual Deployment Instructions

### 1. Persistent Volume

```bash
kubectl apply -f k8s/pv.yaml
kubectl get pv
```

The persistent volume provides 1 GiB of storage for MySQL.

### 2. Persistent Volume Claim

```bash
kubectl apply -f k8s/pvc.yaml
kubectl get pvc
```

The persistent volume claim connects MySQL to persistent storage.

### 3. MySQL ConfigMap

```bash
kubectl apply -f k8s/mysql-configmap.yaml
kubectl get configmaps
```

The ConfigMap stores the demonstration database configuration.

### 4. MySQL Deployment

```bash
kubectl apply -f k8s/mysql-deployment.yaml
kubectl get deployment mysql
kubectl get pods -l app=mysql
```

### 5. MySQL Service

```bash
kubectl apply -f k8s/mysql-service.yaml
kubectl get service mysql
```

MySQL is accessible internally on port 3306.

### 6. Jenkins Deployment

```bash
kubectl apply -f k8s/jenkins-deployment.yaml
kubectl get deployment jenkins
kubectl get pods -l app=jenkins
```

### 7. Jenkins Service

```bash
kubectl apply -f k8s/jenkins-service.yaml
kubectl get service jenkins
```

### 8. Nexus Deployment

```bash
kubectl apply -f k8s/nexus-deployment.yaml
kubectl get deployment nexus
kubectl get pods -l app=nexus
```

### 9. Nexus Service

```bash
kubectl apply -f k8s/nexus-service.yaml
kubectl get service nexus
```

### 10. Web Application Deployment

Build the application image:

```bash
minikube image build -t kubernetes-webapp:1.0.0 ./webapp
```

Deploy the application:

```bash
kubectl apply -f k8s/webapp-deployment.yaml
kubectl get deployment webapp
kubectl get pods -l app=webapp
```

### 11. Web Application Service

```bash
kubectl apply -f k8s/service.yaml
kubectl get service webapp
kubectl get endpointslices -l kubernetes.io/service-name=webapp
```

## Accessing the Applications

Run each port-forward command in a separate terminal.

### Jenkins

```bash
kubectl port-forward --address 0.0.0.0 service/jenkins 8080:8080
```

URL: http://localhost:8080

Retrieve the initial administrator password:

```bash
kubectl exec deployment/jenkins -- cat /var/jenkins_home/secrets/initialAdminPassword
```

### Nexus

```bash
kubectl port-forward --address 0.0.0.0 service/nexus 8081:8081
```

URL: http://localhost:8081

Retrieve the initial administrator password before initial setup:

```bash
kubectl exec deployment/nexus -- cat /nexus-data/admin.password
```

### Web Application

```bash
kubectl port-forward --address 0.0.0.0 service/webapp 8082:8080
```

URL: http://localhost:8082

Health endpoint: http://localhost:8082/health

Expected response:

Kubernetes Final Project - Web Application is Running!

When using GitHub Codespaces, open the corresponding forwarded port
through the Ports tab. Keep the forwarded ports private.

## Jenkins Pipeline Configuration

1. Complete the initial Jenkins setup and install the suggested plugins.
2. Complete the initial Nexus setup.
3. Create a raw hosted Nexus repository named webapp-releases.
4. Set its deployment policy to Allow redeploy.
5. Add a Jenkins username/password credential with the ID nexus-creds.
6. Use the Nexus username and password for this credential.
7. Create a Jenkins Pipeline named kubernetes-webapp-pipeline.
8. Select Pipeline script from SCM.
9. Select Git and enter the project GitHub repository URL.
10. Set the branch to */main.
11. Set the script path to Jenkinsfile.
12. Save the configuration and select Build Now.

## Pipeline Stages

### Checkout

Retrieves the application source code from GitHub.

### Build JAR

Downloads Maven and compiles the Spring Boot application into a JAR file.

### Push to Nexus

Uploads the generated JAR file to the Nexus hosted repository using
securely stored Jenkins credentials.

Generated artifact:

kubernetes-webapp-1.0.0.jar

Internal Nexus artifact URL:

http://nexus:8081/repository/webapp-releases/kubernetes-webapp-1.0.0.jar

## Verify All Kubernetes Resources

```bash
kubectl get nodes
kubectl get pods
kubectl get deployments
kubectl get services
kubectl get configmaps
kubectl get pv
kubectl get pvc
```

## Project Structure

```text
kubernetes-final-project/
├── Jenkinsfile
├── README.md
├── k8s/
│   ├── jenkins-deployment.yaml
│   ├── jenkins-service.yaml
│   ├── nexus-deployment.yaml
│   ├── nexus-service.yaml
│   ├── mysql-deployment.yaml
│   ├── mysql-service.yaml
│   ├── mysql-configmap.yaml
│   ├── webapp-deployment.yaml
│   ├── pv.yaml
│   ├── pvc.yaml
│   └── service.yaml
├── scripts/
│   └── deploy.sh
└── webapp/
    ├── Dockerfile
    ├── pom.xml
    └── src/
```

## Project Results

- Jenkins successfully deployed.
- Nexus successfully deployed.
- MySQL successfully deployed.
- MySQL ConfigMap successfully configured.
- Jenkins pipeline successfully built and uploaded a JAR file.
- Web application successfully deployed and accessed.
- Persistent volume successfully created.
- Persistent volume claim successfully bound.
- Kubernetes services successfully configured.
- Automated deployment script successfully executed.

## Limitations

This project is intended for educational and demonstration purposes.

MySQL uses persistent storage, while Jenkins and Nexus use temporary
pod storage. Replacing their pods may remove their configuration and artifacts.

The database credentials are demonstration values only. Production
environments should use Kubernetes Secrets and restricted service accounts.

The automated deployment script was successfully tested against the
existing Minikube cluster. A completely fresh installation was not tested.
Jenkins and Nexus require manual initial configuration.


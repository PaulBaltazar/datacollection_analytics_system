# ACIT 3495 Project 2 — Part A: Kubernetes Deployment

## Overview

This folder contains the Kubernetes configuration for deploying our Project 1 microservices application to Kubernetes, including Google Kubernetes Engine (GKE).

The application consists of:
- 4 application services: Enter Data, Show Results, Authentication, and Analytics
- 2 databases: MySQL and MongoDB
- 6 Kubernetes Deployments and 6 Services
- 2 PersistentVolumeClaims for database storage
- Resource requests/limits and health probes
- External access through LoadBalancer Services

## Files

- `part-a.yaml` — Kubernetes Deployments, Services, and persistent storage configuration
- `architecture.mmd` — Kubernetes application architecture diagram
- `README.txt` — Deployment instructions

## Prerequisites

- Access to a working Kubernetes cluster
- kubectl configured to communicate with the cluster
- Docker images available through GitHub Container Registry (GHCR)
- Application environment variables and test credentials
- Google Cloud project access for GKE deployment

## Kubernetes Deployment

Run the following commands from the repository root.

### 1. Verify Kubernetes Access

    kubectl config current-context
    kubectl get nodes

Confirm that kubectl is connected to the intended cluster.

### 2. Create the Namespace

    kubectl create namespace project2

The namespace only needs to be created once per cluster.

### 3. Create the Secret and ConfigMap

Ensure a valid `.env` file is available in the current environment. Use development credentials and do not commit this file to GitHub.

    kubectl -n project2 create secret generic app-secrets --from-env-file=.env

    kubectl -n project2 create configmap mysql-init --from-file=init.sql=./mysql/init.sql

These resources only need to be created once unless the configuration changes.

### 4. Deploy the Application

    kubectl -n project2 apply -f ./kubernetes/part-a.yaml

This creates six Deployments, six Services, and two PersistentVolumeClaims.

### 5. Verify the Deployment

    kubectl -n project2 get pods,pvc,svc

All six Pods should eventually show `1/1 Running`.

Both PersistentVolumeClaims should show `Bound`.

If troubleshooting is required:

    kubectl -n project2 get events --sort-by=.metadata.creationTimestamp

    kubectl -n project2 describe pods

    kubectl -n project2 logs deployment/show-results

### 6. Create a Test User

For a new database, create a user through the authentication service:

    kubectl -n project2 exec -it deployment/auth-service -- flask --app app create-user student1

Enter a test password when prompted.

Use the new account to log in, submit grades through Enter Data, and verify that the results appear in the Show Results dashboard.

### 7. Access the Application

The Enter Data and Show Results services use LoadBalancer configurations.

Check their addresses:

    kubectl -n project2 get services

On GKE, open the assigned external IP addresses in a browser.

For local testing, port forwarding can also be used:

    kubectl -n project2 port-forward service/enter-data 18080:80

    kubectl -n project2 port-forward service/show-results 13000:80

Run these in separate terminals.

The local applications can then be accessed through `http://localhost:18080` and `http://localhost:13000`.

## Google Cloud Deployment

The application is deployed using Google Kubernetes Engine (GKE).

### Cluster Configuration

- Google Cloud project: `acit3495-module7`
- Cluster name: `project2-cluster`
- Location: `us-central1-a`
- Cluster type: Standard, zonal
- Node count: 2
- Machine type: `e2-standard-2`
- Node disk size: 30 GB
- Kubernetes namespace: `project2`

### 1. Create the GKE Cluster

The following command was used to create the cluster:

    gcloud container clusters create project2-cluster \
      --zone=us-central1-a \
      --num-nodes=2 \
      --machine-type=e2-standard-2 \
      --disk-size=30 \
      --enable-ip-alias \
      --project=acit3495-module7

**Note:** The cluster has already been created. Do not run this command again unless setting up a new cluster.

### 2. Connect to the Cluster

In Google Cloud Shell, run:

    gcloud container clusters get-credentials project2-cluster \
      --zone=us-central1-a \
      --project=acit3495-module7

Verify the connection:

    kubectl config current-context
    kubectl get nodes

Two nodes should appear with a status of `Ready`.

### 3. Obtain the Project Files

Clone the shared Project 2 branch if the repository is not already available:

    git clone --branch project2 https://github.com/PaulBaltazar/datacollection_analytics_system.git

    cd datacollection_analytics_system

### 4. Configure the Application

Create the namespace:

    kubectl create namespace project2

Create the MySQL initialization ConfigMap:

    kubectl -n project2 create configmap mysql-init --from-file=init.sql=./mysql/init.sql

To create the application Secret, upload a test-only `.env` file to the Cloud Shell home directory using the Cloud Shell Upload File option.

Then run:

    kubectl -n project2 create secret generic app-secrets --from-env-file="$HOME/.env"

Remove the temporary uploaded file after the Secret is created:

    rm "$HOME/.env"

Never commit `.env` or expose the Secret values.

### 5. Deploy to GKE

    kubectl -n project2 apply -f ./kubernetes/part-a.yaml

Verify the deployed resources:

    kubectl -n project2 get pods,pvc,svc

The deployment uses the default GKE storage class, `standard-rwo`, for MySQL and MongoDB persistent storage.

### 6. Verify Application Functionality

Create a test user using the command in the Kubernetes Deployment section.

Using the two external LoadBalancer addresses:

1. Open Enter Data and log in.
2. Submit a test course grade.
3. Open Show Results and log in.
4. Verify that the submitted grade appears.
5. Confirm the minimum, maximum, and average grade calculations.

This validates communication between the application services and databases.

## Important Notes

- Do not commit `.env`, passwords, access tokens, or Kubernetes Secret values to GitHub.
- The public application currently uses HTTP, so only disposable test credentials and non-sensitive information should be used.
- MySQL and MongoDB use persistent storage through PersistentVolumeClaims.
- Application services communicate internally through Kubernetes Services.
- Enter Data and Show Results are externally accessible through LoadBalancer Services.
- The four application Docker images are hosted publicly on GitHub Container Registry (GHCR).
- GKE clusters, nodes, persistent storage, and LoadBalancers can incur Google Cloud charges.
- Coordinate with teammates before modifying or deleting shared GKE resources, as Parts B and C depend on the application deployment.
- Delete unused cloud resources when the project is complete to avoid unnecessary charges.
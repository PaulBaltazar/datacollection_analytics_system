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
- Application environment variables and credentials
- Google Cloud project access for GKE deployment

## Kubernetes Deployment

Run the following commands from the repository root.

### 1. Verify Kubernetes Access

    kubectl config current-context
    kubectl get nodes

### 2. Create the Namespace

    kubectl create namespace project2

### 3. Create the Secret and ConfigMap

Ensure a valid `.env` file exists in the repository root. Use development credentials and do not commit this file to GitHub.

    kubectl -n project2 create secret generic app-secrets --from-env-file=.env

    kubectl -n project2 create configmap mysql-init --from-file=init.sql=./mysql/init.sql

### 4. Deploy the Application

    kubectl -n project2 apply -f ./kubernetes/part-a.yaml

### 5. Verify the Deployment

    kubectl -n project2 get pods
    kubectl -n project2 get services
    kubectl -n project2 get pvc

All six application and database Pods should eventually be running and ready.

If troubleshooting is required:

    kubectl -n project2 get events --sort-by=.metadata.creationTimestamp

    kubectl -n project2 describe pods

### 6. Create a Test User

For a new database, create a user through the authentication service:

    kubectl -n project2 exec -it deployment/auth-service -- flask --app app create-user student1

Enter a password when prompted.

Use the new account to log in, submit grades through Enter Data, and verify that the results appear in the Show Results dashboard.

### 7. Access the Application

The Enter Data and Show Results services use LoadBalancer configurations.

Check their addresses using:

    kubectl -n project2 get services

On GKE, use the assigned external IP addresses to access the applications through a browser. Local Kubernetes environments may handle LoadBalancer addresses differently.

## Google Cloud Deployment

The final deployment uses Google Kubernetes Engine (GKE).

Google Cloud project: `acit3495-module7`

Cluster name: `project2-cluster`

After creating the GKE cluster, configure kubectl to connect to it:

    gcloud container clusters get-credentials project2-cluster --zone YOUR_CLUSTER_ZONE --project acit3495-module7

Replace `YOUR_CLUSTER_ZONE` with the actual cluster zone.

Verify that the correct cluster is selected:

    kubectl config current-context
    kubectl get nodes

Follow the Kubernetes Deployment instructions above to create the namespace, Secret, ConfigMap, and Kubernetes resources.

The four application Docker images are hosted on GHCR. Public packages can be downloaded by Kubernetes without additional registry credentials.

## Important Notes

- Do not commit `.env`, passwords, access tokens, or Kubernetes Secret values to GitHub.
- MySQL and MongoDB use persistent storage through PersistentVolumeClaims.
- Application services communicate internally through Kubernetes Services.
- Enter Data and Show Results are externally accessible through LoadBalancer Services.
- GKE clusters, nodes, persistent storage, and LoadBalancers can incur Google Cloud charges.
- Coordinate with teammates before modifying or deleting shared GKE resources, as Parts B and C depend on the application deployment.
- Delete unused cloud resources when the project is complete to avoid unnecessary charges.
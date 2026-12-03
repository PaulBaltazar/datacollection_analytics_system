
# Part B - Horizontal Scalability

## Overview

The authentication service (auth-service) was selected for horizontal scaling because password verification during login requires CPU resources. Kubernetes Horizontal Pod Autoscaler (HPA) automatically adjusts the number of authentication pods based on CPU utilization.

## HPA Configuration

| Setting | Value |
|---|---|
| Target Deployment | auth-service |
| Namespace | project2 |
| Minimum replicas | 1 |
| Maximum replicas | 5 |
| Target CPU utilization | 50% |
| CPU request | 100m |
| CPU limit | 500m |
| Scale-in stabilization period | 60 seconds |

The HPA increases replicas when CPU utilization rises above the target and decreases replicas when demand falls.

## Implementation Files

- `kubernetes/hpa/auth-service-hpa.yaml` - HPA configuration.
- `kubernetes/hpa/auth-load-job.yaml` - Generates authentication traffic.
- `scripts/enable-hpa.ps1` - Verifies prerequisites and deploys HPA.
- `scripts/watch-hpa.ps1` - Monitors autoscaling and records results.

## Prerequisites

- Part A application deployed and running.
- Kubernetes Metrics Server available.
- A valid application test account.

Verify the environment:

```bash
kubectl config current-context
kubectl -n project2 get pods
kubectl -n project2 top pods
```

## Deploy HPA

```bash
kubectl -n project2 apply -f kubernetes/hpa/auth-service-hpa.yaml
kubectl -n project2 get hpa
```

## Test Horizontal Scaling

Create a dedicated test account if one does not already exist:

```bash
kubectl -n project2 exec -it deployment/auth-service -- flask --app app create-user student1
```

Create the load testing Secret using PowerShell:

```powershell
$cred = Get-Credential
@{apiVersion='v1';kind='Secret';metadata=@{name='partb-load-credentials'};type='Opaque';stringData=@{username=$cred.UserName;password=$cred.GetNetworkCredential().Password}} | ConvertTo-Json -Depth 5 | kubectl -n project2 apply -f -
Remove-Variable cred
```

Do not commit test credentials to GitHub.

Terminal 1 - Monitor HPA:

```bash
kubectl -n project2 get hpa -w
```

Terminal 2 - Start the load test:

```bash
kubectl -n project2 apply -f kubernetes/hpa/auth-load-job.yaml
kubectl -n project2 logs -f job/partb-auth-load
```

The load generator uses eight concurrent workers to send authentication requests for five minutes.

During the test, verify the number of running replicas:

```bash
kubectl -n project2 get deployment auth-service
kubectl -n project2 get pods -l app=auth-service
kubectl -n project2 top pods -l app=auth-service
```

After the load test finishes, continue monitoring HPA until the authentication service automatically returns to one replica.

## Local Testing Results

The implementation was successfully tested using Docker Desktop Kubernetes on December 2, 2026.

| Metric | Before Load | During Load | After Load |
|---|---|---|---|
| Replicas | 1 | 5 | 1 |
| CPU utilization | 3% | Up to 500% | 4% |
| Ready replicas | 1/1 | 5/5 | 1/1 |

### Load Test Results

- Test duration: 5 minutes
- Concurrent workers: 8
- Successful logins: 2,820
- Failed requests: 0
- Success rate: 100%
- Approximate throughput: 9.4 requests per second

### Scale-Out

When authentication traffic increased, CPU utilization exceeded the configured target of 50%. The HPA automatically increased the number of replicas from one to five. All five authentication pods were running and ready.

### Scale-In

After the load test completed, CPU utilization decreased below 50%. The HPA automatically reduced the number of replicas from five to four and then back to one.

Both scale-out and scale-in occurred without manually changing the number of replicas.

## Google Kubernetes Engine (GKE)

| Setting | Value |
|---|---|
| Google Cloud project | acit3495-module7 |
| Cluster | project2-cluster |
| Zone | us-central1-a |
| Namespace | project2 |

Connect to the cluster using Google Cloud Shell:

```bash
gcloud container clusters get-credentials project2-cluster --zone=us-central1-a --project=acit3495-module7
```

Verify the connection:

```bash
kubectl config current-context
kubectl -n project2 get pods
kubectl -n project2 top pods
```

Repeat the HPA deployment and scaling test on GKE once Part A is deployed and access is available.


## GKE Testing Results

The HPA was successfully deployed and tested on Google Kubernetes Engine (GKE). The same HPA configuration and load generator used during local testing were used on GKE without any changes.

| Metric | Before Load | During Load | After Load |
|---|---|---|---|
| Replicas | 1 | 5 | 1 |
| CPU utilization | 3% | Up to 497% | 6% |
| Ready replicas | 1/1 | 5/5 | 1/1 |

### Load Test Results

- Test duration: 5 minutes
- Concurrent workers: 8
- Successful logins: 2,481
- Failed requests: 0
- Success rate: 100%
- Approximate throughput: 8.27 requests per second

### Scale-Out

When authentication traffic increased, CPU utilization exceeded the configured target of 50%. The HPA automatically increased the number of replicas from one to five. All five authentication pods were running and ready with zero restarts.

### Scale-In

After the load test completed, CPU utilization decreased to 6%. Following the 60-second stabilization window, the HPA automatically reduced the number of replicas from five back to one.

## Local and GKE Comparison

| Metric | Local Kubernetes | GKE |
|---|---|---|
| Minimum replicas | 1 | 1 |
| Maximum replicas reached | 5 | 5 |
| Peak CPU utilization | 500% | 497% |
| Successful logins | 2,820 | 2,481 |
| Failed requests | 0 | 0 |
| Success rate | 100% | 100% |
| Approximate throughput | 9.40 req/s | 8.27 req/s |
| Automatic scale-out | Successful | Successful |
| Automatic scale-in | Successful | Successful |

## Conclusion

Horizontal autoscaling was successfully implemented and demonstrated in both local Kubernetes and GKE environments. The authentication service automatically increased its replicas during high demand and returned to one replica when demand decreased.

Both tests completed with zero failed requests. No manual scaling was required.

CPU utilization remained above the target during sustained demand because the HPA reached its configured maximum of five replicas. Further performance testing and analysis are covered in Part C.

The HPA remains deployed on GKE for Part C testing and the final project demonstration.


## Cleanup

Remove the temporary load testing resources after testing:

```bash
kubectl -n project2 delete job partb-auth-load --ignore-not-found
kubectl -n project2 delete secret partb-load-credentials --ignore-not-found
```

Keep the HPA deployed for the final demonstration.

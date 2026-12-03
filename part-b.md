# Part B — Horizontal scalability

## Design
Target: auth-service (existing Flask/Gunicorn backend, POST /auth/login on port 5000). Password verification consumes CPU; all replicas must use the same JWT secret and MySQL configuration. No application code changes are required. The HPA uses 50% average CPU utilization relative to CPU requests, with 1–5 replicas and a 60-second downscale stabilization window. Existing Part A CPU request: 100m; limit: 500m. At 50% utilization the target is 50m per Pod. These are experimental settings, not measured optimal values.

## Prerequisites and integration
Run from repository root on project2-partb. Part A must provide a working Deployment and Service named auth-service in the same namespace, a Service port of 5000, ready Pods, shared MySQL and JWT configuration, and sufficient node capacity. If names/ports differ, update the HPA target and Job URL; coordinate any changes with Part A. Confirm context with `kubectl config current-context` and namespace with `kubectl get namespaces`. Use only your team's authorized test cluster and synthetic test account/data. Never expose the auth endpoint publicly just for this test.

Verify metrics with `kubectl top pods -n project2` and `kubectl get apiservice v1beta1.metrics.k8s.io`. If unavailable, ask Part A to enable the cloud provider's supported Metrics Server/add-on. For local Docker Desktop, consult https://github.com/kubernetes-sigs/metrics-server for a version compatible with your cluster and install using its official instructions; do not disable TLS verification on a shared/cloud cluster. Wait for metrics to become available. Every regular container in the target Pods needs a CPU request for Pod-level CPU utilization. Part A already specifies 100m/500m CPU settings. The script verifies these without modifying the Deployment. Do not continuously reapply a fixed replicas field while HPA owns scaling.

## GKE integration
Part A uses project2-cluster in Google Cloud project acit3495-module7. Obtain authorized access and the actual cluster zone from your teammate. Confirm the current context before applying any resources. Do not install another metrics provider if the existing GKE metrics API works.

## Enable HPA
In PowerShell (use the project2 namespace):

```powershell
kubectl -n project2 get deployment auth-service -o jsonpath='{.spec.template.spec.containers[*].name}'
.\scripts\enable-hpa.ps1
kubectl -n project2 describe hpa auth-service-hpa
```

Wait until CPU is numeric rather than unknown and the Deployment is ready. Capture baseline at low/no demand. If scripts are blocked by execution policy, review the files and run the individual commands interactively instead.

## Demonstrate actual scaling
Use a dedicated test user already created in the application database (the existing auth service has a Flask create-user CLI). Do not use real student credentials. Create the temporary Secret interactively; this avoids committing passwords or putting them in command history:

```powershell
$cred = Get-Credential -Message 'Dedicated application test account'
@{apiVersion='v1';kind='Secret';metadata=@{name='partb-load-credentials'};type='Opaque';stringData=@{username=$cred.UserName;password=$cred.GetNetworkCredential().Password}} | ConvertTo-Json -Depth 5 | kubectl -n project2 apply -f -
Remove-Variable cred
```

Terminal 1: ` .\scripts\watch-hpa.ps1 -Namespace project2 -Minutes 15` (records timestamped evidence in the current directory). Terminal 2:

```powershell
kubectl -n project2 apply -f kubernetes/hpa/auth-load-job.yaml
kubectl -n project2 logs -f job/partb-auth-load
```

The Job first verifies a valid login, then runs eight concurrent workers for five minutes through the Service, with a short pause per request. It does not modify grades. Observe HPA CPU, desired replicas, and actual ready replicas. Capture a screenshot when replicas increase. When the Job completes, traffic stops automatically. To stop earlier: `kubectl -n project2 delete job partb-auth-load`. Wait for CPU to fall and HPA to return to its minimum (may take several minutes). Capture another screenshot. If no scaling occurs, inspect `kubectl describe hpa`, `kubectl top pods`, Job logs and pending Pod events; coordinate load/CPU request tuning with Part C. Do not manually scale the Deployment to manufacture evidence. A database bottleneck or failed logins can prevent CPU-based scaling; report this if observed. The Job uses a bounded workload; do not run against production or unrelated systems.

## Evidence and success criteria
Record actual values, not estimates:

| Phase | Timestamp | CPU utilization | Desired replicas | Ready replicas | Evidence |
|---|---|---|---|---|---|
| Baseline | | | | | |
| High demand | | | | | |
| Reduced demand | | | | | |

Success requires observed automatic increase above baseline and subsequent automatic decrease, with healthy replicas. Part C should separately record response time, throughput and errors and coordinate its workload with this target. No live cluster was available when these files were prepared; results remain unverified.

## Cleanup
After the test, delete only temporary test resources: `kubectl -n project2 delete job partb-auth-load --ignore-not-found` and `kubectl -n project2 delete secret partb-load-credentials --ignore-not-found`. Keep HPA for the final demo. If repeating, delete the old Job before applying it again. Do not delete the shared Deployment or namespace. Keep evidence files private until reviewed for sensitive information.

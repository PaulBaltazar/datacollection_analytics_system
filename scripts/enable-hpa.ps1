$ErrorActionPreference = 'Stop'
$Namespace = 'project2'
function K { & kubectl -n $Namespace @args; if ($LASTEXITCODE -ne 0) { throw "kubectl failed: $args" } }
& kubectl config current-context
if ($LASTEXITCODE -ne 0) { throw 'Cannot determine cluster context' }
if ((Read-Host 'Confirm this is your authorized project cluster (yes/no)') -ne 'yes') { throw 'Cancelled' }
K get deployment auth-service
K get service auth-service
K rollout status deployment/auth-service --timeout=180s
K top pods -l app=auth-service
$d = K get deployment auth-service -o json | ConvertFrom-Json
$c = $d.spec.template.spec.containers | Where-Object name -eq 'auth-service'
if ($c.resources.requests.cpu -ne '100m' -or $c.resources.limits.cpu -ne '500m') { throw 'CPU settings differ from Part A; coordinate with teammate before proceeding' }
K apply -f (Join-Path $PSScriptRoot '../kubernetes/hpa/auth-service-hpa.yaml')
K get hpa auth-service-hpa

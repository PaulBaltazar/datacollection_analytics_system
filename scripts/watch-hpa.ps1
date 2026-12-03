param([string]$Namespace = 'project2', [int]$Minutes = 15)
$ErrorActionPreference = 'Stop'
$path = Join-Path (Get-Location) ('partb-evidence-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.txt')
$end = (Get-Date).AddMinutes($Minutes)
while ((Get-Date) -lt $end) {
    $stamp = Get-Date -Format o
    $stamp | Tee-Object -FilePath $path -Append
    kubectl -n $Namespace get hpa auth-service-hpa 2>&1 | Tee-Object -FilePath $path -Append
    kubectl -n $Namespace get deployment auth-service 2>&1 | Tee-Object -FilePath $path -Append
    kubectl -n $Namespace top pods 2>&1 | Tee-Object -FilePath $path -Append
    Start-Sleep -Seconds 15
}

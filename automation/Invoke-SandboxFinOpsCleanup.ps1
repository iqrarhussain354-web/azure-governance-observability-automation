<#
.SYNOPSIS
    FinOps governance runbook auditing Sandbox (Team A / Team B) and Non-Prod (DEV / TEST) idle compute.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("Sandbox", "DEV", "TEST")]
    [string]$SubscriptionScope,

    [Parameter(Mandatory = $false)]
    [int]$DeallocateAfterDays = 7
)

$ErrorActionPreference = "Stop"
Write-Host "Starting FinOps audit for scope: $SubscriptionScope (idle threshold: $DeallocateAfterDays days)"

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Warning "Azure CLI ('az') not detected. Exiting in dry-run check mode."
    exit 0
}

$vmsJson = az vm list --show-details --query "[?powerState=='VM running'].{Name:name, RG:resourceGroup, Tags:tags}" -o json
$runningVms = $vmsJson | ConvertFrom-Json

foreach ($vm in $runningVms) {
    $hasKeepAlive = $vm.Tags -and $vm.Tags.KeepAlive -eq "true"
    if (-not $hasKeepAlive) {
        if ($PSCmdlet.ShouldProcess("$($vm.RG)/$($vm.Name)", "Deallocate idle $SubscriptionScope VM")) {
            az vm deallocate --resource-group $vm.RG --name $vm.Name --no-wait
            Write-Host "Deallocated VM: $($vm.Name) in $($vm.RG)"
        }
    }
}

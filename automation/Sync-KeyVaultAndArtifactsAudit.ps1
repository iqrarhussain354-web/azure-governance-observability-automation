<#
.SYNOPSIS
    Audits Azure Key Vault secret expiration windows used by Azure Pipelines (CI) and Security Center posture.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$VaultName,

    [Parameter(Mandatory = $false)]
    [int]$WarningWindowDays = 30
)

$ErrorActionPreference = "Stop"
Write-Host "Auditing Azure Key Vault '$VaultName' (warning window: $WarningWindowDays days)"

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Warning "Azure CLI ('az') not detected. Exiting cleanly."
    exit 0
}

$secrets = az keyvault secret list --vault-name $VaultName --query "[].{Name:name, Expires:attributes.expires, Enabled:attributes.enabled}" -o json | ConvertFrom-Json
$cutoff = (Get-Date).AddDays($WarningWindowDays)

foreach ($secret in $secrets) {
    if (-not $secret.Enabled) {
        Write-Warning "Disabled secret detected: $($secret.Name)"
        continue
    }
    if ($secret.Expires) {
        $expiryDate = [DateTime]::Parse($secret.Expires)
        if ($expiryDate -lt $cutoff) {
            Write-Warning "Secret '$($secret.Name)' expires on $($expiryDate.ToString('yyyy-MM-dd')) — schedule rotation."
        }
    }
}

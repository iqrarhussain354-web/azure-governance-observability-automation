<div align="center">

# Azure Governance, FinOps Automation & Observability

[![Azure Monitor](https://img.shields.io/badge/Observability-Azure_Monitor-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)](https://learn.microsoft.com/azure/azure-monitor/)
[![Azure Policy](https://img.shields.io/badge/Governance-Azure_Policy-10B981?style=for-the-badge)](policies/management-level-governance.json)
[![PowerShell](https://img.shields.io/badge/Automation-PowerShell_Runbooks-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](automation/Invoke-SandboxFinOpsCleanup.ps1)
[![License: MIT](https://img.shields.io/badge/License-MIT-F59E0B?style=for-the-badge)](LICENSE)

**Production-ready Azure Policy guardrails, PowerShell FinOps & security audit runbooks, and Python/KQL observability tooling connecting Staging & Production telemetry (`Azure Monitor`, `Application Insights`, `Log Analytics Workspace`) back to Developers and Operators.**

</div>

---

## Governance & Observability Loop

```mermaid
flowchart LR
    MGP["Management Level Policy<br/>(Root & Child MGs)"] --> Workloads["Workload & Sandbox<br/>DEV | TEST | UAT | PROD | Team A/B"]
    Workloads --> SecCenter["Security Center<br/>(Security Subscription)"]
    Workloads --> Monitor["Azure Monitor"]
    Workloads --> AppInsights["Application Insights"]
    Monitor --> LAW["Log Analytics Workspace"]
    AppInsights --> LAW
    SecCenter --> LAW
    LAW --> Operator["Operator<br/>KQL Alerts & Health Audits"]
    Operator -.->|"Feedback Loop"| Developer["Developer<br/>Code & IaC Remediation"]
```

---

## Repository Structure

```text
azure-governance-observability-automation/
├── LICENSE
├── README.md
├── .gitignore
├── policies/
│   ├── management-level-governance.json   # Root MG policy enforcing Environment & Owner tags
│   ├── sandbox-sku-guardrail.json         # FinOps SKU cap for Sandbox Team A / Team B subscriptions
│   └── diagnostic-log-analytics.json      # Routes App Services & VM logs to Log Analytics Workspace
├── automation/
│   ├── Invoke-SandboxFinOpsCleanup.ps1    # Audits Sandbox/DEV/TEST idle VMs & untagged resources
│   └── Sync-KeyVaultAndArtifactsAudit.ps1 # Audits Key Vault secret expiry & Security Center posture
└── observability/
    ├── query_telemetry_health.py          # Queries Log Analytics Workspace & summarizes SLA health
    └── kql-queries.kql                    # KQL queries for App Services, VMs & release telemetry
```

---

## Quick Start

```powershell
# 1. Audit Sandbox / Non-Prod FinOps compliance (dry-run by default)
./automation/Invoke-SandboxFinOpsCleanup.ps1 -SubscriptionScope "Sandbox" -WhatIf

# 2. Audit Azure Key Vault secret expiration & Security Center state
./automation/Sync-KeyVaultAndArtifactsAudit.ps1 -VaultName "<YOUR_KEY_VAULT_NAME>"

# 3. Summarize Staging/Production health from Log Analytics Workspace
python ./observability/query_telemetry_health.py --workspace-id "<LOG_ANALYTICS_WORKSPACE_GUID>" --dry-run
```

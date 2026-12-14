# 02 - Non-Human Identity (NHI) & Service Principal Governance Toolkit

Automated auditing toolkit for Microsoft Entra ID App Registrations and Service Principals. Collects non-human identity metadata via Microsoft Graph API using non-interactive OAuth 2.0 authentication, then scores each app for ownership gaps, credential lifecycle risk, and over-privileged API permissions.

## What It Audits

- **Orphaned Identities:** Flags App Registrations with zero assigned owners.
- **Credential Lifecycle Risk:** Detects expired client secrets/certificates, credentials expiring within 30 days, and overly long-lived credentials (>180 days).
- **Over-Privileged Graph Roles:** Dynamically resolves Microsoft Graph Application Role GUIDs to human-readable names and flags high-privilege permissions (such as `Directory.ReadWrite.All`, `RoleManagement.ReadWrite.Directory`, `AppRoleAssignment.ReadWrite.All`, and `Application.ReadWrite.All`).

## Auth Flow & Least-Privilege Permissions

Authentication uses a dedicated read-only audit Service Principal (`OAuth 2.0 client_credentials`) with runtime credential prompts so secrets are never stored in code.

| Permission | Type | Purpose |
| --- | --- | --- |
| `Application.Read.All` | Application | Read App Registrations, client secrets, certificates, and configured API permissions |
| `Directory.Read.All` | Application | Read assigned owners and resolve Microsoft Graph Service Principal role definitions |

## Repository Layout

```text
02-nhi-service-principal-governance/
├── scripts/
│   ├── Get-NHIInventory.ps1      # Queries Microsoft Graph and exports raw inventory JSON
│   └── analyze_nhi_risk.py       # Scores risks, masks App IDs, and builds CSV + HTML reports
├── reports/
│   ├── nhi_risk_report_20261214.csv
│   └── nhi_scorecard_20261214.html
├── screenshots/
│   ├── terminal-run.png
│   └── nhi-scorecard.png
└── .gitignore                    # Excludes .env, *.raw.json, and secret files
.\scripts\Get-NHIInventory.ps1 -TenantId "b2c9d2aa-82be-48b5-bfc1-123845b8058e" -ClientId "a72c06a9-311b-4f58-aa03-bd91d31ed683"
python .\scripts\analyze_nhi_risk.py
@'
# 02 - Non-Human Identity (NHI) & Service Principal Governance Toolkit

Automated auditing toolkit for Microsoft Entra ID App Registrations and Service Principals. Collects non-human identity metadata via Microsoft Graph API using non-interactive OAuth 2.0 authentication, then scores each app for ownership gaps, credential lifecycle risk, and over-privileged API permissions.

## What It Audits

- **Orphaned Identities:** Flags App Registrations with zero assigned owners.
- **Credential Lifecycle Risk:** Detects expired client secrets/certificates, credentials expiring within 30 days, and overly long-lived credentials (>180 days).
- **Over-Privileged Graph Roles:** Dynamically resolves Microsoft Graph Application Role GUIDs to human-readable names and flags high-privilege permissions (such as `Directory.ReadWrite.All`, `RoleManagement.ReadWrite.Directory`, `AppRoleAssignment.ReadWrite.All`, and `Application.ReadWrite.All`).

## Auth Flow & Least-Privilege Permissions

Authentication uses a dedicated read-only audit Service Principal (`OAuth 2.0 client_credentials`) with runtime credential prompts so secrets are never stored in code.

| Permission | Type | Purpose |
| --- | --- | --- |
| `Application.Read.All` | Application | Read App Registrations, client secrets, certificates, and configured API permissions |
| `Directory.Read.All` | Application | Read assigned owners and resolve Microsoft Graph Service Principal role definitions |

## Repository Layout

```text
02-nhi-service-principal-governance/
├── scripts/
│   ├── Get-NHIInventory.ps1      # Queries Microsoft Graph and exports raw inventory JSON
│   └── analyze_nhi_risk.py       # Scores risks, masks App IDs, and builds CSV + HTML reports
├── reports/
│   ├── nhi_risk_report_20261214.csv
│   └── nhi_scorecard_20261214.html
├── screenshots/
│   ├── terminal-run.png
│   └── nhi-scorecard.png
└── .gitignore                    # Excludes .env, *.raw.json, and secret files
```

## How to Run

```powershell
.\scripts\Get-NHIInventory.ps1 -TenantId "<TENANT_ID>" -ClientId "<CLIENT_ID>"
python .\scripts\analyze_nhi_risk.py
```

## Sample Run Summary

- **Apps Audited:** 6
- **Findings:** 2 High, 3 Medium, 1 Low
- **Outputs:** Sanitized CSV report (`reports/nhi_risk_report_20261214.csv`) and HTML governance scorecard (`reports/nhi_scorecard_20261214.html`)

## Remediation Playbook

1. **Orphaned Apps:** Assign at least two technical owners (or a team security group) to every production App Registration.
2. **Expiring or Long-Lived Secrets:** Rotate credentials into Azure Key Vault on a 90-day cycle, or migrate workloads to Managed Identities / Federated Identity Credentials.
3. **Over-Privileged Roles:** Replace blanket `*.ReadWrite.All` Graph permissions with least-privilege scoped permissions and run quarterly access reviews.

## Proof of Execution

### Terminal Output
[./screenshots/terminal-run.png]

### Governance Scorecard
[./screenshots/nhi-scorecard.png]

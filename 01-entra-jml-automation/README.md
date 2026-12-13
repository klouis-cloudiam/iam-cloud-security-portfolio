# Entra ID Joiner-Mover-Leaver (JML) Automation & Identity Hygiene Audit

## Overview
An automated Identity and Access Management (IAM) toolkit built with **PowerShell** and the **Microsoft Graph API**. It provisions new hires from an HR CSV feed, enforces department-based security group assignment (RBAC) without requiring Entra ID P1/P2 dynamic group licensing, and audits the directory for identity hygiene risks.

## Architecture & Security Design
* **Zero-Touch Service Principal Auth:** Authenticates via an Entra ID App Registration using the OAuth 2.0 `client_credentials` flow (`AppOnly` access token), avoiding interactive browser dependencies and personal admin credentials.
* **Least-Privilege API Permissions:** Scoped strictly to three Microsoft Graph Application permissions: `Domain.Read.All`, `Group.ReadWrite.All`, and `User.ReadWrite.All`.
* **No Hardcoded Secrets:** Credentials are supplied at runtime in memory and excluded from version control via `.gitignore`.
* **Auditability:** Every provisioning action and hygiene scan outputs structured CSV evidence logs under `./evidence/`.

## Repository Structure
```text
01-entra-jml-automation/
├── scripts/
│   ├── New-EntraUsersFromCSV.ps1   # Bulk user provisioning & department-based RBAC group assignment
│   └── Get-EntraHygieneAudit.ps1   # Directory audit for missing attributes, disabled accounts, and guests
├── evidence/
│   ├── onboarding_log.csv          # Timestamped provisioning audit log
│   └── identity_hygiene_audit.csv  # Directory hygiene compliance report
├── new_hires.csv                   # Sample HR onboarding feed
└── README.md

@'
# Entra ID Joiner-Mover-Leaver (JML) Automation & Identity Hygiene Audit

## Overview
An automated Identity and Access Management (IAM) toolkit built with **PowerShell** and the **Microsoft Graph API**. It provisions new hires from an HR CSV feed, enforces department-based security group assignment (RBAC) without requiring Entra ID P1/P2 dynamic group licensing, and audits the directory for identity hygiene risks.

## Architecture & Security Design
* **Zero-Touch Service Principal Auth:** Authenticates via an Entra ID App Registration using the OAuth 2.0 `client_credentials` flow (`AppOnly` access token), avoiding interactive browser dependencies and personal admin credentials.
* **Least-Privilege API Permissions:** Scoped strictly to three Microsoft Graph Application permissions: `Domain.Read.All`, `Group.ReadWrite.All`, and `User.ReadWrite.All`.
* **No Hardcoded Secrets:** Credentials are supplied at runtime in memory and excluded from version control via `.gitignore`.
* **Auditability:** Every provisioning action and hygiene scan outputs structured CSV evidence logs under `./evidence/`.

## Repository Structure
```text
01-entra-jml-automation/
├── scripts/
│   ├── New-EntraUsersFromCSV.ps1   # Bulk user provisioning & department-based RBAC group assignment
│   └── Get-EntraHygieneAudit.ps1   # Directory audit for missing attributes, disabled accounts, and guests
├── evidence/
│   ├── onboarding_log.csv          # Timestamped provisioning audit log
│   └── identity_hygiene_audit.csv  # Directory hygiene compliance report
├── new_hires.csv                   # Sample HR onboarding feed
└── README.md
@'
# Entra ID Joiner-Mover-Leaver (JML) Automation & Identity Hygiene Audit

## Overview
An automated Identity and Access Management (IAM) toolkit built with **PowerShell** and the **Microsoft Graph API**. It provisions new hires from an HR CSV feed, enforces department-based security group assignment (RBAC) without requiring Entra ID P1/P2 dynamic group licensing, and audits the directory for identity hygiene risks.

## Architecture & Security Design
* **Zero-Touch Service Principal Auth:** Authenticates via an Entra ID App Registration using the OAuth 2.0 `client_credentials` flow (`AppOnly` access token), avoiding interactive browser dependencies and personal admin credentials.
* **Least-Privilege API Permissions:** Scoped strictly to three Microsoft Graph Application permissions: `Domain.Read.All`, `Group.ReadWrite.All`, and `User.ReadWrite.All`.
* **No Hardcoded Secrets:** Credentials are supplied at runtime in memory and excluded from version control via `.gitignore`.
* **Auditability:** Every provisioning action and hygiene scan outputs structured CSV evidence logs under `./evidence/`.

## Repository Structure
~~~text
01-entra-jml-automation/
├── scripts/
│   ├── New-EntraUsersFromCSV.ps1   # Bulk user provisioning & department-based RBAC group assignment
│   └── Get-EntraHygieneAudit.ps1   # Directory audit for missing attributes, disabled accounts, and guests
├── evidence/
│   ├── onboarding_log.csv          # Timestamped provisioning audit log
│   └── identity_hygiene_audit.csv  # Directory hygiene compliance report
├── new_hires.csv                   # Sample HR onboarding feed
└── README.md
~~~

## Scripts

### 1. `New-EntraUsersFromCSV.ps1`
* Reads new hire records from `new_hires.csv`.
* Generates randomized temporary passwords with `forceChangePasswordNextSignIn` enforced.
* Provisions users via Microsoft Graph (`POST /v1.0/users`).
* Evaluates department attributes and automatically assigns Finance hires to `SG-Finance-Dept` (`POST /v1.0/groups/{id}/members/$ref`).
* Logs results and Object IDs to `./evidence/onboarding_log.csv`.

### 2. `Get-EntraHygieneAudit.ps1`
* Queries all directory users via Microsoft Graph (`GET /v1.0/users`).
* Flags accounts with missing `Department` attributes (which break RBAC/group rules), disabled accounts, or external guest identities.
* Exports a compliance report to `./evidence/identity_hygiene_audit.csv`.

## Usage
1. Register an Entra ID Application with `Domain.Read.All`, `Group.ReadWrite.All`, and `User.ReadWrite.All` (Application permissions) and grant admin consent.
2. Authenticate your PowerShell session using an OAuth 2.0 client credentials token and `Connect-MgGraph -AccessToken`.
3. Run the scripts:
~~~powershell
.\scripts\New-EntraUsersFromCSV.ps1
.\scripts\Get-EntraHygieneAudit.ps1
~~~

## Execution Evidence

### 1. Environment Initialization & Security Group Validation
Detects the tenant primary domain, generates the HR onboarding feed (`new_hires.csv`), and verifies `SG-Finance-Dept`.

![Environment Setup](./evidence/screenshots/01-environment-setup.webp)

### 2. Automated User Provisioning & RBAC Group Assignment
Provisions three new hires from `new_hires.csv` via Microsoft Graph API and assigns Finance hires (`jvance`, `mlin`) to `SG-Finance-Dept`.

![User Onboarding Execution](./evidence/screenshots/02-user-onboarding.webp)

### 3. Identity Hygiene Audit Report
Scans all tenant accounts and flags accounts missing required `Department` attributes while confirming automated hires pass as `Compliant`.

![Identity Hygiene Audit](./evidence/screenshots/03-hygiene-audit.webp)

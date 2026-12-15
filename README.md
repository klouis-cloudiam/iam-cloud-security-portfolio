# IAM and Cloud Security Portfolio

Hands-on identity automation, Active Directory, and cloud security labs built by Kianu Louis. Each project runs in a live cloud tenant or virtualized lab environment and documents the exact configuration, permissions, and workflow used. Sanitized logs and screenshots are stored under each folder as proof of execution.

LinkedIn: https://www.linkedin.com/in/kianulouis

## Projects

| Project | Focus Area | Stack | Status |
| :--- | :--- | :--- | :--- |
| [01 - Entra ID JML Automation & Hygiene Audit](./01-entra-jml-automation) | Automated user onboarding, department-based RBAC group assignment, and directory hygiene reporting | Microsoft Entra ID, Microsoft Graph API, PowerShell, OAuth 2.0 | Complete |
| [02 - Non-Human Identity (NHI) & Service Principal Governance Toolkit](./02-nhi-service-principal-governance) | Auditing App Registrations and Service Principals for missing owners, expiring secrets, and over-permissioned Graph roles | Microsoft Entra ID, Microsoft Graph API, PowerShell, Python, OAuth 2.0 | Complete |
| [03 - Active Directory & Help Desk Troubleshooting Lab](./03-active-directory-homelab) | On-premises AD DS and DNS setup, PowerShell OU and user provisioning, GPO account lockout enforcement, Windows 11 domain join, and Tier 1 lockout resolution | Windows Server 2022, Windows 11 Enterprise, Oracle VirtualBox, Active Directory, GPO, PowerShell | Complete |
| 04 - Intune Zero-Trust Compliance & Endpoint Self-Healing Pipeline | Device compliance baselines, Entra Conditional Access enforcement, and automated remediation scripts | Microsoft Intune, PowerShell, Entra ID Conditional Access, Python, SQLite | Planned |
| 05 - Azure Secure Network & Governance Landing Zone (IaC) | Segmented VNets/NSGs, Entra group-based RBAC, Key Vault, and Azure Policy guardrails | Terraform, Microsoft Azure, Entra ID, Azure CLI | Planned |

## Core Focus

This repository tracks practical lab work across identity lifecycle management, least-privilege access design, and automated auditing:

- Non-interactive Service Principal authentication using OAuth 2.0 client credentials instead of personal admin logins
- Scoped Microsoft Graph API permissions trimmed to what each script actually needs
- Reproducible PowerShell and Python tooling that outputs timestamped CSV and HTML audit reports for review
- Secret hygiene practices including runtime credential prompts, `.gitignore` rules, and credential rotation

## How to Review a Project

Open any numbered project folder to view its `README.md`, runnable scripts, and sanitized audit outputs or screenshots.
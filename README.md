# IAM and Cloud Security Portfolio

Hands-on identity automation and cloud security labs built by Kianu Louis. Each project runs against a live cloud tenant and documents the exact permissions and auth flow used. Sanitized logs and terminal screenshots are stored under each folder as proof of execution.

LinkedIn: https://www.linkedin.com/in/kianulouis

## Projects

| Project | Focus Area | Stack | Status |
| :--- | :--- | :--- | :--- |
| [01 - Entra ID JML Automation & Hygiene Audit](./01-entra-jml-automation/) | Automated user onboarding, department-based RBAC group assignment, and directory hygiene reporting | Microsoft Entra ID, Microsoft Graph API, PowerShell, OAuth 2.0 | Complete |
| 02 - Non-Human Identity (NHI) & Service Principal Governance Toolkit | Auditing App Registrations and Service Principals for missing owners, expiring secrets, and over-privileged Graph permissions with automated risk scoring | Microsoft Entra ID, Microsoft Graph API, PowerShell, Python | In Progress |

## Core Focus

This repository tracks practical lab work across identity lifecycle management, least-privilege access design, and automated auditing:

- Non-interactive Service Principal authentication using OAuth 2.0 client credentials instead of personal admin logins
- Scoped Microsoft Graph API permissions trimmed to what each script actually needs
- Reproducible PowerShell tooling that outputs timestamped CSV audit logs for review
- Secret hygiene practices including runtime credential prompts, `.gitignore` rules, and credential rotation

## How to Review a Project

Open any numbered project folder to view its `README.md`, runnable scripts under `scripts/`, and sanitized terminal outputs and CSV reports under `evidence/`.

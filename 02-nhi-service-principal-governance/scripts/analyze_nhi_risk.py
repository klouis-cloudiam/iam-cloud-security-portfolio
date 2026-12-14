import csv
import html
import json
from datetime import datetime, timezone
from pathlib import Path

HIGH_RISK_ROLES = {
    "Directory.ReadWrite.All",
    "RoleManagement.ReadWrite.Directory",
    "AppRoleAssignment.ReadWrite.All",
    "Application.ReadWrite.All",
    "Mail.ReadWrite",
    "User.ReadWrite.All",
}

def parse_iso(ts: str) -> datetime:
    clean = ts.replace("Z", "").split(".")[0]
    return datetime.fromisoformat(clean).replace(tzinfo=timezone.utc)

def mask_id(app_id: str) -> str:
    return f"{app_id[:8]}-xxxx-xxxx-xxxx-xxxxxxxxxxxx" if app_id else "unknown"

def main() -> None:
    base_dir = Path(__file__).resolve().parent.parent
    raw_path = base_dir / "reports" / "nhi_inventory.raw.json"
    if not raw_path.exists():
        raise FileNotFoundError(f"Missing {raw_path}. Run Get-NHIInventory.ps1 first.")

    apps = json.loads(raw_path.read_text(encoding="utf-8-sig"))
    if isinstance(apps, dict):
        apps = [apps]

    now = datetime.now(timezone.utc)
    rows = []

    for app in apps:
        findings = []
        severity = "Low"

        owner_count = app.get("OwnerCount", 0)
        if owner_count == 0:
            findings.append("Orphaned app (0 owners)")
            severity = "Medium"

        roles = app.get("GraphRoles") or []
        if isinstance(roles, str):
            roles = [roles]
        risky_roles = sorted(set(roles) & HIGH_RISK_ROLES)
        if risky_roles:
            findings.append(f"Over-privileged Graph roles: {', '.join(risky_roles)}")
            severity = "High"

        creds = app.get("Credentials") or []
        if isinstance(creds, dict):
            creds = [creds]

        for cred in creds:
            end_str = cred.get("EndDateTime")
            start_str = cred.get("StartDateTime")
            if not end_str:
                continue
            end_dt = parse_iso(end_str)
            days_left = (end_dt - now).days

            if days_left < 0:
                findings.append(f"Expired {cred.get('Type')} ({abs(days_left)}d ago)")
                severity = "High"
            elif days_left <= 30:
                findings.append(f"{cred.get('Type')} expires in {days_left}d")
                if severity != "High":
                    severity = "Medium"

            if start_str:
                lifetime = (end_dt - parse_iso(start_str)).days
                if lifetime > 180:
                    findings.append(f"Long-lived {cred.get('Type')} ({lifetime}d lifetime)")
                    if severity != "High":
                        severity = "Medium"

        rows.append({
            "AppName": app.get("DisplayName", "Unnamed"),
            "SanitizedAppId": mask_id(app.get("AppId", "")),
            "Owners": owner_count,
            "CredCount": len(creds),
            "GraphRoles": "; ".join(roles) if roles else "None",
            "Severity": severity,
            "Findings": " | ".join(findings) if findings else "Compliant",
        })

    rank = {"High": 0, "Medium": 1, "Low": 2}
    rows.sort(key=lambda r: (rank[r["Severity"]], r["AppName"]))

    stamp = now.strftime("%Y%m%d")
    csv_path = base_dir / "reports" / f"nhi_risk_report_{stamp}.csv"
    with csv_path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0].keys()) if rows else [])
        writer.writeheader()
        writer.writerows(rows)

    high_cnt = sum(1 for r in rows if r["Severity"] == "High")
    med_cnt = sum(1 for r in rows if r["Severity"] == "Medium")
    low_cnt = sum(1 for r in rows if r["Severity"] == "Low")

    table_rows = "\n".join(
        f"<tr class='{r['Severity'].lower()}'>"
        f"<td>{html.escape(r['AppName'])}</td>"
        f"<td><code>{html.escape(r['SanitizedAppId'])}</code></td>"
        f"<td>{r['Owners']}</td>"
        f"<td>{r['CredCount']}</td>"
        f"<td>{html.escape(r['GraphRoles'])}</td>"
        f"<td><strong>{r['Severity']}</strong></td>"
        f"<td>{html.escape(r['Findings'])}</td></tr>"
        for r in rows
    )

    html_doc = f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Entra ID NHI Governance Scorecard</title>
<style>
  body {{ font-family: Segoe UI, Arial, sans-serif; margin: 32px; background: #0d1117; color: #e6edf3; }}
  h1 {{ margin-bottom: 4px; }}
  .meta {{ color: #8b949e; margin-bottom: 20px; }}
  .cards {{ display: flex; gap: 16px; margin-bottom: 24px; }}
  .card {{ background: #161b22; border: 1px solid #30363d; border-radius: 8px; padding: 14px 20px; min-width: 120px; }}
  .card span {{ display: block; font-size: 26px; font-weight: bold; }}
  table {{ width: 100%; border-collapse: collapse; background: #161b22; }}
  th, td {{ border: 1px solid #30363d; padding: 10px; text-align: left; font-size: 14px; }}
  th {{ background: #21262d; }}
  tr.high td:nth-child(6) {{ color: #ff7b72; }}
  tr.medium td:nth-child(6) {{ color: #d29922; }}
  tr.low td:nth-child(6) {{ color: #3fb950; }}
</style>
</head>
<body>
  <h1>Entra ID Non-Human Identity (NHI) Scorecard</h1>
  <div class="meta">Generated {now.strftime("%Y-%m-%d %H:%M UTC")} | Sanitized App IDs</div>
  <div class="cards">
    <div class="card">Total Apps<span>{len(rows)}</span></div>
    <div class="card">High Risk<span style="color:#ff7b72">{high_cnt}</span></div>
    <div class="card">Medium Risk<span style="color:#d29922">{med_cnt}</span></div>
    <div class="card">Low / Clean<span style="color:#3fb950">{low_cnt}</span></div>
  </div>
  <table>
    <thead><tr><th>App Name</th><th>Sanitized App ID</th><th>Owners</th><th>Creds</th><th>Graph App Roles</th><th>Severity</th><th>Findings</th></tr></thead>
    <tbody>{table_rows}</tbody>
  </table>
</body>
</html>
"""
    html_path = base_dir / "reports" / f"nhi_scorecard_{stamp}.html"
    html_path.write_text(html_doc, encoding="utf-8")

    print(f"Analyzed {len(rows)} apps -> High: {high_cnt}, Medium: {med_cnt}, Low: {low_cnt}")
    print(f"CSV:  {csv_path}")
    print(f"HTML: {html_path}")

if __name__ == "__main__":
    main()

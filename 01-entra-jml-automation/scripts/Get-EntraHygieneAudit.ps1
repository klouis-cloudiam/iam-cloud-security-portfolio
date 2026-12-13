<#
.SYNOPSIS
    Audits Entra ID accounts for identity hygiene risks (missing department attributes, disabled accounts, external guests).
#>
param(
    [string]$ReportPath = ".\evidence\identity_hygiene_audit.csv"
)

if (-not (Get-MgContext)) {
    throw "Not connected to Microsoft Graph. Authenticate with your Service Principal first."
}

Write-Host "Running Entra ID Identity Hygiene Audit..." -ForegroundColor Cyan
$Uri = "https://graph.microsoft.com/v1.0/users?`$select=id,displayName,userPrincipalName,department,jobTitle,userType,accountEnabled,createdDateTime"
$AllUsers = (Invoke-MgGraphRequest -Method GET -Uri $Uri).value

$AuditResults = foreach ($User in $AllUsers) {
    $Flags = @()
    if ($User.accountEnabled -eq $false) { $Flags += "Disabled Account" }
    if ($User.userType -eq "Guest")      { $Flags += "External Guest" }
    if ([string]::IsNullOrWhiteSpace($User.department)) { $Flags += "Missing Department Attribute" }

    [PSCustomObject]@{
        DisplayName       = $User.displayName
        UserPrincipalName = $User.userPrincipalName
        Department        = if ($User.department) { $User.department } else { "UNASSIGNED" }
        JobTitle          = $User.jobTitle
        UserType          = $User.userType
        AccountEnabled    = $User.accountEnabled
        CreatedDateTime   = $User.createdDateTime
        HygieneStatus     = if ($Flags.Count -gt 0) { $Flags -join "; " } else { "Compliant" }
    }
}

$AuditResults | Export-Csv -Path $ReportPath -NoTypeInformation
$FlaggedCount = ($AuditResults | Where-Object { $_.HygieneStatus -ne "Compliant" }).Count

Write-Host "[SUCCESS] Audited $($AuditResults.Count) accounts ($FlaggedCount flagged). Saved to $ReportPath" -ForegroundColor Green

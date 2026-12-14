param(
    [string]$TenantId,
    [string]$ClientId
)

$ErrorActionPreference = "Stop"

if (-not $TenantId) { $TenantId = Read-Host "Enter Directory (Tenant) ID" }
if (-not $ClientId) { $ClientId = Read-Host "Enter Auditor Application (Client) ID" }
$SecretSecure = Read-Host "Enter Auditor Client Secret" -AsSecureString

$Bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecretSecure)
try {
    $ClientSecret = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($Bstr)
} finally {
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr)
}

$TokenUri = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/token"
$TokenBody = @{
    client_id     = $ClientId
    scope         = "https://graph.microsoft.com/.default"
    client_secret = $ClientSecret
    grant_type    = "client_credentials"
}
$TokenResponse = Invoke-RestMethod -Method Post -Uri $TokenUri -Body $TokenBody
$Headers = @{ Authorization = "Bearer $($TokenResponse.access_token)" }

function Invoke-GraphGetAll {
    param([string]$Uri)
    $Items = @()
    while ($Uri) {
        $Resp = Invoke-RestMethod -Method Get -Uri $Uri -Headers $Headers
        if ($Resp.value) { $Items += $Resp.value }
        $Uri = $Resp.'@odata.nextLink'
    }
    return $Items
}

$GraphSpUri = "https://graph.microsoft.com/v1.0/servicePrincipals?`$filter=appId%20eq%20'00000003-0000-0000-c000-000000000000'&`$select=appRoles"
$GraphSp = Invoke-GraphGetAll -Uri $GraphSpUri
$RoleLookup = @{}
foreach ($Role in $GraphSp[0].appRoles) {
    $RoleLookup[$Role.id] = $Role.value
}

$AppsUri = "https://graph.microsoft.com/v1.0/applications?`$select=id,appId,displayName,createdDateTime,passwordCredentials,keyCredentials,requiredResourceAccess"
$Apps = Invoke-GraphGetAll -Uri $AppsUri

$Inventory = foreach ($App in $Apps) {
    $Owners = Invoke-GraphGetAll -Uri "https://graph.microsoft.com/v1.0/applications/$($App.id)/owners?`$select=id,displayName,userPrincipalName"

    $GraphRoles = @()
    foreach ($Resource in $App.requiredResourceAccess) {
        if ($Resource.resourceAppId -eq "00000003-0000-0000-c000-000000000000") {
            foreach ($Access in $Resource.resourceAccess) {
                if ($Access.type -eq "Role") {
                    $RoleName = if ($RoleLookup.ContainsKey($Access.id)) { $RoleLookup[$Access.id] } else { $Access.id }
                    $GraphRoles += $RoleName
                }
            }
        }
    }

    $Secrets = foreach ($Cred in $App.passwordCredentials) {
        [PSCustomObject]@{
            Type          = "ClientSecret"
            DisplayName   = $Cred.displayName
            StartDateTime = $Cred.startDateTime
            EndDateTime   = $Cred.endDateTime
        }
    }
    $Certs = foreach ($Cred in $App.keyCredentials) {
        [PSCustomObject]@{
            Type          = "Certificate"
            DisplayName   = $Cred.displayName
            StartDateTime = $Cred.startDateTime
            EndDateTime   = $Cred.endDateTime
        }
    }

    [PSCustomObject]@{
        DisplayName = $App.displayName
        AppId       = $App.appId
        Created     = $App.createdDateTime
        OwnerCount  = @($Owners).Count
        GraphRoles  = @($GraphRoles)
        Credentials = @($Secrets) + @($Certs)
    }
}

$OutPath = Join-Path $PSScriptRoot "..\reports\nhi_inventory.raw.json"
@($Inventory) | ConvertTo-Json -Depth 10 | Set-Content -Path $OutPath -Encoding UTF8
Write-Host "Exported $(@($Inventory).Count) App Registrations to $OutPath" -ForegroundColor Green

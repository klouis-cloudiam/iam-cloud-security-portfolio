<#
.SYNOPSIS
    Automates Entra ID user onboarding and department-based group assignment via Microsoft Graph API.
#>
param(
    [string]$CsvPath = ".\new_hires.csv",
    [string]$LogPath = ".\evidence\onboarding_log.csv"
)

if (-not (Get-MgContext)) {
    throw "Not connected to Microsoft Graph. Authenticate with your Service Principal first."
}

$FinanceGroup = (Invoke-MgGraphRequest -Method GET -Uri "https://graph.microsoft.com/v1.0/groups?`$filter=displayName eq 'SG-Finance-Dept'").value | Select-Object -First 1
if (-not $FinanceGroup) {
    throw "Security group 'SG-Finance-Dept' not found."
}

$NewHires = Import-Csv -Path $CsvPath
$Results = @()

foreach ($User in $NewHires) {
    $TempPassword = "Lab!" + (Get-Random -Minimum 100000 -Maximum 999999) + "Az#"

    $UserBody = @{
        accountEnabled    = $true
        displayName       = $User.DisplayName
        givenName         = $User.FirstName
        surname           = $User.LastName
        mailNickname      = $User.MailNickname
        userPrincipalName = $User.UserPrincipalName
        department        = $User.Department
        jobTitle          = $User.JobTitle
        passwordProfile   = @{
            forceChangePasswordNextSignIn = $true
            password                      = $TempPassword
        }
    } | ConvertTo-Json -Depth 3

    $GroupAssigned = "None"

    try {
        $CreatedUser = Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/users" -Body $UserBody -ContentType "application/json"
        Write-Host "[SUCCESS] Created $($User.UserPrincipalName) ($($User.Department))" -ForegroundColor Green

        if ($User.Department -eq "Finance") {
            $MemberBody = @{
                "@odata.id" = "https://graph.microsoft.com/v1.0/directoryObjects/$($CreatedUser.id)"
            } | ConvertTo-Json
            Invoke-MgGraphRequest -Method POST -Uri "https://graph.microsoft.com/v1.0/groups/$($FinanceGroup.id)/members/`$ref" -Body $MemberBody -ContentType "application/json"
            $GroupAssigned = "SG-Finance-Dept"
            Write-Host "   -> Added to SG-Finance-Dept" -ForegroundColor Cyan
        }

        $Status  = "Created"
        $Details = "ObjectId: $($CreatedUser.id)"
    }
    catch {
        Write-Host "[ERROR] Failed for $($User.UserPrincipalName): $($_.Exception.Message)" -ForegroundColor Red
        $Status  = "Failed"
        $Details = $_.Exception.Message
    }

    $Results += [PSCustomObject]@{
        Timestamp         = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
        UserPrincipalName = $User.UserPrincipalName
        Department        = $User.Department
        GroupAssigned     = $GroupAssigned
        Status            = $Status
        Details           = $Details
    }
}

$Results | Export-Csv -Path $LogPath -NoTypeInformation
Write-Host "`nOnboarding complete. Audit log saved to $LogPath" -ForegroundColor Green

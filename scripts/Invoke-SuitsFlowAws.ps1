#Requires -Version 7.0
param(
    [Parameter(Mandatory)]
    [ValidateSet('Setup', 'Login', 'Identity', 'Init', 'Plan', 'ApplyBootstrapPlan', 'ApplyFoundationPlan')]
    [string]$Action,
    [ValidateSet('bootstrap', 'foundation')]
    [string]$Stack = 'foundation'
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$localAws = Join-Path $projectRoot '.local/aws'
$configPath = Join-Path $localAws 'config'
$credentialsPath = Join-Path $localAws 'credentials'
$awsPath = (Get-Command aws -ErrorAction Stop).Source

if ($Action -eq 'Setup') {
    New-Item -ItemType Directory -Path $localAws -Force | Out-Null
    if (-not (Test-Path -LiteralPath $configPath)) {
        @'
[profile suitsflow-login]
region = us-east-1
output = json

[profile suitsflow-personal]
region = us-east-1
output = json
credential_process = aws configure export-credentials --profile suitsflow-login --format process
'@ | Set-Content -LiteralPath $configPath -Encoding utf8
    }
    if (-not (Test-Path -LiteralPath $credentialsPath)) {
        Set-Content -LiteralPath $credentialsPath -Value '' -Encoding utf8
    }
    Write-Output 'Project-local configuration prepared. Existing workstation AWS files were not read or changed.'
    exit 0
}
if (-not (Test-Path -LiteralPath $configPath)) { throw 'Run Setup first.' }
$accountPath = Join-Path $localAws 'account-id'
if (-not (Test-Path -LiteralPath $accountPath)) { throw 'Set the expected account in .local/aws/account-id.' }
$accountId = (Get-Content -LiteralPath $accountPath -Raw).Trim()
if ($accountId -notmatch '^[0-9]{12}$') { throw 'Expected a 12-digit AWS account ID.' }

function Invoke-Isolated([string]$Executable, [string[]]$Arguments, [bool]$Capture = $false) {
    $start = [System.Diagnostics.ProcessStartInfo]::new()
    $start.FileName = $Executable
    $start.WorkingDirectory = $projectRoot
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    # Remove inherited AWS settings by name without inspecting credential values.
    foreach ($name in @($start.Environment.Keys)) {
        if ($name -like 'AWS_*' -or $name -like 'TF_CLI_ARGS*') { $start.Environment.Remove($name) | Out-Null }
    }
    $start.Environment['AWS_CONFIG_FILE'] = $configPath
    $start.Environment['AWS_SHARED_CREDENTIALS_FILE'] = $credentialsPath
    $start.Environment['AWS_LOGIN_CACHE_DIRECTORY'] = Join-Path $localAws 'login-cache'
    $start.Environment['AWS_PROFILE'] = 'suitsflow-personal'
    $start.Environment['AWS_REGION'] = 'us-east-1'
    $start.Environment['AWS_DEFAULT_REGION'] = 'us-east-1'
    $start.Environment['AWS_EC2_METADATA_DISABLED'] = 'true'
    $start.Environment['AWS_PAGER'] = ''
    foreach ($argument in $Arguments) { $start.ArgumentList.Add($argument) }
    $start.RedirectStandardOutput = $Capture
    $process = [System.Diagnostics.Process]::Start($start)
    if ($Capture) { $output = $process.StandardOutput.ReadToEnd() }
    $process.WaitForExit()
    if ($process.ExitCode -ne 0) { throw "Command failed with exit code $($process.ExitCode)." }
    if ($Capture) { return $output }
}

if ($Action -eq 'Login') {
    Invoke-Isolated $awsPath @('login', '--profile', 'suitsflow-login', '--region', 'us-east-1')
    Write-Output 'Now run Identity to verify the personal account before using Terraform.'
    exit 0
}
$identity = Invoke-Isolated $awsPath @('sts', 'get-caller-identity', '--profile', 'suitsflow-personal') $true | ConvertFrom-Json
if ($identity.Account -ne $accountId) { throw 'Wrong AWS account for this SuitsFlow deployment.' }
if ($identity.Arn -match ':root$') { throw 'Use a non-root IAM identity for project development and Terraform.' }
if ($Action -eq 'Identity') {
    $identity | Select-Object Account, Arn | Format-List
    exit 0
}
$terraformPath = Join-Path $projectRoot '.local/tools/terraform.exe'
if (-not (Test-Path -LiteralPath $terraformPath)) { $terraformPath = (Get-Command terraform -ErrorAction Stop).Source }
$stackPath = Join-Path $projectRoot "infra/$Stack"
if ($Action -eq 'Init') {
    $initArguments = @("-chdir=$stackPath", 'init')
    if ($Stack -eq 'foundation') {
        $initArguments += @('-reconfigure', "-backend-config=bucket=suitsflow-$accountId-us-east-1-tfstate", "-backend-config=allowed_account_ids=[`"$accountId`"]")
    }
    Invoke-Isolated $terraformPath $initArguments
    Write-Output "Terraform initialized the $Stack stack."
} elseif ($Action -in @('ApplyBootstrapPlan', 'ApplyFoundationPlan')) {
    $expectedAction = "Apply${Stack}Plan"
    if ($Action -ne $expectedAction) { throw "$Action does not match -Stack $Stack." }
    Invoke-Isolated $terraformPath @("-chdir=$stackPath", 'apply', 'review.tfplan')
    Write-Output "Terraform applied the saved $Stack plan."
} else {
    Invoke-Isolated $terraformPath @("-chdir=$stackPath", 'plan', "-var=aws_account_id=$accountId", '-out=review.tfplan')
    Write-Output "Terraform saved the plan to $(Join-Path $stackPath 'review.tfplan')."
}

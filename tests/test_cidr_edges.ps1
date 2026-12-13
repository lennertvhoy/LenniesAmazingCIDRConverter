Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$scriptPath = Join-Path $repoRoot 'labs/Lab-Subnetten.ps1'

# Load function definitions from Lab-Subnetten.ps1 without executing its CLI entrypoint.
$tokens = $null
$parseErrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($scriptPath, [ref]$tokens, [ref]$parseErrors)
if ($parseErrors.Count -gt 0) {
    throw "Failed to parse ${scriptPath}: $($parseErrors[0].Message)"
}
foreach ($fn in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) {
    Invoke-Expression $fn.Extent.Text
}

$script:Passed = 0

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) {
        throw "ASSERTION FAILED: $Message"
    }
    $script:Passed++
}

function Assert-Equal {
    param($Actual, $Expected, [string]$Label)
    if ($Actual -ne $Expected) {
        throw "ASSERTION FAILED [$Label]: expected '$Expected', got '$Actual'"
    }
    $script:Passed++
}

function Assert-Throws {
    param([scriptblock]$Block, [string]$Label)
    $threw = $false
    try {
        & $Block | Out-Null
    } catch {
        $threw = $true
    }
    if (-not $threw) {
        throw "ASSERTION FAILED [$Label]: expected an exception, but none was thrown"
    }
    $script:Passed++
}

function Invoke-LabCli {
    param([string[]]$CliArgs)
    $out = & pwsh -NoProfile -File $scriptPath @CliArgs 2>&1 | Out-String
    return [pscustomobject]@{
        ExitCode = $LASTEXITCODE
        Output   = $out
    }
}

# 1. Built-in 12-exercise lab check
$checkRes = Invoke-LabCli @('-Check')
Assert-Equal $checkRes.ExitCode 0 'CLI -Check exit code'
Assert-True ($checkRes.Output -match '12/12 oefeningen kloppen') 'CLI -Check summary'

# 2. /0 (default route supernet)
$s0 = New-Subnet -Netwerk (ConvertFrom-IPv4 '0.0.0.0') -Prefix 0 -Nr 1
Assert-Equal $s0.Cidr '0.0.0.0/0' '/0 Cidr'
Assert-Equal $s0.Masker '0.0.0.0' '/0 Masker'
Assert-Equal $s0.Bereik '0.0.0.1 - 255.255.255.254' '/0 Usable range'
Assert-Equal (ConvertTo-IPv4 $s0.Broadcast) '255.255.255.255' '/0 Broadcast'
Assert-Equal $s0.Bruikbaar ([long]4294967294) '/0 Host count'

$plan0 = New-GelijkPlan -Netwerk '0.0.0.0' -Prefix 0 -Aantal 2
Assert-Equal $plan0.NieuwPrefix 1 '/0 split into 2 new prefix'
Assert-Equal $plan0.Subnetten[0].Cidr '0.0.0.0/1' '/0 split subnet 1'
Assert-Equal $plan0.Subnetten[1].Cidr '128.0.0.0/1' '/0 split subnet 2'

$cli0 = Invoke-LabCli @('-Network', '0.0.0.0/0', '-Subnets', '2', '-NoPause')
Assert-Equal $cli0.ExitCode 0 'CLI /0 exit code'
Assert-True ($cli0.Output -match '0\.0\.0\.0/1') 'CLI /0 subnet 1'
Assert-True ($cli0.Output -match '128\.0\.0\.0/1') 'CLI /0 subnet 2'

# 3. /24 standard subnet
$s24 = New-Subnet -Netwerk (ConvertFrom-IPv4 '192.0.2.0') -Prefix 24 -Nr 1
Assert-Equal $s24.Cidr '192.0.2.0/24' '/24 Cidr'
Assert-Equal $s24.Masker '255.255.255.0' '/24 Masker'
Assert-Equal $s24.Bereik '192.0.2.1 - 192.0.2.254' '/24 Usable range'
Assert-Equal (ConvertTo-IPv4 $s24.Broadcast) '192.0.2.255' '/24 Broadcast'
Assert-Equal $s24.Bruikbaar ([long]254) '/24 Host count'

$cli24 = Invoke-LabCli @('-Network', '192.0.2.0/24', '-Subnets', '4', '-NoPause')
Assert-Equal $cli24.ExitCode 0 'CLI /24 exit code'
Assert-True ($cli24.Output -match '192\.0\.2\.0/26') 'CLI /24 subnet 1'
Assert-True ($cli24.Output -match '192\.0\.2\.192/26') 'CLI /24 subnet 4'
Assert-True ($cli24.Output -match '192\.0\.2\.255') 'CLI /24 broadcast 4'

# 4. /31 point-to-point (RFC 3021) and /32 host route
$s31 = New-Subnet -Netwerk (ConvertFrom-IPv4 '203.0.113.0') -Prefix 31 -Nr 1
Assert-Equal $s31.Cidr '203.0.113.0/31' '/31 Cidr'
Assert-Equal $s31.Masker '255.255.255.254' '/31 Masker'
Assert-Equal $s31.Bereik '203.0.113.0 - 203.0.113.1' '/31 Usable range'
Assert-Equal (ConvertTo-IPv4 $s31.Broadcast) '203.0.113.1' '/31 Broadcast'
Assert-Equal $s31.Bruikbaar ([long]2) '/31 Host count'

$s32 = New-Subnet -Netwerk (ConvertFrom-IPv4 '203.0.113.42') -Prefix 32 -Nr 1
Assert-Equal $s32.Cidr '203.0.113.42/32' '/32 Cidr'
Assert-Equal $s32.Masker '255.255.255.255' '/32 Masker'
Assert-Equal $s32.Bereik '203.0.113.42 - 203.0.113.42' '/32 Usable range'
Assert-Equal (ConvertTo-IPv4 $s32.Broadcast) '203.0.113.42' '/32 Broadcast'
Assert-Equal $s32.Bruikbaar ([long]1) '/32 Host count'

# /31 and /32 cannot be subdivided further via CLI (must exit non-zero)
$cli31 = Invoke-LabCli @('-Network', '203.0.113.0/31', '-Subnets', '2', '-NoPause')
Assert-Equal $cli31.ExitCode 1 'CLI /31 subdivision rejected'
$cli32 = Invoke-LabCli @('-Network', '203.0.113.42/32', '-Subnets', '2', '-NoPause')
Assert-Equal $cli32.ExitCode 1 'CLI /32 subdivision rejected'

# 5. Non-network-aligned IP input normalization
$aligned24 = ConvertFrom-NetwerkTekst '198.51.100.77/24'
Assert-Equal $aligned24.Netwerk '198.51.100.0' 'Non-aligned /24 network'
Assert-Equal $aligned24.Prefix 24 'Non-aligned /24 prefix'
Assert-True ($aligned24.Opmerking.Length -gt 0) 'Non-aligned /24 warning note'

$aligned26 = ConvertFrom-NetwerkTekst '203.0.113.195/26'
Assert-Equal $aligned26.Netwerk '203.0.113.192' 'Non-aligned /26 network'
Assert-Equal $aligned26.Prefix 26 'Non-aligned /26 prefix'

$cliNonAligned = Invoke-LabCli @('-Network', '198.51.100.77/24', '-Subnets', '4', '-NoPause')
Assert-Equal $cliNonAligned.ExitCode 0 'CLI non-aligned exit code'
Assert-True ($cliNonAligned.Output -match '198\.51\.100\.0/24') 'CLI non-aligned normalized network'
Assert-True ($cliNonAligned.Output -match '198\.51\.100\.0/26') 'CLI non-aligned subnet 1'

# 6. Invalid CIDR and address rejection
Assert-Throws { ConvertFrom-NetwerkTekst '192.0.2.0/33' } 'Reject /33'
Assert-Throws { ConvertFrom-NetwerkTekst '192.0.2.0/99' } 'Reject /99'
Assert-Throws { ConvertFrom-NetwerkTekst '999.0.0.1/24' } 'Reject invalid octet'
Assert-Throws { ConvertFrom-NetwerkTekst '192.0.2.0 255.0.255.0' } 'Reject non-contiguous mask'
Assert-Throws { ConvertFrom-NetwerkTekst 'not-a-cidr' } 'Reject malformed input'

$cli33 = Invoke-LabCli @('-Network', '192.0.2.0/33', '-Subnets', '2', '-NoPause')
Assert-Equal $cli33.ExitCode 1 'CLI /33 exit code'
Assert-True ($cli33.Output -match 'FOUT:') 'CLI /33 error output'

Write-Host "PASS: $($script:Passed) CIDR edge assertions passed."
$global:LASTEXITCODE = 0
exit 0

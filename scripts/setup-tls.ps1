[CmdletBinding()]
param(
    [switch]$Force,
    [switch]$NoHostInstall,
    [switch]$InstallOnly
)

$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$certsDir = Join-Path $repoRoot "docker\nginx\certs"
$caKeyPath = Join-Path $certsDir "asvp-root-ca.key"
$caCrtPath = Join-Path $certsDir "asvp-root-ca.crt"
$serverKeyPath = Join-Path $certsDir "local.com.key"
$serverCsrPath = Join-Path $certsDir "local.com.csr"
$serverCrtPath = Join-Path $certsDir "local.com.crt"
$domains = @(
    "asvp.local.com",
    "vite.local.com",
    "fixture.local.com",
    "docs.asvp.local.com"
)
$requiredSans = $domains + @("*.local.com")

function Resolve-OpenSslBinary {
    $cmd = Get-Command openssl -ErrorAction SilentlyContinue
    if ($cmd) {
        return $cmd.Source
    }
    foreach ($candidate in @(
        "C:\Program Files\Git\mingw64\bin\openssl.exe",
        "C:\Program Files\Git\usr\bin\openssl.exe"
    )) {
        if (Test-Path $candidate) {
            return $candidate
        }
    }
    throw "OpenSSL binary not found. Install Git for Windows or OpenSSL and ensure it is in PATH."
}

function Invoke-OpenSsl {
    param(
        [string]$Binary,
        [string[]]$Arguments
    )
    & $Binary @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "OpenSSL command failed (exit $LASTEXITCODE): openssl $($Arguments -join ' ')"
    }
}

function Test-OpenSslOk {
    param(
        [string]$Binary,
        [string[]]$Arguments
    )
    & $Binary @Arguments 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
}

function Get-MissingServerSans {
    param(
        [string]$Binary,
        [string]$CertPath,
        [string[]]$ExpectedSans
    )
    $sanOutput = (& $Binary x509 -in $CertPath -noout -ext subjectAltName 2>$null) -join "`n"
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($sanOutput)) {
        return $ExpectedSans
    }
    $missing = @()
    foreach ($san in $ExpectedSans) {
        $pattern = "(?<![A-Za-z0-9.-])DNS:$([regex]::Escape($san))(?![A-Za-z0-9.-])"
        if ($sanOutput -notmatch $pattern) {
            $missing += $san
        }
    }
    return $missing
}

if ($InstallOnly) {
    if (-not (Test-Path $caCrtPath) -or -not (Test-Path $serverCrtPath)) {
        throw "Certificates not found in $certsDir. Run setup-tls.ps1 without -InstallOnly first."
    }
    Write-Output "[tls] InstallOnly mode: using existing certificates in $certsDir"
} else {
    $openssl = Resolve-OpenSslBinary
    New-Item -ItemType Directory -Force -Path $certsDir | Out-Null

    $caExists = (Test-Path $caKeyPath) -and (Test-Path $caCrtPath)
    $serverExists = (Test-Path $serverKeyPath) -and (Test-Path $serverCrtPath)

    $caValid = $false
    if ($caExists) {
        $caValid = Test-OpenSslOk -Binary $openssl -Arguments @("x509", "-in", $caCrtPath, "-noout", "-checkend", "86400")
    }

    $serverValid = $false
    $missingSans = @()
    $serverReason = ""
    if ($caValid -and $serverExists) {
        $chainOk = Test-OpenSslOk -Binary $openssl -Arguments @("verify", "-CAfile", $caCrtPath, $serverCrtPath)
        $notExpiring = Test-OpenSslOk -Binary $openssl -Arguments @("x509", "-in", $serverCrtPath, "-noout", "-checkend", "86400")
        $missingSans = Get-MissingServerSans -Binary $openssl -CertPath $serverCrtPath -ExpectedSans $requiredSans
        if ($chainOk -and $notExpiring -and $missingSans.Count -eq 0) {
            $serverValid = $true
        } elseif (-not $chainOk) {
            $serverReason = "server certificate does not chain to current Root CA"
        } elseif (-not $notExpiring) {
            $serverReason = "server certificate is expired or expires within 24 hours"
        } else {
            $serverReason = "server certificate is missing required SANs: $($missingSans -join ', ')"
        }
    } elseif ($caValid) {
        $serverReason = "server certificate or key does not exist"
    }

    if (-not $Force -and $caValid -and $serverValid) {
        Write-Output "[tls] Certificates already exist and cover all required SANs in $certsDir (use -Force to regenerate)."
    } else {
        if (-not $Force -and $caValid -and $serverReason) {
            Write-Output "[tls] Regenerating server certificate ($serverReason)..."
        }
        $tempId = [guid]::NewGuid().ToString("N").Substring(0, 8)
        $caCnfPath = Join-Path ([System.IO.Path]::GetTempPath()) "asvp-ca-$tempId.cnf"
        $srvCnfPath = Join-Path ([System.IO.Path]::GetTempPath()) "asvp-srv-$tempId.cnf"

        try {
            $caCnf = @"
[req]
default_bits = 4096
prompt = no
default_md = sha256
distinguished_name = dn
x509_extensions = v3_ca

[dn]
CN = ASVP Local Development Root CA
O = ASVP Local Dev
OU = Local Development

[v3_ca]
basicConstraints = critical,CA:TRUE,pathlen:0
keyUsage = critical,keyCertSign,cRLSign
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
"@
            Set-Content -Path $caCnfPath -Value $caCnf -Encoding Ascii

            $srvCnf = @"
[req]
default_bits = 2048
prompt = no
default_md = sha256
distinguished_name = dn
req_extensions = v3_req

[dn]
CN = asvp.local.com
O = ASVP Local Dev

[v3_req]
basicConstraints = critical,CA:FALSE
keyUsage = critical,digitalSignature,keyEncipherment
extendedKeyUsage = serverAuth
subjectKeyIdentifier = hash
subjectAltName = @alt_names

[v3_ext]
basicConstraints = critical,CA:FALSE
keyUsage = critical,digitalSignature,keyEncipherment
extendedKeyUsage = serverAuth
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid,issuer
subjectAltName = @alt_names

[alt_names]
DNS.1 = asvp.local.com
DNS.2 = vite.local.com
DNS.3 = fixture.local.com
DNS.4 = docs.asvp.local.com
DNS.5 = *.local.com
"@
            Set-Content -Path $srvCnfPath -Value $srvCnf -Encoding Ascii

            if ($Force -or -not $caValid) {
                Write-Output "[tls] Generating ASVP Local Development Root CA (RSA 4096, 3650 days)..."
                Invoke-OpenSsl -Binary $openssl -Arguments @("genrsa", "-out", $caKeyPath, "4096")
                Invoke-OpenSsl -Binary $openssl -Arguments @(
                    "req", "-x509", "-new", "-nodes",
                    "-key", $caKeyPath,
                    "-sha256", "-days", "3650",
                    "-out", $caCrtPath,
                    "-config", $caCnfPath
                )
            } else {
                Write-Output "[tls] Reusing existing valid Root CA in $certsDir"
            }

            Write-Output "[tls] Generating SAN server certificate for ASVP local domains (RSA 2048, 365 days)..."
            Invoke-OpenSsl -Binary $openssl -Arguments @("genrsa", "-out", $serverKeyPath, "2048")
            Invoke-OpenSsl -Binary $openssl -Arguments @(
                "req", "-new",
                "-key", $serverKeyPath,
                "-out", $serverCsrPath,
                "-config", $srvCnfPath
            )
            Invoke-OpenSsl -Binary $openssl -Arguments @(
                "x509", "-req",
                "-in", $serverCsrPath,
                "-CA", $caCrtPath,
                "-CAkey", $caKeyPath,
                "-CAcreateserial",
                "-out", $serverCrtPath,
                "-days", "365",
                "-sha256",
                "-extfile", $srvCnfPath,
                "-extensions", "v3_ext"
            )
        }
        finally {
            foreach ($tmp in @($caCnfPath, $srvCnfPath, $serverCsrPath)) {
                if (Test-Path $tmp) {
                    Remove-Item -Force $tmp
                }
            }
        }
    }

    Write-Output "[tls] Verifying certificate chain..."
    Invoke-OpenSsl -Binary $openssl -Arguments @("verify", "-CAfile", $caCrtPath, $serverCrtPath)

    if ($IsLinux) {
        chmod 644 $caCrtPath $serverCrtPath $serverKeyPath
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to set readable permissions on certificate files for nginx-unprivileged."
        }
    }
}

if ($NoHostInstall) {
    Write-Output "[tls] Skipping host trust store and hosts file installation (-NoHostInstall)."
    exit 0
}

if ($IsLinux -or $IsMacOS) {
    Write-Output "[tls] Host trust/hosts installation is automated only on Windows."
    exit 0
}

$certObj = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($caCrtPath)
$thumbprint = $certObj.Thumbprint
$alreadyTrusted = (Get-ChildItem Cert:\LocalMachine\Root, Cert:\CurrentUser\Root -ErrorAction SilentlyContinue |
    Where-Object { $_.Thumbprint -eq $thumbprint } |
    Measure-Object).Count -gt 0

$hostsPath = Join-Path $env:SystemRoot "System32\drivers\etc\hosts"
$hostsRaw = Get-Content -Path $hostsPath -Raw -ErrorAction Stop
$hostsMissing = @()
foreach ($domain in $domains) {
    if ($hostsRaw -notmatch "(?m)^\s*127\.0\.0\.1\s+.*\b$([regex]::Escape($domain))\b") {
        $hostsMissing += $domain
    }
}

$beginMarker = "# BEGIN ASVP LOCAL DOMAINS"
$endMarker = "# END ASVP LOCAL DOMAINS"
$pattern = "(?ms)\r?\n?$([regex]::Escape($beginMarker)).*?$([regex]::Escape($endMarker))\r?\n?"
$hasObsoleteDocsEntry = ($hostsRaw -match $pattern) -and ($Matches[0] -match '(?m)^\s*127\.0\.0\.1\s+.*\bdocs\.local\.com\b')

if ($alreadyTrusted -and $hostsMissing.Count -eq 0 -and -not $hasObsoleteDocsEntry) {
    Write-Output "[tls] Root CA is already trusted and all ASVP local domains are present in hosts."
    exit 0
}

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

if (-not $isAdmin) {
    Write-Output ""
    Write-Output "[tls] Certificates are ready at: $certsDir"
    Write-Output "[tls] Administrator privileges are required to trust the Root CA and update $hostsPath."
    Write-Output "[tls] Run the following command in PowerShell to complete Windows host setup:"
    Write-Output "Start-Process powershell -Verb RunAs -ArgumentList `"-NoProfile -ExecutionPolicy Bypass -File `"`"$repoRoot\scripts\setup-tls.ps1`"`" -InstallOnly`""
    exit 0
}

if (-not $alreadyTrusted) {
    Write-Output "[tls] Importing ASVP Root CA ($thumbprint) into Cert:\LocalMachine\Root..."
    Import-Certificate -FilePath $caCrtPath -CertStoreLocation "Cert:\LocalMachine\Root" | Out-Null
} else {
    Write-Output "[tls] ASVP Root CA ($thumbprint) is already trusted."
}

$blockLines = (@($beginMarker) + ($domains | ForEach-Object { "127.0.0.1 $_" }) + @($endMarker)) -join "`r`n"

$cleanedHosts = [regex]::Replace($hostsRaw, $pattern, "").TrimEnd("`r", "`n")
$newHosts = if ([string]::IsNullOrWhiteSpace($cleanedHosts)) {
    $blockLines + "`r`n"
} else {
    $cleanedHosts + "`r`n`r`n" + $blockLines + "`r`n"
}

Set-Content -Path $hostsPath -Value $newHosts -Encoding Ascii -NoNewline
Write-Output "[tls] Updated $hostsPath with ASVP local domain entries."

ipconfig /flushdns | Out-Null
Write-Output "[tls] Flushed Windows DNS cache. Browsers will now trust https://asvp.local.com and https://docs.asvp.local.com."
exit 0

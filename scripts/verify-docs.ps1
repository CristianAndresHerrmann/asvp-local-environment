[CmdletBinding()]
param(
    [switch]$ExpectClean,
    [switch]$ExpectDirty
)

$ErrorActionPreference = "Stop"

if ($ExpectClean -and $ExpectDirty) {
    throw "No se pueden especificar -ExpectClean y -ExpectDirty simultáneamente."
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Push-Location $repoRoot
try {
    function Resolve-OpenSsl {
        $cmd = Get-Command openssl -ErrorAction SilentlyContinue
        if ($cmd) { return $cmd.Source }
        foreach ($candidate in @(
            "C:\Program Files\Git\mingw64\bin\openssl.exe",
            "C:\Program Files\Git\usr\bin\openssl.exe"
        )) {
            if (Test-Path $candidate) { return $candidate }
        }
        throw "OpenSSL no encontrado."
    }

    $curlBin = if (Get-Command curl.exe -ErrorAction SilentlyContinue) { "curl.exe" } else { "curl" }
    $nullDev = if ($IsLinux -or $IsMacOS) { "/dev/null" } else { "NUL" }

    Write-Output "[verify-docs] Verificando configuración de Nginx..."
    docker compose exec -T proxy nginx -t
    if ($LASTEXITCODE -ne 0) { throw "nginx -t falló en el servicio proxy." }

    $caCrt = Join-Path $repoRoot "docker\nginx\certs\asvp-root-ca.crt"
    $srvCrt = Join-Path $repoRoot "docker\nginx\certs\local.com.crt"
    $tlsArgs = if ($IsLinux -or $IsMacOS) { @("--cacert", $caCrt) } else { @("--cacert", $caCrt, "--ssl-no-revoke") }
    $openssl = Resolve-OpenSsl

    & $openssl verify -CAfile $caCrt $srvCrt | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "La cadena del certificado TLS local no es válida." }

    $sanText = (& $openssl x509 -in $srvCrt -noout -ext subjectAltName) -join "`n"
    if ($LASTEXITCODE -ne 0) { throw "No se pudo leer subjectAltName de $srvCrt." }
    foreach ($expectedSan in @("asvp.local.com", "vite.local.com", "fixture.local.com", "docs.asvp.local.com", "*.local.com")) {
        if ($sanText -notmatch "(?<![A-Za-z0-9.-])DNS:$([regex]::Escape($expectedSan))(?![A-Za-z0-9.-])") {
            throw "El certificado TLS no incluye el SAN requerido: $expectedSan"
        }
    }
    Write-Output "[verify-docs] Certificado TLS válido y con todos los SAN requeridos."

    $httpPort = "80"
    $httpsPort = "443"
    if (Test-Path ".env") {
        $mHttp = Select-String -Path ".env" -Pattern '^PROXY_HTTP_PORT=(\d+)'
        if ($mHttp) { $httpPort = $mHttp.Matches[0].Groups[1].Value }
        $mHttps = Select-String -Path ".env" -Pattern '^PROXY_HTTPS_PORT=(\d+)'
        if ($mHttps) { $httpsPort = $mHttps.Matches[0].Groups[1].Value }
    }

    $httpUrl = if ($httpPort -eq "80") { "http://docs.asvp.local.com/" } else { "http://docs.asvp.local.com:${httpPort}/" }
    $redirectOutput = (& $curlBin -sS -o $nullDev -D - --resolve "docs.asvp.local.com:${httpPort}:127.0.0.1" $httpUrl) -join "`n"
    if ($LASTEXITCODE -ne 0) { throw "Falló la consulta HTTP a $httpUrl" }
    if ($redirectOutput -notmatch 'HTTP/\S+\s+301\b' -or $redirectOutput -notmatch '(?mi)^Location:\s*https://docs\.asvp\.local\.com/') {
        throw "Redirección HTTP->HTTPS inesperada:`n$redirectOutput"
    }
    Write-Output "[verify-docs] Redirección HTTP -> HTTPS (301) verificada."

    $routes = @(
        "/",
        "/index.html",
        "/project-status.html",
        "/roadmap.html",
        "/i1-01-plan-de-verificacion.html",
        "/i1-02-flujo-de-verificacion.html",
        "/i1-03-informe.html",
        "/i1-04-informe.html",
        "/i1-05-informe.html",
        "/i2-plan-del-incremento.html",
        "/i2-01-protocolo.html",
        "/documentacion-y-publicacion.html",
        "/anexos.html",
        "/styles.css",
        "/arquitectura.svg"
    )

    $httpsBase = if ($httpsPort -eq "443") { "https://docs.asvp.local.com" } else { "https://docs.asvp.local.com:${httpsPort}" }
    foreach ($route in $routes) {
        $status = (& $curlBin -sS -o $nullDev -w "%{http_code}" --resolve "docs.asvp.local.com:${httpsPort}:127.0.0.1" @tlsArgs "${httpsBase}${route}").Trim()
        if ($LASTEXITCODE -ne 0 -or $status -ne "200") {
            throw "Ruta ${httpsBase}${route} devolvió HTTP $status (esperado 200)."
        }
    }
    Write-Output "[verify-docs] Todas las rutas principales y recursos históricos ($($routes.Count)) devolvieron HTTP 200."

    $indexHtml = (& $curlBin -sS --resolve "docs.asvp.local.com:${httpsPort}:127.0.0.1" @tlsArgs "${httpsBase}/index.html") -join "`n"
    if ($LASTEXITCODE -ne 0 -or $indexHtml -notmatch '<title>.*ASVP</title>') {
        throw "El HTML de index.html no tiene la estructura esperada."
    }
    if ($ExpectClean) {
        if ($indexHtml -match 'Versión local modificada' -or $indexHtml -notmatch 'Acceso privado') {
            throw "Se esperaba vista limpia ('Acceso privado' sin marcador local modificado) en index.html."
        }
        Write-Output "[verify-docs] Marcador de versión limpia verificado."
    }
    if ($ExpectDirty) {
        if ($indexHtml -notmatch 'Versión local modificada' -or $indexHtml -notmatch 'Vista local \(sin confirmar\)') {
            throw "Se esperaba marcador de cambios locales sin confirmar en index.html."
        }
        Write-Output "[verify-docs] Marcador de versión local modificada verificado."
    }

    foreach ($check in @(
        @{ Domain = "asvp.local.com"; Path = "/healthz" },
        @{ Domain = "fixture.local.com"; Path = "/health" }
    )) {
        $targetBase = if ($httpsPort -eq "443") { "https://$($check.Domain)" } else { "https://$($check.Domain):${httpsPort}" }
        $st = (& $curlBin -sS -o $nullDev -w "%{http_code}" --resolve "$($check.Domain):${httpsPort}:127.0.0.1" @tlsArgs "${targetBase}$($check.Path)").Trim()
        if ($LASTEXITCODE -ne 0 -or $st -ne "200") {
            throw "Regresión HTTPS en ${targetBase}$($check.Path): HTTP $st"
        }
    }
    Write-Output "[verify-docs] Dominios existentes (asvp.local.com, fixture.local.com) verificados por HTTPS."
    Write-Output "[verify-docs] PASS: Documentación local y virtual hosts HTTPS validados."
}
finally {
    Pop-Location
}

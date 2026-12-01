param([string]$Image = 'localhost/seguranca-devops:1.0')
$ErrorActionPreference = 'Stop'
$name = 'segdevops-test-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
$cert = Join-Path ([System.IO.Path]::GetTempPath()) ($name + '.crt')
$created = $false
function Assert-Native([string]$Message) {
    if ($LASTEXITCODE -ne 0) { throw $Message }
}
try {
    podman run -d --name $name -p 127.0.0.1::8080 -p 127.0.0.1::8443 $Image
    Assert-Native 'Falha ao iniciar o contêiner.'
    $created = $true
    $httpPort = ((podman port $name 8080/tcp) -split ':')[-1]
    $httpsPort = ((podman port $name 8443/tcp) -split ':')[-1]
    $ready = $false
    for ($i = 0; $i -lt 60; $i++) {
        curl.exe -ksf "https://127.0.0.1:$httpsPort/" -o NUL 2>$null
        if ($LASTEXITCODE -eq 0) { $ready = $true; break }
        Start-Sleep -Seconds 1
    }
    if (-not $ready) { throw 'HTTPS não ficou disponível em 60 segundos.' }
    $headers = curl.exe -sS -D - -o NUL "http://127.0.0.1:$httpPort/"
    Assert-Native 'HTTP indisponível.'
    if (($headers -join "`n") -notmatch 'HTTP/1.1 301') { throw 'HTTP não redirecionou com 301.' }
    if (($headers -join "`n") -notmatch 'location: https://127.0.0.1:8443/') { throw 'Destino do redirecionamento incorreto.' }
    podman cp "${name}:/tmp/segdevops/tls/server.crt" $cert
    Assert-Native 'Não foi possível obter o certificado público.'
    $body = curl.exe --cacert $cert -fsS "https://127.0.0.1:$httpsPort/"
    Assert-Native 'Falha na verificação TLS ou resposta HTTPS.'
    if (($body -join "`n") -notmatch 'HAProxy') { throw 'Conteúdo da aplicação incorreto.' }
    podman exec $name apache2 -t -f /opt/app/apache.conf
    Assert-Native 'Configuração Apache inválida.'
    podman exec $name haproxy -c -f /opt/app/haproxy.cfg
    Assert-Native 'Configuração HAProxy inválida.'
    $uid = podman exec $name id -u
    Assert-Native 'Falha ao consultar UID.'
    if ($uid -ne '10001') { throw "UID inesperado: $uid" }
    podman healthcheck run $name
    Assert-Native 'Healthcheck falhou.'
    Write-Output 'PASS: HTTP 301, destino HTTPS, HTTPS 200, certificado/SAN, conteúdo, configurações, healthcheck e UID 10001.'
} catch {
    if ($created) { podman logs $name }
    throw
} finally {
    if ($created) {
        podman stop -t 5 $name | Out-Null
        podman rm $name | Out-Null
    }
    if (Test-Path -LiteralPath $cert) { Remove-Item -LiteralPath $cert }
}

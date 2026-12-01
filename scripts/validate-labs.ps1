param([ValidateRange(1,7)][int]$StartExercise = 1)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
New-Item -ItemType Directory -Force artifacts | Out-Null
$log = Join-Path (Get-Location) 'artifacts/validacao-local.txt'
function Run-Podman {
    Write-Host ('> podman ' + ($args -join ' '))
    & podman @args
    if ($LASTEXITCODE -ne 0) { throw ('Podman falhou: ' + ($args -join ' ')) }
}
$names = @('segdevops-nginx','segdevops-ubuntu','segdevops-web','segdevops-db','segdevops-db-persistente','segdevops-imagens','nginx_container','nginx_mario')
foreach ($name in $names) {
    podman container exists $name
    if ($LASTEXITCODE -eq 0) { throw "Nome ja ocupado; preserve o recurso existente: $name" }
}
Start-Transcript -Path $log -Append
try {
    if ($StartExercise -le 1) {
    Write-Host 'EXERCICIO 1'
    Run-Podman run -d --name segdevops-nginx docker.io/library/nginx:latest
    Run-Podman run -dit --name segdevops-ubuntu docker.io/library/ubuntu:latest bash
    Run-Podman exec segdevops-ubuntu cat /etc/os-release
    $running = @(podman ps --filter name=segdevops-nginx --filter name=segdevops-ubuntu --format '{{.Names}}')
    if ($running.Count -ne 2) { throw 'Esperados dois containers.' }
    Write-Host ('Containers do exercicio em execucao: ' + $running.Count)
    Run-Podman stop segdevops-nginx segdevops-ubuntu
    Run-Podman rm segdevops-nginx segdevops-ubuntu

    }
    if ($StartExercise -le 2) {
    Write-Host 'EXERCICIO 2'
    foreach ($hostPort in @(8081,8080)) {
        Run-Podman create --name segdevops-web -p "127.0.0.1:${hostPort}:8080" docker.io/library/nginx:latest
        Run-Podman cp config/nginx-8080.conf segdevops-web:/etc/nginx/conf.d/default.conf
        Run-Podman start segdevops-web
        Run-Podman port segdevops-web
        $status = curl.exe --retry 10 --retry-connrefused --retry-delay 1 -s -o NUL -w '%{http_code}' "http://127.0.0.1:$hostPort/"
        if ($LASTEXITCODE -ne 0 -or $status -ne '200') { throw "HTTP inesperado: $status" }
        Write-Host "HTTP $hostPort -> 8080: $status"
        Run-Podman stop segdevops-web
        Run-Podman rm segdevops-web
    }

    }
    if ($StartExercise -le 3) {
    Write-Host 'EXERCICIO 3'
    Run-Podman run -d --name segdevops-db --entrypoint sleep localhost/seguranca-devops:1.0 infinity
    Run-Podman cp sql/alunos.sql segdevops-db:/tmp/alunos.sql
    Run-Podman exec segdevops-db sh -c 'sqlite3 /tmp/alunos.db < /tmp/alunos.sql'
    $row = podman exec segdevops-db sqlite3 /tmp/alunos.db 'SELECT id, nome FROM alunos;'
    if ($LASTEXITCODE -ne 0 -or $row -ne '1|Joao') { throw 'Aluno ausente.' }
    Write-Host "Consulta: $row"
    Run-Podman stop segdevops-db
    Run-Podman rm segdevops-db

    }
    if ($StartExercise -le 4) {
    Write-Host 'EXERCICIO 4'
    Run-Podman machine ssh 'sudo install -d -o 10001 -g 10001 -m 0700 /var/tmp/segdevops-alunos'
    Run-Podman run -d --name segdevops-db-persistente --mount 'type=bind,src=/var/tmp/segdevops-alunos,dst=/dados' --entrypoint sleep localhost/seguranca-devops:1.0 infinity
    Run-Podman inspect segdevops-db-persistente --format '{{json .Mounts}}'
    Run-Podman cp sql/alunos.sql segdevops-db-persistente:/tmp/alunos.sql
    Run-Podman exec segdevops-db-persistente sh -c 'sqlite3 /dados/alunos.db < /tmp/alunos.sql'
    Run-Podman stop segdevops-db-persistente
    Run-Podman rm segdevops-db-persistente
    Run-Podman run -d --name segdevops-db-persistente --mount 'type=bind,src=/var/tmp/segdevops-alunos,dst=/dados' --entrypoint sleep localhost/seguranca-devops:1.0 infinity
    $persisted = podman exec segdevops-db-persistente sqlite3 /dados/alunos.db 'SELECT id, nome FROM alunos;'
    if ($LASTEXITCODE -ne 0 -or $persisted -ne '1|Joao') { throw 'Persistencia falhou.' }
    Write-Host "Consulta apos recriacao: $persisted"
    Run-Podman stop segdevops-db-persistente
    Run-Podman rm segdevops-db-persistente

    }
    if ($StartExercise -le 5) {
    Write-Host 'EXERCICIO 5'
    Run-Podman pull docker.io/library/ubuntu:latest
    Run-Podman run -dit --name segdevops-imagens docker.io/library/ubuntu:latest bash
    podman image rm docker.io/library/ubuntu:latest
    if ($LASTEXITCODE -eq 0) { throw 'A remocao deveria falhar com container dependente.' }
    Write-Host 'Remocao bloqueada como esperado.'
    Run-Podman stop segdevops-imagens
    Run-Podman rm segdevops-imagens
    Run-Podman image rm docker.io/library/ubuntu:latest

    }
    if ($StartExercise -le 6) {
    Write-Host 'EXERCICIO 6'
    Run-Podman pull docker.io/library/nginx:alpine
    Run-Podman save --format docker-archive -o artifacts/nginx-alpine.tar docker.io/library/nginx:alpine
    $tarBytes = (Get-Item artifacts/nginx-alpine.tar).Length
    $imageBytes = [long](podman image inspect docker.io/library/nginx:alpine --format '{{.Size}}')
    if ($LASTEXITCODE -ne 0) { throw 'Falha ao obter tamanho da imagem.' }
    $hash = (Get-FileHash artifacts/nginx-alpine.tar -Algorithm SHA256).Hash.ToLowerInvariant()
    Write-Host "TAR: $tarBytes bytes; imagem: $imageBytes bytes; diferenca: $($tarBytes - $imageBytes) bytes"
    Write-Host "SHA256 local: $hash"
    Run-Podman machine cp artifacts/nginx-alpine.tar podman-machine-default:/tmp/segdevops-nginx-alpine.tar
    $remoteHashLine = podman machine ssh 'sha256sum /tmp/segdevops-nginx-alpine.tar'
    if ($LASTEXITCODE -ne 0 -or ($remoteHashLine -join '') -notmatch $hash) { throw 'Hash remoto diferente.' }
    Write-Host "SHA256 VM: $remoteHashLine"
    Run-Podman machine ssh 'sudo -iu user podman load -i /tmp/segdevops-nginx-alpine.tar'
    Run-Podman machine ssh 'sudo -iu user podman image ls docker.io/library/nginx'

    }
    if ($StartExercise -le 7) {
    Write-Host 'EXERCICIO 7'
    Run-Podman run -d --name nginx_container -p 127.0.0.1:80:80 docker.io/library/nginx:alpine
    Run-Podman cp app/mario.html nginx_container:/usr/share/nginx/html/index.html
    Run-Podman diff nginx_container
    Run-Podman commit nginx_container localhost/nginx_mario:latest
    Run-Podman tag localhost/nginx_mario:latest localhost/nginx_mario:mario
    Run-Podman stop nginx_container
    Run-Podman rm nginx_container
    Run-Podman run -d --name nginx_mario --label personagem=mario -p 127.0.0.1:80:80 localhost/nginx_mario:mario
    $mario = curl.exe --retry 10 --retry-connrefused --retry-delay 1 -fsS http://127.0.0.1:80/
    if ($LASTEXITCODE -ne 0 -or ($mario -join '') -notmatch '<h1>Mario</h1>') { throw 'Pagina Mario ausente.' }
    Write-Host ($mario -join "`n")
    Run-Podman diff nginx_mario
    Run-Podman diff nginx_mario localhost/nginx_mario:mario
    Run-Podman diff localhost/nginx_mario:mario
    Run-Podman stop nginx_mario
    Run-Podman rm nginx_mario
    }
    Write-Host "PASS: exercicios $StartExercise a 7 (transferencia para a VM local, armazenamento rootless separado)."
} finally {
    Stop-Transcript
}

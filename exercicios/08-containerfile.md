# 8. Containerfile: Apache e HAProxy com HTTPS

O [Containerfile](../Containerfile) usa Ubuntu 24.04, instala Apache e HAProxy e copia uma página HTML. O Apache atende apenas no loopback interno, porta 8082. O HAProxy publica HTTP 8080 e HTTPS 8443, termina TLS e encaminha para o Apache.

```text
Host :8081 -> HAProxy :8080 -> redirecionamento para HTTPS :8443
Host :8443 -> HAProxy :8443 -> Apache 127.0.0.1:8082 -> index.html
```

```powershell
podman build --format docker -t localhost/seguranca-devops:1.0 -f Containerfile .
podman run -d --name segdevops-https -p 127.0.0.1:8081:8080 -p 127.0.0.1:8443:8443 localhost/seguranca-devops:1.0
podman ps --filter name=segdevops-https
curl.exe -I http://127.0.0.1:8081
curl.exe -k -i https://127.0.0.1:8443
podman logs segdevops-https
podman stop segdevops-https
podman rm segdevops-https
```

Esperado: HTTP 301 com destino HTTPS na porta 8443; HTTPS 200 e página contendo `HAProxy`. O parâmetro `-k` serve apenas à inspeção manual do certificado autoassinado.

## Teste automatizado no Windows

Depois do build, execute:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/test.ps1
```

O teste cria um contêiner temporário com portas livres, aguarda HTTPS, verifica HTTP 301, copia apenas o certificado público e valida a conexão HTTPS com `--cacert`, conteúdo, configurações e UID não root. A porta 8443 no redirecionamento é fixa para o laboratório; no teste com portas aleatórias, HTTP e HTTPS são verificados separadamente. O teste remove apenas seus próprios recursos.

O workflow `.github/workflows/ci.yml` repete build e verificações no Linux com Docker. A execução local não implica que o workflow remoto passou; consulte a aba Actions após o push.

Os resultados reais estão em [RESULTADOS.md](../docs/RESULTADOS.md). A imagem **não está pronta para produção**: veja a [análise de segurança](../docs/SEGURANCA.md).

# Resultados de execução

Validação local em **30/11/2026**, fuso America/Sao_Paulo, no Windows com Podman Machine (WSL). Cliente Podman 5.8.1 e servidor 5.8.10.

## Resultados observados

| Exercício | Verificação executada | Resultado |
| --- | --- | --- |
| 1 | Nginx latest e Ubuntu latest ativos; execução de `cat /etc/os-release` no Ubuntu; parada e remoção dos dois | Dois contêineres da atividade em execução. Ubuntu informou 26.04.1 LTS. O acesso automatizado usou `exec`, sem sessão interativa manual. |
| 2 | Nginx escutando em 8080, publicado primeiro em 8081 e depois em 8080 | HTTP 200 nos dois endereços; `podman port` confirmou ambos os vínculos. |
| 3 | Criação da tabela, inserção e consulta com SQLite dentro do contêiner | `1|Joao|Seguranca em Infraestrutura e Desenvolvimento Agil`. |
| 4 | Bind mount em `/var/tmp/segdevops-alunos`; remoção e recriação do contêiner | Consulta após recriação retornou `1|Joao`: persistência confirmada. |
| 5 | Remoção da imagem Ubuntu com contêiner dependente e nova tentativa após removê-lo | Primeira tentativa bloqueada por imagem em uso; segunda removeu a imagem. |
| 6 | `save`, tamanho, SHA-256, cópia Windows → VM e `load` no armazenamento rootless | Hash idêntico nos dois ambientes; imagem importada e listada com ID `ad0c3809e9f9`. |
| 7 | Cópia do HTML, `commit`, tag mario, remoção do original e novo contêiner | HTTP retornou `<title>It's a me</title>` e `<h1>Mario</h1>`. |
| 8 | Build Ubuntu/Apache/HAProxy; teste HTTP, HTTPS, TLS, configurações, UID e healthcheck | Todos passaram; HTTP 301, HTTPS 200, certificado validado com `--cacert`, UID 10001, Apache `Syntax OK` e HAProxy `Configuration file is valid`. |

## Compartilhamento: medidas reais

A imagem `docker.io/library/nginx:alpine` foi atualizada antes da execução final:

- Arquivo docker-archive: **70.483.456 bytes**.
- Tamanho informado pela imagem: **70.469.140 bytes**.
- Diferença: **14.316 bytes** (arquivo maior).
- SHA-256 local e na VM: `48c766cf29d8ae0429cc770ce89ef5706b42d4f06c5a54936babc8b65ee459d2`.
- Armazenamento de origem: `/var/lib/containers/storage` (rootful).
- Armazenamento de destino: `/home/user/.local/share/containers/storage` (rootless), usando `sudo -iu user podman load`.

O destino foi a **VM Linux local**, com armazenamento separado. Nenhum servidor externo independente foi fornecido ou utilizado. O roteiro inclui comandos SCP/SSH para esse cenário.

## Diff da imagem Mario

Antes do commit, a saída incluiu `C /usr/share/nginx/html/index.html`, alterações de configuração e adições em `/var/cache/nginx`. Depois, o diff padrão do novo contêiner também listou arquivos incorporados pelo commit. A comparação explícita do novo contêiner contra `localhost/nginx_mario:mario` retornou **sem diferenças**. O diff da imagem mostrou o HTML modificado em relação à camada pai.

## Reprodução e evidências

```powershell
podman build --format docker -t localhost/seguranca-devops:1.0 -f Containerfile .
powershell -ExecutionPolicy Bypass -File scripts/validate-labs.ps1
powershell -ExecutionPolicy Bypass -File scripts/test.ps1
```

O script das atividades grava a transcrição em `artifacts/validacao-local.txt`, ignorada pelo Git juntamente com o tar exportado. O script recusa nomes de contêiner já ocupados; se houver falha, inspecione os recursos desta atividade antes de retomar com `-StartExercise N`. As atividades 3 e 4 usam a imagem produzida no build.

No primeiro build, o formato OCI padrão do Podman ignorou `HEALTHCHECK`. Os comandos foram corrigidos para `--format docker`; a imagem foi reconstruída e o healthcheck foi executado com sucesso. O argumento de bind mount do script PowerShell também foi corrigido e a persistência foi revalidada.

Todos os contêineres temporários das verificações foram parados e removidos. O banco persistente, as imagens produzidas e o arquivo de transferência foram mantidos para inspeção. Os contêineres anteriores do usuário foram preservados.

O workflow do GitHub Actions foi preparado, mas seu resultado remoto deve ser consultado na aba Actions; estes resultados descrevem a execução local.

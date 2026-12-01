# 6. Compartilhando imagens

`save` preserva camadas e metadados da imagem; `export` exporta apenas o sistema de arquivos de um contêiner e não é equivalente.

```powershell
podman pull docker.io/library/nginx:alpine
New-Item -ItemType Directory -Force artifacts
podman save --format docker-archive -o artifacts/nginx-alpine.tar docker.io/library/nginx:alpine
(Get-Item artifacts/nginx-alpine.tar).Length
podman image inspect docker.io/library/nginx:alpine --format '{{.Size}}'
Get-FileHash artifacts/nginx-alpine.tar -Algorithm SHA256
```

Compare os dois números em bytes e calcule `tamanho_do_arquivo - tamanho_da_imagem`. O arquivo tar inclui metadados e cabeçalhos; o tamanho informado para a imagem representa suas camadas. Compressão, formato e compartilhamento de camadas tornam as métricas diferentes. Não há um valor fixo para a diferença.

## Transferência para outro host Linux com SSH

Substitua o destino de exemplo por uma máquina autorizada que possua Podman:

```powershell
scp artifacts/nginx-alpine.tar usuario@host:/tmp/segdevops-nginx-alpine.tar
ssh usuario@host 'sha256sum /tmp/segdevops-nginx-alpine.tar; podman load -i /tmp/segdevops-nginx-alpine.tar; podman image ls docker.io/library/nginx'
```

Confirme que o SHA-256 remoto coincide com o local. A presença do arquivo e a listagem após `load` verificam transferência e importação.

## Alternativa local: máquina Linux do Podman

Sem servidor SSH externo, usamos a VM Linux já disponível no Podman:

```powershell
podman machine cp artifacts/nginx-alpine.tar podman-machine-default:/tmp/segdevops-nginx-alpine.tar
podman machine ssh 'sha256sum /tmp/segdevops-nginx-alpine.tar'
podman machine ssh 'sudo -iu user podman load -i /tmp/segdevops-nginx-alpine.tar'
podman machine ssh 'sudo -iu user podman image ls docker.io/library/nginx'
```

Compare o SHA-256 da VM com `Get-FileHash` no Windows. Na execução registrada, o cliente Windows usou a conexão rootful e o comando `sudo -iu user podman load` executou a importação como usuário comum, importando no armazenamento rootless separado. Isso valida transporte e importação entre dois armazenamentos, mas a VM continua pertencendo ao mesmo computador físico. A distribuição para um servidor externo independente exige um destino SSH fornecido pelo responsável.

O comando "sudo -iu user" é específico desta Podman Machine. "podman machine ssh id -u" retornou 0 com a conexão padrão rootful; por isso a troca explícita de usuário é necessária para usar o armazenamento separado.

# Segurança em Infraestrutura e Desenvolvimento Ágil

Resolução do Exercício 1: oito atividades práticas com Podman, banco de dados, imagens e HTTPS. Os comandos foram escritos para PowerShell no Windows com Podman Machine; os comandos Podman também podem ser adaptados para Linux.

## Pré-requisitos

- Podman instalado e `podman info` funcionando (`podman machine start` no Windows, se necessário).
- Portas locais 80, 8080, 8081 e 8443 disponíveis quando usadas.
- Internet para baixar imagens e instalar os pacotes da imagem Ubuntu.
- Executar os comandos na raiz deste repositório. Execute cada atividade separadamente para evitar conflitos de portas.

## Atividades

| Exercício | Entrega |
| --- | --- |
| 1 | [Executar, listar, parar e remover contêineres](exercicios/01-containers.md) |
| 2 | [Servidor web e publicação de portas](exercicios/02-servidor-web.md) |
| 3 | [Banco de dados e cadastro de aluno](exercicios/03-banco-dados.md) |
| 4 | [Persistência com bind mount](exercicios/04-persistencia.md) |
| 5 | [Ciclo de vida das imagens](exercicios/05-imagens.md) |
| 6 | [Exportar, transferir e carregar imagens](exercicios/06-compartilhamento.md) |
| 7 | [Criar a imagem nginx_mario com commit](exercicios/07-imagem-mario.md) |
| 8 | [Ubuntu, Apache e HAProxy com HTTPS](exercicios/08-containerfile.md) |

## Executar a aplicação HTTPS

```powershell
podman build --format docker -t localhost/seguranca-devops:1.0 -f Containerfile .
podman run -d --name segdevops-https -p 127.0.0.1:8081:8080 -p 127.0.0.1:8443:8443 localhost/seguranca-devops:1.0
curl.exe -I http://127.0.0.1:8081
curl.exe -k https://127.0.0.1:8443
podman stop segdevops-https
podman rm segdevops-https
```

O HTTP redireciona para `https://127.0.0.1:8443`. O certificado autoassinado é gerado na inicialização e serve apenas para o laboratório. `-k` ignora a validação do certificado somente nesse teste.

[Resultados executados](docs/RESULTADOS.md) distinguem testes realizados de procedimentos que ainda dependem de execução. [Análise de segurança](docs/SEGURANCA.md) descreve as limitações e melhorias para produção.

## Estrutura

```text
Containerfile             Ubuntu + Apache + HAProxy
app/index.html            aplicação web
config/                   configurações Apache e HAProxy
scripts/start.sh          inicialização e encerramento dos serviços
scripts/test.ps1          teste HTTP, HTTPS e configurações
scripts/validate-labs.ps1 validação prática das atividades 1 a 7
sql/alunos.sql            tabela, inserção e consulta
exercicios/               resolução das oito atividades
.github/workflows/        build e teste automatizado
```

Referências: [Podman run](https://docs.podman.io/en/stable/markdown/podman-run.1.html), [save](https://docs.podman.io/en/stable/markdown/podman-save.1.html), [diff](https://docs.podman.io/en/latest/markdown/podman-diff.1.html) e [TLS no HAProxy](https://www.haproxy.com/documentation/haproxy-configuration-tutorials/security/ssl-tls/basics-enable-tls/).

Para executar as verificações após o build, consulte os comandos em [Resultados](docs/RESULTADOS.md). Use "--format docker" no Podman para preservar a instrução HEALTHCHECK.

# Análise de segurança e limitações

A imagem é adequada para o laboratório e não está pronta para produção.

| Aspecto | Situação e melhoria necessária |
| --- | --- |
| TLS | Certificado autoassinado de sete dias, criado no início. Em produção, usar certificado de uma CA confiável, renovação automatizada e segredo montado externamente. |
| Reprodutibilidade | Ubuntu tem tag de versão, mas o digest e as versões dos pacotes não estão fixados. Fixar digests, registrar dependências e atualizar de forma controlada. |
| Superfície de ataque | Apache, HAProxy, curl, OpenSSL e SQLite estão na mesma imagem por conveniência didática. Separar serviços e remover ferramentas desnecessárias da imagem final. |
| Processos | Script monitora dois serviços e trata TERM/INT. Um serviço por contêiner, init e orquestração simplificam supervisão e coleta de processos em produção. |
| Privilégios | UID/GID 10001 e portas não privilegiadas; backend Apache no loopback. Avaliar também `--cap-drop=ALL`, `--security-opt=no-new-privileges`, sistema de arquivos somente leitura e tmpfs gravável dedicado. |
| Rede | Exemplos publicam apenas em 127.0.0.1. Em produção, definir firewall, autenticação quando necessária e política de ingresso. |
| Redirecionamento | O laboratório fixa HTTPS em 8443 e usa o Host recebido. Em produção, validar o domínio permitido e parametrizar a URL pública, inclusive IPv6 e proxies intermediários. |
| Dados | SQLite demonstra SQL e bind mount. Implementar backup consistente, restauração testada, permissões e estratégia de concorrência antes de uso real. |
| Supply chain | CI executa build e smoke test, sem auditoria de vulnerabilidades/SBOM. Adicionar análise, assinatura de imagens e política de atualização. |

Chaves privadas, bancos e arquivos tar estão ignorados pelo Git. Nenhum segredo é embutido no Containerfile. O healthcheck usa TLS sem validar a CA autoassinada apenas para verificar disponibilidade; o teste de integração valida o certificado explicitamente com `--cacert`.

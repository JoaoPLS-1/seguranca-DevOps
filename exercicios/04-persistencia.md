# 4. Banco de dados com armazenamento persistente

Para Podman remoto no Windows, o bind mount deve apontar para um caminho visível **na máquina Linux do Podman**. Criamos uma pasta dedicada nessa máquina, sem depender do compartilhamento de unidades do Windows.

```powershell
podman machine ssh 'sudo install -d -o 10001 -g 10001 -m 0700 /var/tmp/segdevops-alunos'
podman run -d --name segdevops-db-persistente --mount 'type=bind,src=/var/tmp/segdevops-alunos,dst=/dados' --entrypoint sleep localhost/seguranca-devops:1.0 infinity
podman ps --filter name=segdevops-db-persistente
podman inspect segdevops-db-persistente --format '{{json .Mounts}}'
podman cp sql/alunos.sql segdevops-db-persistente:/tmp/alunos.sql
podman exec segdevops-db-persistente sh -c 'sqlite3 /dados/alunos.db < /tmp/alunos.sql'
podman stop segdevops-db-persistente
podman rm segdevops-db-persistente
podman run -d --name segdevops-db-persistente --mount 'type=bind,src=/var/tmp/segdevops-alunos,dst=/dados' --entrypoint sleep localhost/seguranca-devops:1.0 infinity
podman exec segdevops-db-persistente sqlite3 -header -column /dados/alunos.db 'SELECT * FROM alunos;'
podman stop segdevops-db-persistente
podman rm segdevops-db-persistente
```

A linha deve continuar presente após a remoção e recriação. Em Linux sem Podman Machine, crie a pasta no próprio host e use seu caminho absoluto; hosts com SELinux podem exigir relabeling `:Z` com a sintaxe `-v`.

O bind mount mantém os dados fora do ciclo de vida do contêiner, facilita backup e permite reutilizá-los em novas instâncias. Não substitui backup: excluir a pasta do host ainda apaga os dados. No Windows, a pasta acima fica no disco da VM; remover a Podman Machine também a elimina. O banco não publica portas de rede.

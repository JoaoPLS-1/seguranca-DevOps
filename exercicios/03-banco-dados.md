# 3. Banco de dados conteinerizado

Usamos SQLite: um banco relacional que dispensa serviço de rede e credenciais neste laboratório. A imagem do exercício 8 já instala o cliente SQLite.

```powershell
podman build --format docker -t localhost/seguranca-devops:1.0 -f Containerfile .
podman run -d --name segdevops-db --entrypoint sleep localhost/seguranca-devops:1.0 infinity
podman ps --filter name=segdevops-db
podman cp sql/alunos.sql segdevops-db:/tmp/alunos.sql
podman exec segdevops-db sh -c 'sqlite3 /tmp/alunos.db < /tmp/alunos.sql'
podman exec segdevops-db sqlite3 -header -column /tmp/alunos.db 'SELECT * FROM alunos;'
```

A consulta deve mostrar o aluno de ID 1, nome Joao e seu curso. Para acessar um terminal no contêiner, use `podman exec -it segdevops-db bash`; o comando `sqlite3 /tmp/alunos.db` abre a interface interativa do banco (`.quit` para sair).

```powershell
podman stop segdevops-db
podman rm segdevops-db
```

Sem bind mount, o arquivo `/tmp/alunos.db` pertence à camada gravável do contêiner e é perdido quando ele é removido.

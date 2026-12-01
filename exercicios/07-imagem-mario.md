# 7. Criando imagens a partir de um contêiner

```powershell
podman run -d --name nginx_container -p 127.0.0.1:80:80 docker.io/library/nginx:alpine
curl.exe -I http://127.0.0.1:80
podman cp app/mario.html nginx_container:/usr/share/nginx/html/index.html
podman diff nginx_container
podman commit nginx_container localhost/nginx_mario:latest
podman tag localhost/nginx_mario:latest localhost/nginx_mario:mario
podman stop nginx_container
podman rm nginx_container
podman ps -a --filter name=nginx_container
podman run -d --name nginx_mario --label personagem=mario -p 127.0.0.1:80:80 localhost/nginx_mario:mario
curl.exe http://127.0.0.1:80
podman diff nginx_mario
podman diff nginx_mario localhost/nginx_mario:mario
podman diff localhost/nginx_mario:mario
podman stop nginx_mario
podman rm nginx_mario
```

O conteúdo inclui o título `It's a me` e o cabeçalho `Mario`, conforme solicitado. O enunciado alterna `nginx_container` e `container_nginx`; aqui usamos consistentemente `nginx_container`. A etiqueta `mario` foi aplicada como tag da imagem; o novo contêiner também recebe o label `personagem=mario`.

`podman diff` aceita contêiner ou imagem e compara com a camada pai ou com um segundo argumento explícito. `A` indica adição, `C` alteração e `D` remoção. Antes do commit, o HTML aparece alterado. Na imagem `nginx_mario:mario`, o diff mostra o HTML e os arquivos que entraram no commit.

Na versão testada, `podman diff nginx_mario` também listou o HTML incorporado à imagem. Já a comparação explícita `podman diff nginx_mario localhost/nginx_mario:mario` retornou vazia: não havia diferenças em relação à imagem criada. Assim, não se deve interpretar toda saída do diff padrão como uma alteração feita depois da criação do novo contêiner. O relatório registra a saída observada.

`commit` é útil para a atividade, mas o exercício 8 usa um Containerfile para tornar a construção auditável e repetível. Referência: [Podman diff](https://docs.podman.io/en/latest/markdown/podman-diff.1.html).

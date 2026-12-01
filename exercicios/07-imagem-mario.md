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
podman diff localhost/nginx_mario:mario
podman stop nginx_mario
podman rm nginx_mario
```

O conteúdo inclui o título `It's a me` e o cabeçalho `Mario`, conforme solicitado. O enunciado alterna `nginx_container` e `container_nginx`; aqui usamos consistentemente `nginx_container`. A etiqueta `mario` foi aplicada como tag da imagem; o novo contêiner também recebe o label `personagem=mario`.

`podman diff` aceita contêiner ou imagem. `A` indica adição, `C` alteração e `D` remoção. Antes do commit, a troca do HTML deve aparecer como mudança. No novo contêiner, essa troca já pertence à imagem, portanto não é mudança da camada gravável: o diff pode mostrar apenas arquivos alterados na inicialização pelo Nginx. Na imagem, o diff mostra diferenças em relação à camada pai, incluindo o HTML incorporado pelo commit. Os caminhos exatos dependem da versão da imagem.

`commit` é útil para a atividade, mas o exercício 8 usa um Containerfile para tornar a construção auditável e repetível.

# 2. Servidor web em contêineres

A imagem padrão do Nginx escuta na porta **80**. Para atender literalmente ao enunciado, que solicita a porta interna **8080**, copiamos uma configuração específica.

```powershell
podman create --name segdevops-web -p 127.0.0.1:8081:8080 docker.io/library/nginx:latest
podman cp config/nginx-8080.conf segdevops-web:/etc/nginx/conf.d/default.conf
podman start segdevops-web
podman port segdevops-web
curl.exe -I http://127.0.0.1:8081
```

O vínculo esperado é `8080/tcp -> 127.0.0.1:8081`, com resposta HTTP 200. Para mudar a porta do host para 8080, recrie o contêiner:

```powershell
podman stop segdevops-web
podman rm segdevops-web
podman create --name segdevops-web -p 127.0.0.1:8080:8080 docker.io/library/nginx:latest
podman cp config/nginx-8080.conf segdevops-web:/etc/nginx/conf.d/default.conf
podman start segdevops-web
podman port segdevops-web
curl.exe -I http://127.0.0.1:8080
podman stop segdevops-web
podman rm segdevops-web
```

No navegador, os endereços correspondentes são `http://localhost:8081` e `http://localhost:8080`. O uso de 127.0.0.1 limita o acesso à máquina local.

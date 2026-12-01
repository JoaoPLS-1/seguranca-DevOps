# 1. Contêineres em execução

```powershell
podman run -d --name segdevops-nginx docker.io/library/nginx:latest
podman ps
podman run -dit --name segdevops-ubuntu docker.io/library/ubuntu:latest bash
podman exec -it segdevops-ubuntu bash
```

Dentro do Ubuntu, execute `cat /etc/os-release` e `exit`. O shell principal permanece ativo porque foi iniciado com `-dit`; sair do shell aberto com `exec` não encerra o contêiner.

```powershell
podman ps --filter name=segdevops-
podman stop segdevops-nginx segdevops-ubuntu
podman rm segdevops-nginx segdevops-ubuntu
podman ps -a --filter name=segdevops-
```

Antes da parada são **dois contêineres deste exercício** em execução. Outros contêineres já existentes no computador não entram nessa contagem. Depois da remoção, os dois nomes deixam de aparecer. Nenhuma limpeza global é necessária.

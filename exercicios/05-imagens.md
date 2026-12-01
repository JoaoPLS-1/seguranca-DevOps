# 5. Trabalhando com imagens

```powershell
podman image ls
podman pull docker.io/library/ubuntu:latest
podman run -dit --name segdevops-imagens docker.io/library/ubuntu:latest bash
podman image rm docker.io/library/ubuntu:latest
```

A tentativa de remoção deve falhar porque um contêiner usa a imagem. A mensagem e o comportamento de remoção de tags podem variar se houver outras tags apontando para o mesmo ID.

```powershell
podman stop segdevops-imagens
podman rm segdevops-imagens
podman image rm docker.io/library/ubuntu:latest
podman image ls
```

Execute depois do exercício 1, removendo seus contêineres Ubuntu primeiro. Se outros contêineres do usuário ainda usam essa imagem, mantenha-os e registre a dependência com `podman ps -a --filter ancestor=docker.io/library/ubuntu:latest`. Não use `--force` para remover recursos de outras atividades.

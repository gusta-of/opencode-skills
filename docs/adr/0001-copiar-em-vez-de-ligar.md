# 0001: instalar por cópia

## Contexto

As máquinas podem ter OpenCode 1.x ou 2.x, com formatos de permissões diferentes nos agentes.

## Decisão

`instalar.sh` copia skills e agentes para `~/.config/opencode/` e regista o que instalou num manifesto. As skills externas são copiadas para o repositório, com origem e commit registados.

## Consequências

- Depois de `git pull` é preciso voltar a correr o instalador.
- Todas as máquinas recebem a mesma versão, já revista, das skills externas.

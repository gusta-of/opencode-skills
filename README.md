# opencode-skills

Skills e subagentes partilhados pelas nossas máquinas com OpenCode. Funcionam em qualquer linguagem (a skill `db` é específica de Oracle Database).

## Instalar numa máquina

Requisitos: `git`, `bash` e OpenCode 1.x ou 2.x.

```bash
git clone git@github.com:SEU_UTILIZADOR/opencode-skills.git ~/src/opencode-skills
cd ~/src/opencode-skills
bash instalar.sh
```

O instalador deteta a versão do OpenCode (ou aceita `bash instalar.sh v1` / `v2`) e copia:

| Origem | Destino |
|---|---|
| `skills/` e `externas/skills/` | `~/.config/opencode/skills/` |
| `agents/v1/` ou `agents/v2/` | `~/.config/opencode/agents/` |

O OpenCode lê estas pastas automaticamente, sem alterar o `opencode.json`. Reinicie-o depois de instalar.

Se já existir uma skill ou agente com o mesmo nome, vai para `~/.config/opencode/backup-opencode-skills/`. O que o instalador não gere fica como está. Não edite as cópias instaladas: a próxima instalação substitui-as.

## Atualizar uma máquina

```bash
cd ~/src/opencode-skills
git pull
bash instalar.sh
```

## Verificar

```bash
ls ~/.config/opencode/skills ~/.config/opencode/agents
```

No OpenCode, pergunte: "Que skills tens disponíveis?"

## Usar

```
Usa a skill entrega-verificada para implementar <tarefa>.
```

A skill define o contrato, escreve testes, implementa e lança cinco revisores (`refutador-correcao`, `-testes`, `-escala`, `-seguranca`, `-limpeza`). Os revisores não podem usar a ferramenta de edição e pedem autorização para cada comando. Um comando de shell ainda pode alterar ficheiros, por isso leia antes de aprovar.

## Gatilhos

As skills e os refutadores só devem ser usados quando o pedido contém um gatilho. Exemplos:

| Pedido contém | Ativa |
|---|---|
| "garantir testes" | `refutador-testes` |
| "garantir segurança" | `refutador-seguranca` e `security-and-hardening` |
| "garantir escalabilidade" | `refutador-escala` |
| "entrega completa" | `entrega-verificada` com os cinco refutadores |

A lista completa está em `gatilhos.txt`. O instalador escreve os gatilhos nas descrições instaladas e acrescenta `regras.md` ao `~/.config/opencode/AGENTS.md`. Quem decide é o modelo, por isso a ativação não é garantida.

## Alternativa só para OpenCode 2.x

Este método não aplica os gatilhos.

Em vez de copiar as skills, pode apontar para o repositório no `~/.config/opencode/opencode.json`:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "skills": [
    "~/src/opencode-skills/skills",
    "~/src/opencode-skills/externas/skills"
  ]
}
```

Os agentes continuam a ter de ser copiados de `agents/v2/`. Não combine este método com o instalador, para não ter skills em duplicado.

## Scanners de segurança (opcional, recomendado)

O `refutador-seguranca` usa `gitleaks`, `semgrep` e `trivy` quando existem.

```bash
sudo apt install gitleaks pipx
pipx install semgrep
pipx ensurepath
```

Para o Trivy, siga o repositório oficial: https://trivy.dev/docs/latest/getting-started/installation/

Dentro de cada projeto:

```bash
gitleaks detect --redact
semgrep scan --config auto
trivy fs .
```

Em versões recentes do gitleaks também existe `gitleaks git --redact`.

## Manter o repositório

- **Skill nova:** crie `skills/<nome>/SKILL.md` com `name` (igual ao nome da pasta) e `description`.
- **Skill externa:** acrescente `<url> <pasta>` a `externas.txt` e corra `bash atualizar-externas.sh`.
- **Atualizar externas:** corra o mesmo script e reveja o `git diff` antes do commit. São instruções que o agente vai seguir.
- **Agentes:** altere sempre `agents/v1/` e `agents/v2/` em conjunto.
- Registe cada alteração no `CHANGELOG.md`.

`externas/` é gerada pelo script, não a edite à mão. A origem e o commit de cada skill ficam em `externas/ORIGEM.txt` e as licenças em `externas/licencas/`.

Nunca guarde tokens, palavras-passe ou dados de clientes neste repositório.

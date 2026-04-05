---
name: skill-template
version: "0.1.0"
description: Template base para criar novas skills
author: OpenClaw
repository: https://git.example.com/skills/template.git
tags: [template, base, example]
requires:
  - command: bash
    description: Bash shell
platform: linux
---

# Skill Template

Template base para criação de novas skills para o sistema de gerenciamento via git.

## Estrutura de uma Skill

```
minha-skill/
├── SKILL.md              # Obrigatório - Metadata e instruções
├── README.md             # Documentação adicional
├── scripts/
│   ├── install.sh        # Script de instalação (opcional)
│   ├── uninstall.sh      # Script de desinstalação (opcional)
│   └── helpers/          # Scripts auxiliares
├── references/
│   ├── templates/        # Templates de uso
│   └── docs/             # Documentação extra
└── .skill-meta           # Metadata (gerado automaticamente)
```

## Campos do SKILL.md (Frontmatter)

| Campo | Obrigatório | Descrição |
|-------|-------------|-----------|
| name | ✅ | Nome único da skill |
| version | ✅ | Versão semântica (x.y.z) |
| description | ✅ | Descrição curta (1-2 linhas) |
| author | ❌ | Autor da skill |
| repository | ❌ | URL do repositório git |
| tags | ❌ | Tags para busca |
| requires | ❌ | Dependências (skills ou comandos) |
| platform | ❌ | Plataforma (linux, macos, windows) |

## Exemplo de SKILL.md

```markdown
---
name: minha-skill
version: "1.0.0"
description: Uma skill que faz coisas úteis
author: Meu Nome
repository: https://git.example.com/skills/minha-skill.git
tags: [automation, useful, example]
requires:
  - skill: gog
    version: ">=1.0.0"
  - command: jq
    description: JSON processor
platform: linux
---

# Minha Skill

## Descrição
Esta skill faz coisas úteis para automatizar tarefas.

## Pré-requisitos
- `gog` instalado (para integração com Gmail)
- `jq` instalado (para processamento de JSON)

## Uso

### Comando Principal
\`\`\`bash
/minha-skill action1 --param valor
\`\`\`

### Parâmetros
| Parâmetro | Tipo | Descrição |
|-----------|------|-----------|
| --param | string | Descrição do parâmetro |

## Exemplos

### Exemplo 1: Ação básica
\`\`\`bash
/minha-skill action1 --param valor
\`\`\`

### Exemplo 2: Múltiplas ações
\`\`\`bash
/minha-skill action2 --verbose
\`\`\`

## Configuração

Crie `config/minha-skill.yaml`:

```yaml
minha_skill:
  api_key: "sua-chave-aqui"
  endpoint: "https://api.exemplo.com"
```

## Fluxo de Execução

1. Validação de parâmetros
2. Verificação de dependências
3. Execução da ação principal
4. Tratamento de erros
5. Output formatado

## Troubleshooting

**Problema:** Erro de autenticação
**Solução:** Verifique se as credenciais estão corretas em config/minha-skill.yaml

**Problema:** Comando não encontrado
**Solução:** Execute `apt install jq` ou equivalente

## Changelog

### 1.0.0 (2026-04-05)
- Versão inicial

### 0.1.0 (2026-03-01)
- Draft inicial
```

## Script de Instalação (install.sh)

```bash
#!/bin/bash
# install.sh - Script de instalação da skill
# Executado automaticamente após copiar arquivos

set -e

echo "Instalando minha-skill..."

# Verificar dependências
if ! command -v jq &>/dev/null; then
    echo "Instalando jq..."
    apt-get update -qq
    apt-get install -y jq
fi

# Criar diretório de config
mkdir -p ~/.config/minha-skill

# Criar config padrão
cat > ~/.config/minha-skill/config.yaml << 'EOF'
minha_skill:
  api_key: ""
  endpoint: "https://api.example.com"
EOF

echo "Skill instalada com sucesso!"
```

## Script de Desinstalação (uninstall.sh)

```bash
#!/bin/bash
# uninstall.sh - Script de desinstalação
# Executado antes de remover os arquivos

set -e

echo "Desinstalando minha-skill..."

# Remover config (opcional - perguntar)
if [ -f ~/.config/minha-skill/config.yaml ]; then
    echo "Remover configurações? (s/N): "
    read -n 1 -r
    echo
    if [[ $REPLY =~ ^[Ss]$ ]]; then
        rm -rf ~/.config/minha-skill
        echo "Configurações removidas"
    fi
fi

echo "Skill desinstalada!"
```

## Boas Práticas

1. **Versionamento semântico** - Use MAJOR.MINOR.PATCH
2. **Dependências explícitas** - Sempre declare requirements
3. **Documentação clara** - Explique o que faz e como usar
4. **Tratamento de erros** - Always handle errors gracefully
5. **Scripts idempotentes** - install.sh pode ser executado múltiplas vezes sem efeitos colaterais
6. **Config separável** - Mantenha configuração em arquivo separado

## Versionamento

Este template segue [Versionamento Semântico](https://semver.org/):
- MAJOR: Mudanças incompatíveis na API
- MINOR: Novas funcionalidades compatíveis
- PATCH: Correções de bugs

## Licença

[Escolha a licença appropriate]

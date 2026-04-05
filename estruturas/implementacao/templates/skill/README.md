# Template de Repositório de Skills

Este é um template para repositórios de skills do sistema OpenClaw.

## Estrutura do Repositório

```
skills-minha-org/
├── README.md
├── gog/
│   ├── SKILL.md
│   ├── scripts/
│   │   ├── install.sh
│   │   └── uninstall.sh
│   └── references/
│       └── templates/
├── weather/
│   └── SKILL.md
├── github/
│   └── SKILL.md
└── minha-skill-custom/
    ├── SKILL.md
    ├── scripts/
    └── references/
```

## Como Usar Este Template

### 1. Clone e Customize

```bash
# Clone o template
git clone https://git.example.com/skills/template.git minha-skills
cd minha-skills

# Edite o README
# Remova a pasta template se não precisar
rm -rf template/
```

### 2. Adicione Suas Skills

```bash
# Crie uma nova skill
mkdir minha-nova-skill
cd minha-nova-skill

# Crie o SKILL.md (obrigatório)
cat > SKILL.md << 'EOF'
---
name: minha-nova-skill
version: "0.1.0"
description: Descrição da skill
author: Seu Nome
tags: [custom, automation]
platform: linux
---

# Minha Nova Skill

## Descrição
[Descreva o que a skill faz]

## Uso
[Como usar]
EOF

# Adicione scripts se necessário
mkdir -p scripts
cat > scripts/install.sh << 'EOF'
#!/bin/bash
echo "Instalando..."
EOF
```

### 3. Commit e Push

```bash
git add .
git commit -m "feat: adicionar skill minha-nova-skill"
git push origin main
```

### 4. Configure no Workspace

```bash
# No workspace OpenClaw
./scripts/skillmgr.sh repo add minha-org https://git.example.com/skills/minha-org.git
./scripts/skillmgr.sh sync
./scripts/skillmgr.sh list
./scripts/skillmgr.sh install minha-nova-skill
```

## Convenções de Nomenclatura

### Nome da Skill
- Apenas letras minúsculas, números e hifens
- Começar com letra
- Exemplos: `gog`, `github-api`, `minha-skill`

### Versão
- Formato: `MAJOR.MINOR.PATCH`
- Exemplos: `1.0.0`, `0.1.0`, `2.1.3`

### Tags (SKILL.md)
- Arrays de strings
- Exemplos: `automation`, `email`, `api`, `custom`

## Pastas Obrigatórias

| Pasta/Arquivo | Descrição |
|----------------|-----------|
| `SKILL.md` | Obrigatório - Metadata e documentação |
| `scripts/` | Opcional - Scripts de install/uninstall |
| `references/` | Opcional - Templates e docs extras |

## Pastas Opcionais

| Pasta/Arquivo | Descrição |
|----------------|-----------|
| `references/templates/` | Templates de uso |
| `references/docs/` | Documentação adicional |
| `tests/` | Testes automatizados |

## Exemplo Completo de SKILL.md

```markdown
---
name: email-automation
version: "1.2.0"
description: Automação de emails com templates e triggers
author: Seu Nome
repository: https://git.example.com/skills/email-automation.git
tags: [email, automation, templates]
requires:
  - skill: gog
    version: ">=1.0.0"
  - command: jq
    description: JSON processor
platform: linux
---

# Email Automation

## Visão Geral
Esta skill permite automatizar envios de email com templates personalizados e triggers baseados em eventos.

## Instalação
Automática via `skillmgr.sh install email-automation`

## Configuração

Crie `config/email-automation.yaml`:

```yaml
email_automation:
  default_from: "seu@email.com"
  templates_dir: "./templates"
  triggers:
    - name: daily_summary
      enabled: true
      schedule: "0 9 * * *"
```

## Uso

### Enviar Email Simples
```bash
/email-automation send --to destino@email.com --subject "Assunto" --body "Corpo do email"
```

### Enviar com Template
```bash
/email-automation send-template --to destino@email.com --template welcome
```

### Listar Templates
```bash
/email-automation list-templates
```

## Templates

Templates são arquivos `.txt` ou `.html` no diretório configurado.

Exemplo de template (templates/welcome.txt):
```
Olá {{nome}},

Bem-vindo ao nosso serviço!

Seu email: {{email}}
Data de registro: {{data}}

Atenciosamente,
Equipe
```

## Troubleshooting

### Erro: "Template not found"
Verifique se o template existe no diretório configurado.

### Erro: "Permission denied"
Verifique as credenciais de email em config/email-automation.yaml.

## Changelog

### 1.2.0 (2026-04-05)
- Adicionado suporte a templates HTML
- Melhor tratamento de erros

### 1.1.0 (2026-03-15)
- Adicionado suporte a triggers
- Melhorado logging

### 1.0.0 (2026-03-01)
- Versão inicial
```

## Suporte

Para issues ou dúvidas, abra um ticket no repositório ou entre em contato com o mantenedor.

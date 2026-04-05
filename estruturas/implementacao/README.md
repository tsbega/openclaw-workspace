# Implementação - Workspace com Memória Hierárquica + Skills Git

Este diretório contém todos os scripts e templates necessários para implementar a estrutura de workspace completa.

## 📁 Estrutura

```
implementacao/
├── scripts/
│   ├── setup-workspace.sh    # Script de setup de workspace
│   └── skillmgr.sh          # Gerenciador de skills via git
├── templates/
│   └── skill/
│       ├── SKILL.md         # Template de skill
│       └── README.md        # Documentação do template
└── configs/
    ├── workspace.yaml        # Configuração do workspace
    ├── integrations.yaml     # Configuração de integrações
    ├── schedules.yaml        # Agendas de rotinas
    └── repos.yaml            # Template de repositórios git
```

## 🚀 Quick Start

### 1. Criar um novo workspace

```bash
# Navegue até o diretório
cd ~/.openclaw/workspace-topic74/estruturas/implementacao/scripts

# Torne executável
chmod +x setup-workspace.sh skillmgr.sh

# Crie o workspace
./setup-workspace.sh meu-workspace

# Entre no workspace
cd ~/.openclaw/workspace-meu-workspace
```

### 2. Configurar repositório git

```bash
# Edite o arquivo de repositórios
nano ~/.openclaw/workspace-meu-workspace/skills/repos.yaml

# Exemplo:
# repositories:
#   - name: skills-core
#     url: https://git.seu-server.com/skills/core.git
#     branch: main
#     enabled: true
#     priority: 1
```

### 3. Sincronizar e instalar skills

```bash
# Sincronizar repositórios
./skillmgr.sh sync

# Listar skills disponíveis
./skillmgr.sh list

# Instalar uma skill
./skillmgr.sh install gog

# Listar instaladas
./skillmgr.sh list installed
```

## 📜 Scripts Detalhados

### setup-workspace.sh

Cria um workspace completo com:
- Estrutura de diretórios
- Arquivos core (SOUL.md, USER.md, MEMORY.md, etc)
- Sistema de memória hierárquica
- Configurações iniciais

```bash
# Uso
./setup-workspace.sh [nome-workspace] [url-git-opcional]

# Exemplos
./setup-workspace.sh meu-workspace
./setup-workspace.sh meu-workspace https://git.example.com/skills/core.git
```

### skillmgr.sh

Gerenciador completo de skills via git:

```bash
# Inicializar estrutura de skills
./skillmgr.sh init

# Sincronizar repositórios
./skillmgr.sh sync

# Listar skills
./skillmgr.sh list              # Disponíveis
./skillmgr.sh list installed   # Instaladas

# Buscar
./skillmgr.sh search automation

# Instalar/Remover/Atualizar
./skillmgr.sh install minha-skill
./skillmgr.sh remove minha-skill
./skillmgr.sh update minha-skill
./skillmgr.sh update all

# Gerenciar repositórios
./skillmgr.sh repo add core https://git.example.com/core.git main
./skillmgr.sh repo list
./skillmgr.sh repo remove core

# Criar nova skill
./skillmgr.sh create minha-nova-skill

# Help
./skillmgr.sh help
```

## 📋 Arquivos de Configuração

### repos.yaml
Lista de repositórios git que contém skills.

Campos:
- `name`: Nome identificador
- `url`: URL do repositório git
- `branch`: Branch padrão
- `enabled`: Se está ativo
- `priority`: Prioridade (menor = maior prioridade)

### workspace.yaml
Configurações globais do workspace.

Seções principais:
- `agent`: Configurações do agent
- `skills`: Sistema de skills
- `heartbeat`: Tarefas periódicas
- `memory`: Hierarquia de memória
- `channels`: Canais de comunicação
- `integrations`: Integrações externas
- `backup`: Configuração de backups

### integrations.yaml
Credenciais e configurações de serviços externos.

### schedules.yaml
Rotinas automatizadas programadas.

## 🧠 Sistema de Memória

### Hierarquia

```
┌─────────────────────────────────────┐
│         SESSÃO ATUAL                │
│  (Contexto da conversa - não persiste)
└─────────────────┬───────────────────┘
                  │
                  ▼
┌─────────────────────────────────────┐
│           MEMORY.md                 │
│  (Memória curada de longo prazo)    │
│  - Decisões importantes            │
│  - Conhecimento persistente         │
│  - Preferências do usuário          │
└─────────────────┬───────────────────┘
                  │
                  ▼
┌─────────────────────────────────────┐
│     memory/YYYY-MM-DD.md             │
│  (Daily notes - logs brutos)        │
│  - Logs de sessão                   │
│  - Notas do dia                     │
│  - Tarefas pendentes                │
└─────────────────────────────────────┘
```

### Fluxo de Informação

1. **Info da sessão** → `memory/YYYY-MM-DD.md`
2. **Info importante** (após 3+ refs) → `MEMORY.md`
3. **Info curada** → `MEMORY.md` (revista semanalmente)
4. **Info descartável** → Daily notes (deletada após 90 dias)

## 📦 Sistema de Skills

### Estrutura

```
skills/
├── repos.yaml         # Repositórios git configurados
├── skills.yaml       # Manifesto de skills instaladas
├── installed/        # Skills efetivamente instaladas
│   ├── gog/
│   ├── weather/
│   └── minha-skill/
└── available/        # Skills disponíveis (clonadas)
    ├── skills-core/
    │   ├── gog/
    │   └── weather/
    └── skills-custom/
        └── minha-skill/
```

### Ciclo de Vida

```
[Git Repo] ──git clone──> [available/] ──install──> [installed/]
                                      │
                                      ▼
                              [skills.yaml]
```

### Criar uma Skill

1. Crie o diretório:
```bash
mkdir -p skills/custom/minha-skill
```

2. Crie o SKILL.md:
```bash
cat > skills/custom/minha-skill/SKILL.md << 'EOF'
---
name: minha-skill
version: "0.1.0"
description: Descrição da skill
tags: [custom, automation]
---

# Minha Skill

## Descrição
[O que faz]

## Uso
[Como usar]
EOF
```

3. Commit e push:
```bash
git add .
git commit -m "feat: adicionar minha-skill"
git push
```

4. Instale:
```bash
./skillmgr.sh sync
./skillmgr.sh install minha-skill
```

## 🔧 Troubleshooting

### skillmgr.sh não encontra repositório
```bash
# Verifique se o repos.yaml está correto
cat ~/.openclaw/workspace/seu-workspace/skills/repos.yaml

# Teste conexão git
git ls-remote https://git.example.com/repo.git
```

### Skill não instala
```bash
# Verifique se o SKILL.md existe
ls -la available/*/minha-skill/SKILL.md

# Verifique dependências
grep "requires:" available/*/minha-skill/SKILL.md
```

### Erro de permissão
```bash
# Torne scripts executáveis
chmod +x ~/.openclaw/workspace/*/scripts/*.sh
```

## 📚 Documentação Adicional

- [Estrutura Completa de Workspace](../WORKSPACE-MEMORIA-HIERARQUICA.md)
- [Documentação OpenClaw](https://docs.openclaw.ai)
- [Git do Template](https://git.example.com/skills/template)

## 🤝 Contribuir

1. Fork do repositório
2. Crie sua skill no diretório apropriado
3. Teste localmente
4. Commit com Conventional Commits
5. Push e abra PR

---

_Documento criado: 2026-04-05_
_Autor: OpenClaw topic74_

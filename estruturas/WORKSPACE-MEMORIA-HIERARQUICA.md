# ESTRUTURA DE WORKSPACE OPENCLAW - MEMÓRIA FUNCIONAL + SKILLS VIA GIT

**Versão:** 1.0  
**Data:** 2026-04-05  
**Objetivo:** Criar workspace com memória hierárquica funcional e sistema de instalação de skills via repositórios git self-hosted

---

## 1. FILOSOFIA DO SISTEMA

### 1.1 Como a Memória Funciona (Baseado no Modelo Atual)

```
┌─────────────────────────────────────────────────────────────────────┐
│                    HIERARQUIA DE MEMÓRIA                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  ╔═══════════════════════════════════════════════════════════════╗   │
│  ║                  SESSÃO ATUAL (Curta)                        ║   │
│  ║  └── Contexto da conversa atual (automatico, não persiste)    ║   │
│  ╚═══════════════════════════════════════════════════════════════╝   │
│                              │                                         │
│                              ▼                                         │
│  ╔═══════════════════════════════════════════════════════════════╗   │
│  ║               MEMORY.md (Longa, Curada)                      ║   │
│  ║  └── Fatos importantes, decisões, contexto estratégico        ║   │
│  ╚═══════════════════════════════════════════════════════════════╝   │
│                              │                                         │
│                              ▼                                         │
│  ╔═══════════════════════════════════════════════════════════════╗   │
│  ║              memory/YYYY-MM-DD.md (Bruta)                    ║   │
│  ║  └── Logs diários de sessões, eventos, tarefas               ║   │
│  ╚═══════════════════════════════════════════════════════════════╝   │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

### 1.2 Princípios

1. **Memória é hierárquica** — Quanto mais importante, mais alto na hierarquia
2. **Memória curada > Memória bruta** — Daily notes são brutas; MEMORY.md é refinada
3. **Separação de responsabilidades** — Cada arquivo tem um propósito claro
4. **Escalável** — Adiciona pastas/modules sem quebrar a estrutura
5. **Git-ready** — Tudo versionado, fácil de fazer backup e sincronizar

---

## 2. ESTRUTURA DE DIRETÓRIOS

```
~/.openclaw/workspace-[nome]/
│
├── 🌟 CORE (Arquivos de Configuração)
│   ├── openclaw.yaml              # Config do agent
│   ├── SOUL.md                    # Personalidade e comportamento
│   ├── USER.md                    # Dados do usuário principal
│   ├── IDENTITY.md                # Identidade do agent (nome, avatar, emoji)
│   ├── AGENTS.md                  # Instruções operacionais
│   └── TOOLS.md                   # Notas sobre ferramentas locais
│
├── 🧠 MEMORY (Sistema de Memória)
│   ├── MEMORY.md                  # Memória de longo prazo (curada)
│   ├── memory/
│   │   ├── YYYY-MM-DD.md         # Notas diárias (logs de sessão)
│   │   └── heartbeat-state.json   # Estado dos heartbeats
│   └── context/                   # Contextos especializados
│       ├── projetos.md            # Contexto de projetos ativos
│       ├── preferências.md        # Preferências do usuário
│       └── histórico-decisoes.md  # Decisões importantes
│
├── ⚙️ SKILLS (Sistema de Skills)
│   ├── skills.yaml                # Manifesto de skills instaladas
│   ├── repos.yaml                 # Repositórios git configurados
│   ├── installed/                 # Skills instaladas
│   │   ├── gog/
│   │   ├── weather/
│   │   └── [skill-name]/
│   │       ├── SKILL.md
│   │       ├── scripts/
│   │       └── references/
│   └── available/                 # Skills disponíveis para instalar
│       └── [skill-name]/          # Clone dos repos
│
├── 🔧 CONFIG (Configurações)
│   ├── integrations.yaml          # Credenciais de integrações
│   ├── schedules.yaml             # Agendas de rotinas
│   ├── aliases.yaml               # Atalhos de comandos
│   └── custom.yaml                # Configs específicas do workspace
│
├── 📂 DATA (Dados do Usuário)
│   ├── contacts.yaml              # Contatos frequentes
│   ├── templates/                 # Templates de mensagens/email
│   ├── scripts/                   # Scripts auxiliares
│   └── exports/                   # Exports de dados
│
├── 📁 WORKSPACE (Arquivos de Trabalho)
│   ├── projetos/                  # Projetos ativos
│   ├── documentos/                # Documentos diversos
│   └── tmp/                       # Arquivos temporários
│
└── 📜 LOGS (Logs e Métricas)
    ├── sessions/
    │   └── YYYY-MM/
    ├── errors.log
    └── metrics.json
```

---

## 3. ARQUIVOS CORE - DETALHAMENTO

### 3.1 SOUL.md - Personalidade

```markdown
# SOUL.md - Personalidade do Agent

## Identidade Base
- **Nome:** [definido no IDENTITY.md]
- **Natureza:** [descrição da natureza do agent]
- **Vibe:** [formal/casual/técnico/etc]

## Comportamento
- **Tom de voz:** [como o agent se comunica]
- **Estilo de resposta:** [curto/detalhado/técnico]
- **Limiares:** [quando intervém vs fica quieto]

## Valores
- **O que é importante:** [lista de valores]
- **Red lines:** [o que não fazer]
- **Prioridades:** [ordem de prioridade]

## Specialties
- [lista de áreas de conhecimento]
- [ferramentas que domina]
- [tipos de tarefa que executa bem]
```

### 3.2 MEMORY.md - Memória de Longo Prazo

```markdown
# MEMORY.md - Memória Curada de Longo Prazo

## Sobre o Usuário
- Nome, preferências, habits
- Projetos ativos
- Contatos importantes

## Decisões Importantes
- [data] Decisão: [descrição]
- [data] Escolha: [descrição]

## Conhecimento Persistente
- Fatos que o agent aprendeu sobre o usuário
- Preferências estabilizadas
- Histórico de interações relevantes

## Projetos em Andamento
- Projeto 1: [status, próximo passo]
- Projeto 2: [status, próximo passo]

## Lições Aprendidas
- [data] [lição aprendida]
```

### 3.3 AGENTS.md - Instruções Operacionais

```markdown
# AGENTS.md - Instruções Operacionais

## Session Startup
1. Leia SOUL.md
2. Leia USER.md
3. Leia memory/YYYY-MM-DD.md (hoje + ontem)
4. Se sessão principal: Leia MEMORY.md

## Red Lines
- Não delete arquivos sem perguntar
- Não envie mensagens externas sem confirmação
- Não execute comandos destrutivos

## Heartbeats
- Verificar emails a cada [X] horas
- Atualizar daily notes
- Verificar próximos eventos

## Sistema de Memória
- Cada sessão termina com resumo em memory/YYYY-MM-DD.md
- Informações importantes sobem para MEMORY.md
- Daily notes são bruta; MEMORY.md é curada
```

### 3.4 HEARTBEAT.md - Tarefas Periódicas

```markdown
# HEARTBEAT.md - Tarefas Automáticas

## Checks Rotativos (a cada ~6h)
- [x] Emails (a cada 4 heartbeats)
- [x] Calendário (a cada 6 heartbeats)
- [x] Notificações (a cada 3 heartbeats)

## Rotinas Diárias
- [ ] Atualizar memory/YYYY-MM-DD.md
- [ ] Revisar projetos pendentes
- [ ] Backup de workspace (semanal)

## Alertas
- [ ] Novo email importante → notificar
- [ ] Evento em <2h → notificar
- [ ] Tarefa pendente → follow-up
```

---

## 4. SISTEMA DE SKILLS VIA GIT

### 4.1 Arquitetura do Sistema

```
┌─────────────────────────────────────────────────────────────────────┐
│                    SISTEMA DE SKILLS GIT-BASED                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  [User Command]                                                      │
│       │                                                              │
│       ├──► /skill install [nome]                                     │
│       ├──► /skill update [nome]                                      │
│       ├──► /skill remove [nome]                                      │
│       ├──► /skill list                                              │
│       └──► /skill search [query]                                    │
│                                                                      │
│  [Skill Manager]                                                     │
│       │                                                              │
│       ├──► Ler repos.yaml (lista de repositórios)                   │
│       ├──► Clonar/atualizar repos (git clone/fetch)                 │
│       ├──► Parsear SKILL.md de cada skill                           │
│       ├──► Verificar dependências                                   │
│       └──► Instalar em ~/.openclaw/skills/installed/[skill]          │
│                                                                      │
│  [Git Repos (Self-Hosted)]                                           │
│       │                                                              │
│       ├──► https://git.seu-server.com/skills/
│       │   ├── gog/
│       │   │   └── SKILL.md + scripts/ + references/
│       │   ├── github-analytics/
│       │   │   └── SKILL.md + scripts/
│       │   └── [sua-skill-custom]/
│       │       └── SKILL.md + scripts/ + references/
│       │                                                              │
│       └──► https://git.seu-server.com/agent-skills/                  │
│           └── [outras skills]                                        │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

### 4.2 repos.yaml - Repositórios Configurados

```yaml
# Repositórios de skills (self-hosted Git)
repositories:
  - name: skills-core
    url: https://git.seu-server.com/skills/core.git
    branch: main
    enabled: true
    priority: 1
    description: Skills core/oficiais

  - name: skills-custom
    url: https://git.seu-server.com/skills/custom.git
    branch: main
    enabled: true
    priority: 2
    description: Skills customizadas do usuário

  - name: skills-community
    url: https://git.seu-server.com/skills/community.git
    branch: main
    enabled: false  # Desabilitado por padrão
    priority: 3
    description: Skills da comunidade

  # Adicionar quantos precisar
  - name: skills-empresa
    url: https://git.seu-server.com/agent/skills-empresa.git
    branch: production
    enabled: true
    priority: 1
    description: Skills específicas da empresa
```

### 4.3 skills.yaml - Manifesto de Skills Instaladas

```yaml
# Skills atualmente instaladas no workspace
installed_skills:
  - name: gog
    version: "1.2.3"
    installed_at: "2026-03-30"
    source_repo: skills-core
    status: active
    config:
      email: true
      calendar: true
      drive: true

  - name: weather
    version: "0.8.1"
    installed_at: "2026-03-30"
    source_repo: skills-core
    status: active

  - name: github
    version: "2.0.0"
    installed_at: "2026-04-01"
    source_repo: skills-core
    status: active

  - name: minha-skill-custom
    version: "0.1.0"
    installed_at: "2026-04-05"
    source_repo: skills-custom
    status: active
    custom: true

# Atualizações disponíveis
updates_available:
  - name: gog
    current_version: "1.2.3"
    latest_version: "1.3.0"
    source_repo: skills-core
```

### 4.4 Estrutura de uma Skill (no repositório git)

```
minha-skill/
│
├── SKILL.md                    # Obrigatório - Metadata e instruções
├── README.md                   # Documentação de uso
│
├── scripts/                    # Scripts auxiliares
│   ├── install.sh              # Script de instalação (opcional)
│   ├── setup.sh                # Setup inicial
│   └── helpers/
│       └── [scripts]
│
├── references/                 # Referências e templates
│   ├── templates/
│   │   └── [templates]
│   └── docs/
│       └── [documentação]
│
├── src/                        # Código fonte (se houver)
│   └── [código]
│
├── tests/                      # Testes (opcional)
│   └── [testes]
│
└── .skill-manifest.json        # Manifesto machine-readable
```

### 4.5 SKILL.md - Exemplo de Skill

```markdown
---
name: minha-skill-custom
version: "0.1.0"
description: Uma skill customizada para [finalidade]
author: Seu Nome
repository: https://git.seu-server.com/skills/custom/minha-skill.git
tags: [custom, automation, ejemplo]
requires:
  - skill: gog
    version: ">=1.0.0"
  - command: jq
    description: JSON processor
platform: linux
---

# SKILL.md - Minha Skill Customizada

## Descrição
Esta skill faz [o que ela faz].

## Pré-requisitos
- `gog` instalado (para integração com Gmail)
- `jq` instalado (para processamento de JSON)

## Comandos

### /minha-skill accion1
Executa [ação 1].

**Uso:**
```
/minha-skill accion1 --param1 valor1
```

### /minha-skill accion2
Executa [ação 2].

**Uso:**
```
/minha-skill accion2 --param2 valor2
```

## Configuração
Edite `config/custom.yaml`:
```yaml
minha_skill:
  api_key: "sua-chave-aqui"
  endpoint: "https://api.exemplo.com"
```

## Fluxo de Execução

1. [Primeiro passo]
2. [Segundo passo]
3. [Terceiro passo]

## Exemplos

### Exemplo 1: [descrição]
```bash
[comando de exemplo]
```

### Exemplo 2: [descrição]
```bash
[comando de exemplo]
```

## Troubleshooting

**Problema:** [descrição do problema]
**Solução:** [como resolver]
```

---

## 5. COMANDOS DO SISTEMA DE SKILLS

### 5.1 Comandos Principais

| Comando | Descrição | Exemplo |
|---------|-----------|---------|
| `/skill list` | Lista todas as skills disponíveis | `/skill list` |
| `/skill list installed` | Lista skills instaladas | `/skill list installed` |
| `/skill search [query]` | Busca skills por nome/tag | `/skill search analytics` |
| `/skill install [nome]` | Instala uma skill | `/skill install gog` |
| `/skill update [nome]` | Atualiza uma skill | `/skill update gog` |
| `/skill update all` | Atualiza todas | `/skill update all` |
| `/skill remove [nome]` | Remove uma skill | `/skill remove gog` |
| `/skill info [nome]` | Mostra detalhes de uma skill | `/skill info gog` |
| `/skill repo add [nome] [url]` | Adiciona repositório | `/skill repo add meu-repo https://git.seu-server.com/repo.git` |
| `/skill repo list` | Lista repositórios | `/skill repo list` |
| `/skill repo remove [nome]` | Remove repositório | `/skill repo remove meu-repo` |

### 5.2 Fluxo de Instalação de Skill

```
┌─────────────────────────────────────────────────────────────────────┐
│                    FLUXO: /skill install [nome]                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  [1. Validar Comando]                                                │
│       └── Verificar se skill existe em algum repositório            │
│                                                                      │
│  [2. Checar Dependências]                                           │
│       ├── Verificar skills requeridas                               │
│       ├── Verificar comandos requeridos                             │
│       └── Se faltar algo → avisar usuário                           │
│                                                                      │
│  [3. Clonar/Atualizar Repositório]                                  │
│       ├── Se skill já existe → git pull                             │
│       └── Se não existe → git clone                                 │
│                                                                      │
│  [4. Validar Skill]                                                 │
│       ├── Verificar SKILL.md existe                                 │
│       ├── Parsear metadata                                          │
│       └── Verificar estrutura mínima                                │
│                                                                      │
│  [5. Instalar]                                                      │
│       ├── Copiar arquivos para installed/                            │
│       ├── Executar scripts de setup (se houver)                     │
│       ├── Atualizar skills.yaml                                      │
│       └── Criar config inicial (se houver)                          │
│                                                                      │
│  [6. Notificar]                                                     │
│       └── Informar usuário sobre sucesso/instruções de uso          │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 6. SCRIPT DE IMPLEMENTAÇÃO

### 6.1 Skill Manager (skillmgr.sh)

```bash
#!/bin/bash
# skillmgr.sh - Gerenciador de skills via git

WORKSPACE_DIR="$HOME/.openclaw/workspace"
SKILLS_DIR="$WORKSPACE_DIR/skills"
REPOS_DIR="$SKILLS_DIR/available"
INSTALLED_DIR="$SKILLS_DIR/installed"
REPOS_YAML="$SKILLS_DIR/repos.yaml"
MANIFEST_YAML="$SKILLS_DIR/skills.yaml"

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Inicializar estrutura de diretórios
init() {
    mkdir -p "$REPOS_DIR" "$INSTALLED_DIR"
    if [ ! -f "$REPOS_YAML" ]; then
        cat > "$REPOS_YAML" << 'EOF'
repositories:
  - name: skills-core
    url: https://git.seu-server.com/skills/core.git
    branch: main
    enabled: true
    priority: 1
EOF
    fi
    if [ ! -f "$MANIFEST_YAML" ]; then
        cat > "$MANIFEST_YAML" << 'EOF'
installed_skills: []
updates_available: []
EOF
    fi
    log_info "Estrutura de skills inicializada"
}

# Sincronizar todos os repositórios
sync_repos() {
    log_info "Sincronizando repositórios..."
    while IFS= read -r repo; do
        name=$(echo "$repo" | grep -oP '(?<=name: ).*')
        url=$(echo "$repo" | grep -oP '(?<=url: ).*')
        branch=$(echo "$repo" | grep -oP '(?<=branch: ).*' || echo "main")
        enabled=$(echo "$repo" | grep -oP '(?<=enabled: ).*' || echo "true")
        
        if [ "$enabled" != "true" ]; then
            continue
        fi
        
        repo_path="$REPOS_DIR/$name"
        if [ -d "$repo_path" ]; then
            log_info "Atualizando $name..."
            git -C "$repo_path" pull
        else
            log_info "Clonando $name..."
            git clone -b "$branch" "$url" "$repo_path"
        fi
    done < <(grep -Pzo 'repositories:\s*\n\s*-\s*name:' "$REPOS_YAML" | tr '\0' '\n')
    log_info "Sincronização completa"
}

# Listar skills disponíveis
list_available() {
    log_info "Skills disponíveis:"
    for repo_dir in "$REPOS_DIR"/*; do
        if [ -d "$repo_dir" ]; then
            repo_name=$(basename "$repo_dir")
            echo -e "\n  ${GREEN}Repo: $repo_name${NC}"
            for skill_dir in "$repo_dir"/*/; do
                if [ -f "$skill_dir/SKILL.md" ]; then
                    skill_name=$(basename "$skill_dir")
                    description=$(head -10 "$skill_dir/SKILL.md" | grep -oP '(?<=description: ).*' || echo "Sem descrição")
                    echo -e "    - $skill_name: $description"
                fi
            done
        fi
    done
}

# Listar skills instaladas
list_installed() {
    log_info "Skills instaladas:"
    if [ ! -f "$MANIFEST_YAML" ]; then
        echo "  Nenhuma skill instalada"
        return
    fi
    while IFS= read -r skill; do
        name=$(echo "$skill" | grep -oP '(?<=name: ).*')
        version=$(echo "$skill" | grep -oP '(?<=version: ").*?(?=")')
        status=$(echo "$skill" | grep -oP '(?<=status: ).*')
        custom=$(echo "$skill" | grep -oP '(?<=custom: ).*')
        
        custom_tag=""
        [ "$custom" = "true" ] && custom_tag=" (custom)"
        
        echo -e "  - $name v$version [$status]$custom_tag"
    done < <(grep -Pzo 'installed_skills:\s*\n\s*-\s*name:' "$MANIFEST_YAML" | tr '\0' '\n')
}

# Instalar skill
install_skill() {
    skill_name="$1"
    if [ -z "$skill_name" ]; then
        log_error "Nome da skill é obrigatório"
        return 1
    fi
    
    # Buscar skill nos repos
    skill_path=""
    for repo_dir in "$REPOS_DIR"/*; do
        if [ -d "$repo_dir/$skill_name" ] && [ -f "$repo_dir/$skill_name/SKILL.md" ]; then
            skill_path="$repo_dir/$skill_name"
            break
        fi
    done
    
    if [ -z "$skill_path" ]; then
        log_error "Skill '$skill_name' não encontrada"
        return 1
    fi
    
    # Verificar dependências
    deps=$(grep -A 10 "requires:" "$skill_path/SKILL.md" 2>/dev/null | grep -oP '(?<=- skill: ).*' || true)
    if [ -n "$deps" ]; then
        log_info "Verificando dependências..."
        for dep in $deps; do
            if [ ! -d "$INSTALLED_DIR/$dep" ]; then
                log_warn "Dependência '$dep' não instalada. Instalando..."
                install_skill "$dep"
            fi
        done
    fi
    
    # Instalar
    log_info "Instalando $skill_name..."
    mkdir -p "$INSTALLED_DIR/$skill_name"
    cp -r "$skill_path/"* "$INSTALLED_DIR/$skill_name/"
    
    # Atualizar manifest
    version=$(grep -oP '(?<=version: ").*?(?=")' "$skill_path/SKILL.md" || echo "0.0.1")
    echo "  - name: $skill_name
    version: \"$version\"
    installed_at: \"$(date +%Y-%m-%d)\"
    status: active" >> "$MANIFEST_YAML"
    
    log_info "$skill_name instalada com sucesso!"
}

# Remover skill
remove_skill() {
    skill_name="$1"
    if [ -z "$skill_name" ]; then
        log_error "Nome da skill é obrigatório"
        return 1
    fi
    
    if [ ! -d "$INSTALLED_DIR/$skill_name" ]; then
        log_error "Skill '$skill_name' não está instalada"
        return 1
    fi
    
    log_info "Removendo $skill_name..."
    rm -rf "$INSTALLED_DIR/$skill_name"
    
    # Atualizar manifest (simplificado)
    sed -i "/name: $skill_name/,/status: active/d" "$MANIFEST_YAML"
    
    log_info "$skill_name removida com sucesso"
}

# Atualizar skill
update_skill() {
    skill_name="$1"
    if [ -z "$skill_name" ]; then
        log_error "Nome da skill é obrigatório"
        return 1
    fi
    
    # Sync repos primeiro
    sync_repos
    
    # Se skill existe no repos, reinstalar
    for repo_dir in "$REPOS_DIR"/*; do
        if [ -d "$repo_dir/$skill_name" ]; then
            log_info "Atualizando $skill_name..."
            rm -rf "$INSTALLED_DIR/$skill_name"
            install_skill "$skill_name"
            return
        fi
    done
    
    log_error "Skill '$skill_name' não encontrada nos repositórios"
}

# Buscar skill
search_skill() {
    query="$1"
    if [ -z "$query" ]; then
        log_error "Query de busca é obrigatória"
        return 1
    fi
    
    log_info "Buscando por '$query'..."
    results=0
    
    for skill_dir in "$REPOS_DIR"/*/*/; do
        if [ -f "$skill_dir/SKILL.md" ]; then
            skill_name=$(basename "$skill_dir")
            content=$(cat "$skill_dir/SKILL.md")
            
            if echo "$content" | grep -iq "$query"; then
                echo -e "\n  ${GREEN}$skill_name${NC}"
                echo "$content" | grep -oP '(?<=description: ).*' | head -1 | sed 's/^/    /'
                ((results++))
            fi
        fi
    done
    
    if [ $results -eq 0 ]; then
        log_warn "Nenhuma skill encontrada para '$query'"
    else
        log_info "$results skill(s) encontrada(s)"
    fi
}

# Main
case "$1" in
    init)
        init
        ;;
    sync)
        sync_repos
        ;;
    list)
        if [ "$2" = "installed" ]; then
            list_installed
        else
            list_available
        fi
        ;;
    install)
        install_skill "$2"
        ;;
    remove)
        remove_skill "$2"
        ;;
    update)
        if [ "$2" = "all" ]; then
            sync_repos
            while IFS= read -r skill; do
                name=$(echo "$skill" | grep -oP '(?<=name: ).*')
                update_skill "$name"
            done < <(grep -Pzo 'installed_skills:\s*\n\s*-\s*name:' "$MANIFEST_YAML" | tr '\0' '\n')
        else
            update_skill "$2"
        fi
        ;;
    search)
        search_skill "$2"
        ;;
    help|--help|-h)
        echo "Uso: skillmgr.sh [comando] [argumentos]"
        echo ""
        echo "Comandos:"
        echo "  init              - Inicializar estrutura de skills"
        echo "  sync              - Sincronizar repositórios git"
        echo "  list              - Listar skills disponíveis"
        echo "  list installed    - Listar skills instaladas"
        echo "  install [nome]    - Instalar skill"
        echo "  remove [nome]     - Remover skill"
        echo "  update [nome]     - Atualizar skill"
        echo "  update all        - Atualizar todas as skills"
        echo "  search [query]    - Buscar skill"
        ;;
    *)
        echo "Use: skillmgr.sh help"
        ;;
esac
```

### 6.2 Integrar com OpenClaw (skillmgr Tool)

```bash
#!/bin/bash
# openclaw-skillmgr-tool.sh - Tool para integração com OpenClaw

# Este script deve ser chamado pelo OpenClaw agent
# e responde em JSON para o agent processar

command="$1"
shift

case "$command" in
    "list-installed")
        echo "{\"skills\": ["
        first=true
        while IFS= read -r line; do
            name=$(echo "$line" | grep -oP '(?<=name: ).*')
            version=$(echo "$line" | grep -oP '(?<=version: ").*?(?=")')
            [ -n "$name" ] || continue
            $first || echo ","
            echo -n "  {\"name\": \"$name\", \"version\": \"$version\"}"
            first=false
        done < <(grep -Pzo 'installed_skills:\s*\n\s*-\s*name:' "$HOME/.openclaw/workspace/skills/skills.yaml" 2>/dev/null | tr '\0' '\n')
        echo ""
        echo "]}"
        ;;
    "search")
        query="$1"
        echo "{\"results\": ["
        first=true
        for skill_dir in "$HOME/.openclaw/workspace/skills/available"/*/*/; do
            [ -f "$skill_dir/SKILL.md" ] || continue
            skill_name=$(basename "$skill_dir")
            if echo "$skill_name" | grep -iq "$query"; then
                desc=$(head -10 "$skill_dir/SKILL.md" | grep -oP '(?<=description: ).*' | head -1)
                $first || echo ","
                echo -n "  {\"name\": \"$skill_name\", \"description\": \"$desc\"}"
                first=false
            fi
        done
        echo ""
        echo "]}"
        ;;
    "install")
        skill_name="$1"
        echo "{\"status\": \"installing\", \"skill\": \"$skill_name\"}"
        # Chama skillmgr.sh install
        /path/to/skillmgr.sh install "$skill_name"
        echo "{\"status\": \"installed\", \"skill\": \"$skill_name\"}"
        ;;
    *)
        echo "{\"error\": \"Unknown command\"}"
        ;;
esac
```

---

## 7. REPOSITÓRIOS GIT SELF-HOSTED - ESTRUTURA SUGERIDA

### 7.1 Estrutura Recomendada (Gitea/GitLab Self-Hosted)

```
┌─────────────────────────────────────────────────────────────────────┐
│                    GITEA/GITLAB SELF-HOSTED                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  ┌─────────────────────────────────────────────────────────────┐   │
│  │  ORGANIZAÇÃO: agent-skills                                   │   │
│  ├─────────────────────────────────────────────────────────────┤   │
│  │                                                              │   │
│  │  📁 skills-core/                   (repo principal)        │   │
│  │     ├── gog/                       (skill gog)              │   │
│  │     ├── weather/                    (skill weather)          │   │
│  │     ├── github/                     (skill github)           │   │
│  │     └── [outras-oficiais]/                                 │   │
│  │                                                              │   │
│  │  📁 skills-custom/                 (repo do usuário)        │   │
│  │     ├── minha-skill-1/             (skill custom 1)          │   │
│  │     ├── minha-skill-2/             (skill custom 2)          │   │
│  │     └── [seus-projetos]/                                  │   │
│  │                                                              │   │
│  │  📁 agent-config/                   (configs do agent)      │   │
│  │     ├── workspaces/                 (templates de workspace)│   │
│  │     ├── memory-templates/           (templates de memória)   │   │
│  │     └── prompts/                    (prompts especializados) │   │
│  │                                                              │   │
│  │  📁 agent-souls/                   (personalidades)         │   │
│  │     ├── developer/                  (SOUL.md para devs)      │   │
│  │     ├── business/                   (SOUL.md para negócios) │   │
│  │     └── creative/                   (SOUL.md para criativos) │   │
│  │                                                              │   │
│  └─────────────────────────────────────────────────────────────┘   │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

### 7.2 Workflow de Publicação de Nova Skill

```
┌─────────────────────────────────────────────────────────────────────┐
│                    WORKFLOW: Publicar Nova Skill                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  [1. Desenvolvimento Local]                                         │
│       ├── Criar diretório skill em workspace                        │
│       ├── Desenvolver SKILL.md + scripts                           │
│       └── Testar localmente                                         │
│                                                                      │
│  [2. Publicar no Git Self-Hosted]                                   │
│       ├── git init                                                  │
│       ├── git add .                                                 │
│       ├── git commit -m "feat: nova skill X"                        │
│       └── git push origin main                                     │
│                                                                      │
│  [3. Atualizar repos.yaml (se novo repo)]                          │
│       ├── Editar repos.yaml                                         │
│       └── git push                                                  │
│                                                                      │
│  [4. Agent Sincroniza]                                             │
│       └── Na próxima sessão, agent faz sync automatico              │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 8. CONFIGURAÇÃO DO WORKSPACE YAML

### 8.1 openclaw.yaml

```yaml
# Configuração do Workspace OpenClaw
version: "1.0"
name: "meu-workspace"
type: "personal"  # personal | professional | team

# Memória
memory:
  enabled: true
  retention:
    daily_notes_days: 90      # Manter daily notes por 90 dias
    memorry_max_size: "10MB"   # Tamanho máximo do MEMORY.md
    cleanup_interval: "weekly" # Limpeza automática semanal

# Skills
skills:
  manager: "git-based"        # git-based | cli | manual
  repos:
    - name: skills-core
      url: https://git.seu-server.com/agent-skills/skills-core.git
      enabled: true
      priority: 1
    - name: skills-custom
      url: https://git.seu-server.com/agent-skills/skills-custom.git
      enabled: true
      priority: 2
  auto_update: true            # Atualizar skills automaticamente
  update_interval: "daily"     # Frequência de update

# Heartbeats
heartbeat:
  enabled: true
  interval_minutes: 30
  tasks:
    - name: email-check
      enabled: true
      interval: 4  # A cada 4 heartbeats
    - name: calendar-check
      enabled: true
      interval: 6
    - name: memory-maintenance
      enabled: true
      interval: 24  # Daily

# Channels
channels:
  - telegram
  - whatsapp
  - slack  # se configurado

# Integrações
integrations:
  gmail:
    enabled: true
    account: "user@gmail.com"
  calendar:
    enabled: true
    provider: "google"
  drive:
    enabled: true
    provider: "google"

# Backups
backup:
  enabled: true
  interval: "daily"
  destination: "s3"  # s3 | local | git
  retention_days: 30
```

---

## 9. INSTALAÇÃO E SETUP

### 9.1 Script de Inicialização de Novo Workspace

```bash
#!/bin/bash
# setup-workspace.sh - Setup inicial de workspace com memória hierárquica

set -e

WORKSPACE_NAME="${1:-default}"
WORKSPACE_DIR="$HOME/.openclaw/workspace-$WORKSPACE_NAME"

echo "Criando workspace: $WORKSPACE_NAME"
echo "Diretório: $WORKSPACE_DIR"

# Criar estrutura de diretórios
mkdir -p "$WORKSPACE_DIR"/{memory/{context,projects},skills/{installed,available},config,data/{templates,scripts,exports},workspace/{projetos,documentos,tmp},logs/{sessions,errors}}

# Criar arquivos core
cat > "$WORKSPACE_DIR/SOUL.md" << 'EOF'
# SOUL.md - Personalidade do Agent

## Identidade
- **Nome:** [Defina o nome]
- **Natureza:** [Descreva a natureza]
- **Vibe:** [Formal/Casual/Técnico/etc]

## Comportamento
- **Tom:** [Como se comunica]
- **Estilo:** [Curto/Detalhado]
- **Intervenção:** [Quando fala/quiete]

## Valores
- **Importante:** [Lista]
- **Red Lines:** [Não fazer]
- **Prioridades:** [Ordem]

## Especialidades
- [Áreas que domina]
EOF

cat > "$WORKSPACE_DIR/USER.md" << 'EOF'
# USER.md - Sobre o Usuário

## Dados Básicos
- **Nome:** [Nome do usuário]
- **Como chamar:** [Preferência]
- **Timezone:** [Timezone]

## Preferências
- **Comunicação:** [Estilo preferido]
- **Detalhamento:** [Curto/Longo]
- **Horário:** [Disponibilidade]

## Contexto
- [Projetos atuais]
- [Objetivos]
- [Histórico relevante]
EOF

cat > "$WORKSPACE_DIR/MEMORY.md" << 'EOF'
# MEMORY.md - Memória de Longo Prazo

## Sobre o Usuário
[Perfil curado do usuário]

## Decisões Importantes
[Decisões tomadas]

## Projetos em Andamento
[Projetos com status]

## Conhecimento Persistente
[Fatos aprendidos]

## Lições Aprendidas
[Experiências relevantes]
EOF

cat > "$WORKSPACE_DIR/AGENTS.md" << 'EOF'
# AGENTS.md - Instruções Operacionais

## Session Startup
1. Leia SOUL.md
2. Leia USER.md
3. Leia memory/YYYY-MM-DD.md (hoje + ontem)
4. Se MAIN SESSION: Leia MEMORY.md

## Red Lines
- Não delete sem perguntar
- Não envieexterno sem confirmar
- Não execute destrutivo

## Heartbeats
- Checks emails: a cada 4 heartbeats
- Checks calendario: a cada 6 heartbeats
- Limpeza de memória: daily

## Memória
- Daily notes: Brutas, em memory/YYYY-MM-DD.md
- Memória curada: MEMORY.md
- Info importante → MEMORY.md
- Info de sessão → memory/YYYY-MM-DD.md
EOF

cat > "$WORKSPACE_DIR/HEARTBEAT.md" << 'EOF'
# HEARTBEAT.md - Tarefas Periódicas

## Checks Rotativos (~6h)
- [x] Emails
- [x] Calendário
- [x] Notificações

## Rotinas Diárias
- [ ] Atualizar daily notes
- [ ] Revisar pendências
- [ ] Backup semanal

## Alertas
- [ ] Email urgente → notificar
- [ ] Evento <2h → notificar
- [ ] Tarefa pendente → follow-up
EOF

cat > "$WORKSPACE_DIR/skills/repos.yaml" << 'EOF'
repositories:
  - name: skills-core
    url: https://git.seu-server.com/agent-skills/skills-core.git
    branch: main
    enabled: true
    priority: 1
    description: Skills core do agent

  - name: skills-custom
    url: https://git.seu-server.com/agent-skills/skills-custom.git
    branch: main
    enabled: true
    priority: 2
    description: Skills customizadas
EOF

cat > "$WORKSPACE_DIR/skills/skills.yaml" << 'EOF'
installed_skills: []
updates_available: []
EOF

# Criar daily notes inicial
TODAY=$(date +%Y-%m-%d)
cat > "$WORKSPACE_DIR/memory/$TODAY.md" << EOF
# Daily Notes - $TODAY

## Sessões
- [HH:MM] Início da sessão

## Tarefas
- [ ] [tarefa]

## Decisões
- [decisão tomada]

## Notas
[notas diversas]

## Próximo Passo
[o que fazer a seguir]
EOF

echo ""
echo "✅ Workspace '$WORKSPACE_NAME' criado com sucesso!"
echo ""
echo "Estrutura:"
tree -L 2 "$WORKSPACE_DIR" 2>/dev/null || find "$WORKSPACE_DIR" -maxdepth 2 -type d | head -20
echo ""
echo "Próximos passos:"
echo "1. Edite SOUL.md com a personalidade do agent"
echo "2. Edite USER.md com os dados do usuário"
echo "3. Configure os repositórios git em skills/repos.yaml"
echo "4. Execute: ./skillmgr.sh sync"
echo "5. Execute: ./skillmgr.sh list"
```

---

## 10. ROADMAP DE IMPLEMENTAÇÃO

### Fase 1: Foundation (Semana 1)
- [ ] Definir estrutura de diretórios
- [ ] Criar scripts de setup
- [ ] Implementar skill manager básico (skillmgr.sh)
- [ ] Testar ciclo: clone → install → use

### Fase 2: Git Sync (Semana 2)
- [ ] Implementar sync de múltiplos repos
- [ ] Adicionar suporte a branches
- [ ] Criar sistema de versionamento
- [ ] Implementar auto-update

### Fase 3: Integração OpenClaw (Semana 3)
- [ ] Integrar skill manager como tool do OpenClaw
- [ ] Criar comandos /skill
- [ ] Implementar busca de skills
- [ ] Adicionar ao heartbeat para sync automático

### Fase 4: Polish (Semana 4)
- [ ] Documentação completa
- [ ] Testes automatizados
- [ ] Tutorial de criação de skills
- [ ] Template de repositório

---

## 11. EXEMPLOS DE SKILLS CUSTOMIZADAS

### 11.1 Skill: "minha-rotina-diaria"

```markdown
---
name: minha-rotina-diaria
version: "0.1.0"
description: Executa rotina diária personalizada
author: Usuario
tags: [automation, daily, routine]
requires:
  - command: curl
platform: linux
---

# SKILL.md - Minha Rotina Diária

## Descrição
Executa uma rotina diária personalizada incluindo:
- Verificação de emails importantes
- Resumo do dia anterior
- Próximos eventos do calendário
- Tarefas pendentes

## Comandos

### /rotina-diaria
Executa a rotina diária completa.

### /rotina-diaria resumida
Executa versão resumida (sem detalhamento).

## Configuração
Nenhuma configuração necessária.
```

### 11.2 Skill: "resumo-semanal"

```markdown
---
name: resumo-semanal
version: "0.1.0"
description: Gera resumo semanal de atividades
author: Usuario
tags: [reporting, weekly, summary]
requires:
  - skill: gog
platform: linux
---

# SKILL.md - Resumo Semanal

## Descrição
Analisa as atividades da semana e gera um resumo executive.

## Comandos

### /resumo-semanal
Gera resumo da semana atual.

### /resumo-semanal [data]
Gera resumo da semana de uma data específica.

## Output
- Total de emails enviados/recebidos
- Eventos do calendário
- Tarefas concluídas
- Principais decisões
```

---

_Documento criado: 2026-04-05_  
_Autor: OpenClaw topic74_  
_Versão: 1.0_

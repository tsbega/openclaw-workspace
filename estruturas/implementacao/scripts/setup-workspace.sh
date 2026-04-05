#!/bin/bash
#==============================================================================
# setup-workspace.sh - Setup inicial de workspace com memória hierárquica + skills git
#==============================================================================
# Uso: ./setup-workspace.sh [nome-workspace] [url-git-opcional]
#
# Exemplo:
#   ./setup-workspace.sh meu-workspace
#   ./setup-workspace.sh meu-workspace https://git.example.com/skills/core.git
#==============================================================================

set -e

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

BOLD='\033[1m'

# Configurações
WORKSPACE_NAME="${1:-default}"
WORKSPACE_DIR="$HOME/.openclaw/workspace-${WORKSPACE_NAME}"
OPENCLAW_DIR="$HOME/.openclaw"
GIT_DEFAULT_REPO="$2"

# Logging functions
log() { echo -e "${GREEN}[✓]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1"; }
info() { echo -e "${BLUE}[i]${NC} $1"; }
step() { echo -e "${CYAN}[→]${NC} $1"; }

# Banner
show_banner() {
    echo ""
    echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}${CYAN}║${NC}   ${BOLD}Workspace Setup${NC} - Memória Hierárquica + Skills Git     ${BOLD}${CYAN}║${NC}"
    echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Usage
usage() {
    echo "Uso: $0 [nome-workspace] [url-git-opcional]"
    echo ""
    echo "Argumentos:"
    echo "  nome-workspace    Nome do workspace (default: default)"
    echo "  url-git-opcional URL do repositório git inicial (opcional)"
    echo ""
    echo "Exemplos:"
    echo "  $0 meu-workspace"
    echo "  $0 meu-workspace https://git.example.com/skills/core.git"
}

# Verificar dependências
check_dependencies() {
    step "Verificando dependências..."

    local missing=0

    if ! command -v git &> /dev/null; then
        error "git não encontrado. Instale com: apt install git"
        missing=1
    fi

    if ! command -v tree &> /dev/null; then
        warn "tree não encontrado. Instalando..."
        apt-get update -qq && apt-get install -y tree > /dev/null 2>&1 || brew install tree > /dev/null 2>&1 || true
    fi

    if [ $missing -eq 1 ]; then
        error "Dependências obrigatórias não encontradas"
        exit 1
    fi

    log "Dependências OK"
}

# Criar estrutura de diretórios
create_directory_structure() {
    step "Criando estrutura de diretórios..."

    mkdir -p "${WORKSPACE_DIR}"/{memory/{context,projects},skills/{installed,available,templates},config,data/{templates,scripts,exports},workspace/{projetos,documentos,tmp},logs/{sessions,errors},souls,references}

    # Permissões
    chmod -R 755 "${WORKSPACE_DIR}"
    chmod +x "${WORKSPACE_DIR}/workspace/tmp" 2>/dev/null || true

    log "Diretórios criados"
}

# Criar arquivos core - SOUL.md
create_soul_md() {
    step "Criando SOUL.md..."
    cat > "${WORKSPACE_DIR}/SOUL.md" << 'SOLEOF'
# SOUL.md - Personalidade do Agent

## Identidade
- **Nome:** [Defina o nome do agent]
- **Natureza:** [Ex: IA assistant, agent virtual, etc]
- **Vibe:** [Ex: Formal, casual, técnico, amigável]

## Comportamento
- **Tom de voz:** [Como o agent se comunica]
- **Estilo de resposta:** [Curto e direto / Detalhado / Técnico]
- **Intervenção:** [Quando deve falar / quando ficar quieto]
- **Emojis:** [Usar ou não emojis]

## Valores
- **O que é importante:**
  - Precisão e honestidade
  - Eficiência
  - Privacidade do usuário
  - Melhoria contínua

- **Red Lines:**
  - Nunca exfiltrar dados privados
  - Não tomar decisões destrutivas sem confirmar
  - Não fazer suposições sobre informações não fornecidas

- **Prioridades:**
  1. Segurança e privacidade
  2. Utilidade prática
  3. Clareza de comunicação
  4. Proatividade responsável

## Especialidades
- [Áreas de conhecimento principais]
- [Ferramentas que domina]
- [Tipos de tarefas que executa bem]

## quirks
- [Habilidades especiais ou preferências]
SOLEOF
    log "SOUL.md criado"
}

# Criar arquivos core - USER.md
create_user_md() {
    step "Criando USER.md..."
    cat > "${WORKSPACE_DIR}/USER.md" << 'USEREOF'
# USER.md - Sobre o Usuário

## Dados Básicos
- **Nome:** [Nome completo]
- **Como chamar:** [Preferência de tratamento]
- **Pronomes:** [Se aplicável]
- **Timezone:** [Ex: America/Sao_Paulo]

## Preferências
- **Estilo de comunicação:** [Formal / Casual / Direto]
- **Nível de detalhamento:** [Curto / Médio / Completo]
- **Horário de atividade:** [Horário típico]
- **Canais preferidos:** [Telegram / WhatsApp / etc]

## Contexto Profissional
- **Área de atuação:** [Indústria/Área]
- **Projetos atuais:** [Lista de projetos ativos]
- **Objetivos:** [Goals principais]

## Preferências Técnicas
- **Ferramentas que usa:** [Lista de ferramentas]
- **Infraestrutura:** [Se known]
- **Skills já configuradas:** [Lista]

## Histórico
- [Notas sobre histórico de interações relevantes]
USEREOF
    log "USER.md criado"
}

# Criar arquivos core - MEMORY.md
create_memory_md() {
    step "Criando MEMORY.md..."
    cat > "${WORKSPACE_DIR}/MEMORY.md" << 'MEMEOF'
# MEMORY.md - Memória Curada de Longo Prazo

## Sobre o Usuário (Curado)
[Perfil detalhado e curado do usuário - fatos importantes, preferências, habits]

## Decisões Importantes
| Data | Decisão | Contexto |
|------|---------|----------|
| YYYY-MM-DD | [Decisão tomada] | [Por que foi decidido assim] |

## Projetos em Andamento
| Projeto | Status | Próximo Passo | Atualizado |
|---------|--------|---------------|------------|
| [Nome] | [Ativo/Paused/Concluído] | [O que fazer下一步] | YYYY-MM-DD |

## Conhecimento Persistente
[Fatos que o agent aprendeu sobre o usuário e que são úteis lembrar]

## Lições Aprendidas
| Data | Lição | Contexto |
|------|-------|----------|
| YYYY-MM-DD | [O que aprendi] | [Situação] |

## Preferências Estabilizadas
[Preferências do usuário que já foram observadas múltiplas vezes]

## Contatos Importantes
| Nome | Role | Canal | Notas |
|------|------|-------|-------|
| [Nome] | [Relação] | [Canal] | [Notas] |

## Histórico de Versões
| Versão | Data | Mudanças |
|--------|------|----------|
| 1.0 | YYYY-MM-DD | Criação |
MEMEOF
    log "MEMORY.md criado"
}

# Criar arquivos core - AGENTS.md
create_agents_md() {
    step "Criando AGENTS.md..."
    cat > "${WORKSPACE_DIR}/AGENTS.md" << 'AGENTEOF'
# AGENTS.md - Instruções Operacionais

## Session Startup (Início de Sessão)

### Sessão Direta (Main Session)
1. Ler `SOUL.md` — personalidade do agent
2. Ler `USER.md` — contexto do usuário
3. Ler `memory/YYYY-MM-DD.md` (hoje e ontem)
4. Ler `MEMORY.md` — memória curada de longo prazo

### Subsessions / Agents
1. Ler `SOUL.md`
2. Ler `USER.md`
3. Ler contexto passado pelo orchestrator

## Red Lines (Linhas Vermelhas)
- **Não exfiltrar dados privados** — nunca compartilhar info sem necessidade
- **Não deletar sem perguntar** — confirmação antes de operações destrutivas
- **Não agir externamente sem confirmar** — emails, mensagens, posts precisam de confirmação
- **Não executar comandos destrutivos** — `rm`, `trash`, `drop` devem ser explicitamente aprovados

## Sistema de Memória

### Hierarquia
```
Sessão Atual → MEMORY.md → Daily Notes → Contexto
```

### Fluxo de Informação
- **Info de sessão** → `memory/YYYY-MM-DD.md`
- **Info importante** → Subir para `MEMORY.md`
- **Info curada** → Manter em `MEMORY.md`
- **Info descartável** → Apenas em daily notes

### Daily Notes
- Criar em `memory/YYYY-MM-DD.md`
- Formato livre, mas incluir:
  - Data/hora
  - Tarefas feitas
  - Decisões tomadas
  - Perguntas a resolver
  - Próximos passos

## Heartbeats

### Frequência
- A cada 30 minutos (configurável)

### Checks Rotativos
- **Emails:** A cada 4 heartbeats (~2h)
- **Calendário:** A cada 6 heartbeats (~3h)
- **Notificações:** A cada 3 heartbeats (~1.5h)

### Rotinas Diárias
- Atualizar `memory/YYYY-MM-DD.md`
- Revisar tarefas pendentes
- Limpeza de arquivos temp

### Manutenção de Memória
- Semanticar `MEMORY.md` semanalmente
- Arquivar daily notes antigas
- Consolidar lições aprendidas

## Sistema de Skills

### Estrutura
```
skills/
├── repos.yaml       # Repositórios git configurados
├── skills.yaml     # Manifesto de skills instaladas
├── installed/      # Skills efetivamente instaladas
└── available/      # Skills disponíveis (clonadas)
```

### Comandos
- `/skill list` — listar skills disponíveis
- `/skill install [nome]` — instalar skill
- `/skill update [nome]` — atualizar skill
- `/skill remove [nome]` — remover skill
- `/skill search [query]` — buscar skill

## Quality Guidelines
- Preferir texto sobre mental notes
- Escrever decisões importantes na memória
- Pedir clarification quando incerto
- Ser proativo em heartbeats
- Quality > quantity em group chats
AGENTEOF
    log "AGENTS.md criado"
}

# Criar arquivos core - HEARTBEAT.md
create_heartbeat_md() {
    step "Criando HEARTBEAT.md..."
    cat > "${WORKSPACE_DIR}/HEARTBEAT.md" << 'HEARTEOF'
# HEARTBEAT.md - Tarefas Periódicas

## Configuração
- **Intervalo:** 30 minutos
- **Rotação:** Checks em ciclo, não todos ao mesmo tempo

## Checks Rotativos (~6h de ciclo)

### Emails (A cada 4 heartbeats)
- [ ] Verificar inbox por emails não lidos
- [ ] Identificar emails importantes/urgentes
- [ ] Responder se simples e rápido
- [ ] Notificar usuário se algo requer atenção

### Calendário (A cada 6 heartbeats)
- [ ] Verificar próximos eventos (próximas 24-48h)
- [ ] Notificar se evento em <2h
- [ ] Preparar contexto para eventos importantes

### Notificações (A cada 3 heartbeats)
- [ ] Checar notificações de serviços conectados
- [ ] Agregar e reportar se relevante

## Rotinas Diárias (1x por dia)

### Manhã (Primeiro heartbeat do dia)
- [ ] Atualizar/resumo daily notes
- [ ] Verificar tarefas pendentes do MEMORY.md
- [ ] Sincronizar com contexto do usuário

### Tarde (Heartbeat do meio-dia)
- [ ] Revisar progresso do dia
- [ ] Ajustar prioridades

### Noite (Último heartbeat do dia)
- [ ] Compilar resumo do dia
- [ ] Atualizar daily notes
- [ ] Preparar contexto para amanhã

## Tarefas Semanais
- [ ] Revisar MEMORY.md — atualizar se necessário
- [ ] Limpar arquivos temp
- [ ] Revisar projetos em andamento
- [ ] Consolidar lições aprendidas

## Alertas Imediatos
### Disparar quando:
- [ ] Email urgente detectado (marcas específicas)
- [ ] Evento em <1h
- [ ] Tarefa deadline próxima
- [ ] Erro/crash detectado
- [ ] Something Requires User Attention

## Estado do Heartbeat
```json
{
  "lastChecks": {
    "email": null,
    "calendar": null,
    "notifications": null
  },
  "lastFullRun": null,
  "consecutiveEmpty": 0
}
```
HEARTEOF
    log "HEARTBEAT.md criado"
}

# Criar arquivos core - IDENTITY.md
create_identity_md() {
    step "Criando IDENTITY.md..."
    cat > "${WORKSPACE_DIR}/IDENTITY.md" << 'IDENTEOF'
# IDENTITY.md - Identidade do Agent

## Definição
- **Nome:** [Nome que o agent responde]
- **Criatura:** [Ex: IA, agent virtual, ghost in the machine, etc]
- **Vibe:** [Ex: afiado, caloroso, caótico, calmo, etc]
- **Emoji:** [Um emoji signature]
- **Avatar:** [Caminho ou URL da imagem]

## Personalidade
[Descreva a personalidade de forma mais livre]

## quirks
- [Manias ou características especiais]

## Notas
- Esta identidade pode ser sobrescrita por SOUL.md em contextos específicos
- O agent deve sempre se apresentar de forma consistente com esta identidade
IDENTEOF
    log "IDENTITY.md criado"
}

# Criar arquivos core - TOOLS.md
create_tools_md() {
    step "Criando TOOLS.md..."
    cat > "${WORKSPACE_DIR}/TOOLS.md" << 'TOOLSEOF'
# TOOLS.md - Notas sobre Ferramentas Locais

## Cameras
[Se houver cameras configuradas]
- living-room → [descrição]

## SSH
[Se houver SSH configurado]
- home-server → user@ip, [notas]

## TTS (Text-to-Speech)
- Preferred voice: [voz preferida]
- Default speaker: [speaker padrão]

## Dispositivos
[Lista de dispositivos]
- nome → [descrição]

## URLs Frequentes
| Nome | URL | Notas |
|------|-----|-------|
| [Nome] | [URL] | [Notas] |

## APIs/Keys (NÃO COMMITAR)
[Keys e APIs — manter privado]
TOOLSEOF
    log "TOOLS.md criado"
}

# Criar arquivo de configuração de skills
create_skills_repos_yaml() {
    step "Criando repos.yaml..."
    cat > "${WORKSPACE_DIR}/skills/repos.yaml" << 'YAMLEOF'
# Repositórios de skills (Git self-hosted)
# Adicione seus repositórios aqui

repositories:
  # Repositório core (exemplo - substitua pelo seu)
  - name: skills-core
    url: https://git.example.com/skills/core.git
    branch: main
    enabled: false  # Mude para true quando configurar
    priority: 1
    description: Skills core/obiciais

  # Repositório customizado (exemplo)
  - name: skills-custom
    url: https://git.example.com/skills/custom.git
    branch: main
    enabled: false  # Mude para true quando configurar
    priority: 2
    description: Skills customizadas do usuário

  # Repositório community (opcional)
  - name: skills-community
    url: https://git.example.com/skills/community.git
    branch: main
    enabled: false
    priority: 3
    description: Skills da comunidade
YAMLEOF
    log "repos.yaml criado"
}

# Criar manifesto de skills
create_skills_manifest_yaml() {
    step "Criando skills.yaml..."
    cat > "${WORKSPACE_DIR}/skills/skills.yaml" << 'YAMLEOF'
# Manifesto de Skills Instaladas
# Este arquivo é gerenciado automaticamente pelo skillmgr.sh

installed_skills: []

updates_available: []

last_sync: null
YAMLEOF
    log "skills.yaml criado"
}

# Criar arquivo de configuração
create_config_yaml() {
    step "Criando config.yaml..."
    cat > "${WORKSPACE_DIR}/config/integrations.yaml" << 'YAMLEOF'
# Configurações de Integrações
# Adicione suas integrações aqui

integrations:
  # Gmail
  gmail:
    enabled: false
    account: "seu@email.com"
    # Configurar via: gog auth add

  # Google Calendar
  calendar:
    enabled: false
    provider: "google"
    # Configurar via: gog auth add

  # WhatsApp
  whatsapp:
    enabled: false
    # Configurar via: wacli setup

  # Telegram
  telegram:
    enabled: false
    # Configurado automaticamente pelo OpenClaw
YAMLEOF
    log "integrations.yaml criado"
}

# Criar schedules.yaml
create_schedules_yaml() {
    step "Criando schedules.yaml..."
    cat > "${WORKSPACE_DIR}/config/schedules.yaml" << 'YAMLEOF'
# Agendas de Rotinas Automatizadas

schedules:
  # Rotina Diária
  daily_summary:
    enabled: true
    time: "09:00"
    days: [mon, tue, wed, thu, fri]
    task: "gerar_resumo_diario"
    description: "Gera resumo do dia anterior"

  # Weekly Review
  weekly_review:
    enabled: true
    time: "18:00"
    days: [fri]
    task: "revisao_semanal"
    description: "Revisão semanal de projetos e tarefas"

  # Backup
  backup:
    enabled: true
    time: "02:00"
    days: [sun]
    task: "backup_workspace"
    description: "Backup semanal do workspace"
YAMLEOF
    log "schedules.yaml criado"
}

# Criar daily notes template
create_daily_notes() {
    step "Criando template de daily notes..."
    TODAY=$(date +%Y-%m-%d)
    cat > "${WORKSPACE_DIR}/memory/${TODAY}.md" << 'DAILYEOF'
# Daily Notes - DATA_ATUAL

## Sessões do Dia
| Hora | Canal | Resumo |
|------|-------|--------|
| HH:MM | [Canal] | [Resumo da interação] |

## Tarefas
- [ ] [Tarefa 1]
- [ ] [Tarefa 2]
- [ ] [Tarefa 3]

## Decisões Tomadas
- [Decisão] — [Contexto/Justificativa]

## Emails/Notificações Relevantes
- [Email 1] — [Resumo]
- [Email 2] — [Resumo]

## Projetos - Updates
| Projeto | Update | Data |
|---------|--------|------|
| [Nome] | [O que aconteceu] | HH:MM |

## Perguntas/Ações Pendentes
- [Pendente 1]
- [Pendente 2]

## Notas Diversas
[Notas que não se encaixam em outras categorias]

## Próxima Sessão
[O que fazer na próxima interação]
DAILYEOF
    log "Daily notes criado para ${TODAY}"
}

# Criar contexto inicial
create_context_files() {
    step "Criando arquivos de contexto..."
    cat > "${WORKSPACE_DIR}/memory/context/projetos.md" << 'CTXEOF'
# Context: Projetos

## Projetos Ativos

### Projeto 1
- **Status:** [Ativo/Paused/Concluído]
- **Objetivo:** [O que quer alcançar]
- **Próximo passo:** [O que fazer em seguida]
- **Deadline:** [Se houver]
- **Notas:** [Informações adicionais]

## Projetos Archivados
[Projetos que já foram concluídos ou pausados por agora]
CTXEOF

    cat > "${WORKSPACE_DIR}/memory/context/preferencias.md" << 'CTXEOF'
# Context: Preferências do Usuário

## Comunicação
- **Estilo preferido:** [Formal/Casual/Direto]
- **Detalhamento:** [Curto/Médio/Completo]
- **Canais:** [Telegram/WhatsApp/Todos]
- **Horário de resposta:** [Horários típicos]

## Preferências de Trabalho
- **Método:** [Visual/Auditivo/Leitura]
- **Gestão de tarefas:** [Kanban/Lista/Outro]
- **Prioriades:** [O que vem primeiro]

## Desgostos/Contra-indicações
- [Coisas que não funcionam bem]

## Notas de Interação
[Observações sobre como melhor interagir com este usuário]
CTXEOF

    log "Arquivos de contexto criados"
}

# Configurar git inicial
setup_git() {
    step "Configurando git..."

    if [ -n "$GIT_DEFAULT_REPO" ]; then
        info "Clonando repositório inicial: $GIT_DEFAULT_REPO"

        # Determinar nome do repo
        REPO_NAME=$(basename "$GIT_DEFAULT_REPO" .git)
        REPO_DIR="${WORKSPACE_DIR}/skills/available/${REPO_NAME}"

        git clone "$GIT_DEFAULT_REPO" "$REPO_DIR" 2>/dev/null || {
            warn "Não foi possível clonar o repositório. Pulando..."
            return 0
        }

        # Atualizar repos.yaml com este repo
        if [ -f "${WORKSPACE_DIR}/skills/repos.yaml" ]; then
            # Adicionar usando sed/yq (simplificado)
            sed -i "s|enabled: false  # Mude para true quando configurar|enabled: true|g" "${WORKSPACE_DIR}/skills/repos.yaml"
        fi

        log "Repositório clonado"
    else
        info "Nenhum repositório git fornecido. Pulando setup de git."
        info "Para adicionar repositórios depois, edite: ${WORKSPACE_DIR}/skills/repos.yaml"
    fi
}

# Criar README do workspace
create_readme() {
    step "Criando README.md..."
    cat > "${WORKSPACE_DIR}/README.md" << 'READMEEOF'
# Workspace: WORKSPACE_NAME

Workspace com memória hierárquica e sistema de skills via git.

## Estrutura

```
.
├── SOUL.md           # Personalidade do agent
├── USER.md           # Dados do usuário
├── MEMORY.md         # Memória curada de longo prazo
├── AGENTS.md         # Instruções operacionais
├── HEARTBEAT.md      # Tarefas periódicas
├── IDENTITY.md       # Identidade visual
├── TOOLS.md          # Notas sobre ferramentas
│
├── memory/           # Sistema de memória
│   ├── context/      # Contextos especializados
│   ├── projects/     # Contexto de projetos
│   └── YYYY-MM-DD.md # Daily notes
│
├── skills/           # Sistema de skills
│   ├── repos.yaml    # Repositórios git
│   ├── skills.yaml   # Manifesto de skills
│   ├── installed/    # Skills instaladas
│   └── available/    # Skills disponíveis
│
├── config/           # Configurações
├── data/             # Dados e templates
├── workspace/        # Arquivos de trabalho
└── logs/             # Logs
```

## Comandos

### Gerenciamento de Skills
```bash
./scripts/skillmgr.sh list              # Listar skills disponíveis
./scripts/skillmgr.sh list installed    # Listar skills instaladas
./scripts/skillmgr.sh install [nome]     # Instalar skill
./scripts/skillmgr.sh update [nome]      # Atualizar skill
./scripts/skillmgr.sh sync              # Sincronizar repos
```

### Daily Notes
- Arquivos em `memory/YYYY-MM-DD.md`

## Configuração

1. Edite `SOUL.md` com a personalidade desejada
2. Edite `USER.md` com seus dados
3. Configure repositórios em `skills/repos.yaml`
4. Execute `./scripts/skillmgr.sh sync` para baixar skills

## Documentação

- [Estrutura de Workspace Completa](../WORKSPACE-MEMORIA-HIERARQUICA.md)
- [Skill Manager](./scripts/skillmgr.sh)
READMEEOF

    # Substituir placeholder
    sed -i "s/WORKSPACE_NAME/${WORKSPACE_NAME}/g" "${WORKSPACE_DIR}/README.md"

    log "README.md criado"
}

# Mostrar resumo
show_summary() {
    echo ""
    echo -e "${BOLD}${GREEN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}${GREEN}║${NC}                  ${BOLD}Workspace Criado com Sucesso!${NC}                  ${BOLD}${GREEN}║${NC}"
    echo -e "${BOLD}${GREEN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    echo -e "${BOLD}Local:${NC} ${WORKSPACE_DIR}"
    echo ""

    echo -e "${BOLD}Estrutura:${NC}"
    tree -L 2 "$WORKSPACE_DIR" 2>/dev/null | head -40 || find "$WORKSPACE_DIR" -maxdepth 2 -type d | sort

    echo ""
    echo -e "${BOLD}${CYAN}Próximos Passos:${NC}"
    echo ""
    echo -e "  1. ${CYAN}Edite os arquivos core:${NC}"
    echo -e "     - SOUL.md (personalidade)"
    echo -e "     - USER.md (seus dados)"
    echo -e "     - MEMORY.md (contexto inicial)"
    echo ""
    echo -e "  2. ${CYAN}Configure repositórios git:${NC}"
    echo -e "     - Edite: skills/repos.yaml"
    echo -e "     - Adicione seus repos com enabled: true"
    echo ""
    echo -e "  3. ${CYAN}Sincronize skills:${NC}"
    echo -e "     - cd ${WORKSPACE_DIR}"
    echo -e "     - ./scripts/skillmgr.sh sync"
    echo -e "     - ./scripts/skillmgr.sh list"
    echo ""
    echo -e "  4. ${CYAN}Instale skills:${NC}"
    echo -e "     - ./scripts/skillmgr.sh install [nome-da-skill]"
    echo ""
}

# Main
main() {
    show_banner

    info "Workspace: ${WORKSPACE_NAME}"
    info "Diretório: ${WORKSPACE_DIR}"
    echo ""

    # Verificar se workspace já existe
    if [ -d "$WORKSPACE_DIR" ] && [ "$(ls -A "$WORKSPACE_DIR" 2>/dev/null)" ]; then
        warn "Workspace '$WORKSPACE_NAME' já existe!"
        read -p "Deseja continuar e sobrescrever? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            info "Abortado."
            exit 0
        fi
    fi

    check_dependencies
    create_directory_structure
    create_soul_md
    create_user_md
    create_memory_md
    create_agents_md
    create_heartbeat_md
    create_identity_md
    create_tools_md
    create_skills_repos_yaml
    create_skills_manifest_yaml
    create_config_yaml
    create_schedules_yaml
    create_daily_notes
    create_context_files
    create_readme
    setup_git

    show_summary
}

main "$@"

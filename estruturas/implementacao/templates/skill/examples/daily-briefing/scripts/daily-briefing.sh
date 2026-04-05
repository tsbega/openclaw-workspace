#!/bin/bash
#==============================================================================
# daily-briefing.sh - Script de briefing matinal
#==============================================================================
# Este script é executado pela skill daily-briefing
# Uso: ./daily-briefing.sh [opções]
#
# Opções:
#   --format [short|normal|detailed]  Formato do output
#   --today                            Apenas hoje
#   --no-email                         Não incluir emails
#   --no-calendar                      Não incluir eventos
#   --no-tasks                         Não incluir tarefas
#   --no-weather                       Não incluir clima
#==============================================================================

set -e

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# Configurações
FORMAT="normal"
INCLUDE_EMAIL=true
INCLUDE_CALENDAR=true
INCLUDE_TASKS=true
INCLUDE_WEATHER=true

# Data
TODAY=$(date +"%Y-%m-%d")
DATE_FORMATTED=$(date +"%A, %d de %B de %Y")
DATE_SHORT=$(date +"%d/%m")

# Pastas
WORKSPACE_DIR="${WORKSPACE_DIR:-$HOME/.openclaw/workspace-default}"
CONFIG_DIR="$WORKSPACE_DIR/config"
DATA_DIR="$WORKSPACE_DIR/data/daily-briefing"
MEMORY_DIR="$WORKSPACE_DIR/memory"

# Arquivos
CONFIG_FILE="$CONFIG_DIR/daily-briefing.yaml"
MEMORY_FILE="$WORKSPACE_DIR/MEMORY.md"
LAST_RUN_FILE="$DATA_DIR/last-run.json"

# Parse argumentos
while [[ $# -gt 0 ]]; do
    case $1 in
        --format)
            FORMAT="$2"
            shift 2
            ;;
        --today)
            TODAY="$2"
            shift 2
            ;;
        --no-email)
            INCLUDE_EMAIL=false
            shift
            ;;
        --no-calendar)
            INCLUDE_CALENDAR=false
            shift
            ;;
        --no-tasks)
            INCLUDE_TASKS=false
            shift
            ;;
        --no-weather)
            INCLUDE_WEATHER=false
            shift
            ;;
        --help|-h)
            echo "Uso: $0 [opções]"
            echo "Opções:"
            echo "  --format [short|normal|detailed]"
            echo "  --today [YYYY-MM-DD]"
            echo "  --no-email"
            echo "  --no-calendar"
            echo "  --no-tasks"
            echo "  --no-weather"
            exit 0
            ;;
        *)
            shift
            ;;
    esac
done

# Funções de output
header() {
    local title="$1"
    echo ""
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BOLD} $title${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

section() {
    local icon="$1"
    local title="$2"
    echo ""
    echo -e "${BOLD}$icon $title${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

# Header principal
main_header() {
    echo ""
    echo -e "${BOLD}${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BOLD}  📅 BOM DIA! ${DATE_FORMATTED}${NC}"
    echo -e "${BOLD}${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

short_header() {
    echo -e "${BOLD}📅 ${DATE_SHORT} - Bom dia!${NC}"
}

# Verificar dependências
check_deps() {
    local missing=0

    if ! command -v gog &>/dev/null; then
        echo -e "${YELLOW}[WARN]${NC} gog não encontrado. Emails e calendário não disponíveis."
        INCLUDE_EMAIL=false
        INCLUDE_CALENDAR=false
    fi

    return 0
}

# Carregar config
load_config() {
    if [ -f "$CONFIG_FILE" ]; then
        # Parse simples de YAML (apenas valores básicos)
        if grep -q "include_email:" "$CONFIG_FILE"; then
            local val=$(grep "include_email:" "$CONFIG_FILE" | head -1 | cut -d: -f2 | tr -d ' ')
            [ "$val" = "false" ] && INCLUDE_EMAIL=false
        fi
        if grep -q "include_calendar:" "$CONFIG_FILE"; then
            local val=$(grep "include_calendar:" "$CONFIG_FILE" | head -1 | cut -d: -f2 | tr -d ' ')
            [ "$val" = "false" ] && INCLUDE_CALENDAR=false
        fi
        if grep -q "include_tasks:" "$CONFIG_FILE"; then
            local val=$(grep "include_tasks:" "$CONFIG_FILE" | head -1 | cut -d: -f2 | tr -d ' ')
            [ "$val" = "false" ] && INCLUDE_TASKS=false
        fi
        if grep -q "include_weather:" "$CONFIG_FILE"; then
            local val=$(grep "include_weather:" "$CONFIG_FILE" | head -1 | cut -d: -f2 | tr -d ' ')
            [ "$val" = "false" ] && INCLUDE_WEATHER=false
        fi
    fi
}

# Buscar emails importantes
get_emails() {
    if ! $INCLUDE_EMAIL; then
        return 0
    fi

    section "📧" "EMAILS IMPORTANTES"

    # Buscar emails não lidos das últimas 24h
    local emails=$(gog gmail search "is:unread newer_than:1d" --max 10 --account me 2>/dev/null || echo "")

    if [ -z "$emails" ] || [ "$emails" = "[]" ]; then
        echo -e "  ${YELLOW}Nenhum email importante${NC}"
        return 0
    fi

    # Parse simples (formato JSON do gog)
    local count=0
    echo "$emails" | grep -o '"subject":"[^"]*"' | head -5 | while read line; do
        local subject="${line#*:}"
        subject="${subject//\"/}"
        ((count++))
        echo -e "  ${count}. $subject"
    done

    echo -e "  ${BLUE}(Mostrando últimos emails não lidos)${NC}"
}

# Buscar eventos do calendário
get_calendar() {
    if ! $INCLUDE_CALENDAR; then
        return 0
    fi

    section "📆" "PRÓXIMOS EVENTOS"

    # Buscar eventos de hoje
    local events=$(gog calendar events primary --from "${TODAY}T00:00:00" --to "${TODATE}T23:59:59" 2>/dev/null || echo "")

    if [ -z "$events" ] || [ "$events" = "[]" ]; then
        echo -e "  ${YELLOW}Nenhum evento hoje${NC}"
        return 0
    fi

    # Parse simples
    local count=0
    echo "$events" | grep -o '"summary":"[^"]*"' | head -5 | while read line; do
        local summary="${line#*:}"
        summary="${summary//\"/}"
        ((count++))
        echo -e "  • $summary"
    done
}

# Buscar tarefas pendentes
get_tasks() {
    if ! $INCLUDE_TASKS; then
        return 0
    fi

    section "📋" "TAREFAS PENDENTES"

    if [ ! -f "$MEMORY_FILE" ]; then
        echo -e "  ${YELLOW}MEMORY.md não encontrado${NC}"
        return 0
    fi

    # Extrair tarefas do MEMORY.md
    local tasks=$(grep -A50 "## Projetos em Andamento" "$MEMORY_FILE" 2>/dev/null | grep -E "^\s*-\s*\[" | head -5 || echo "")

    if [ -z "$tasks" ]; then
        echo -e "  ${YELLOW}Nenhuma tarefa pendente${NC}"
        return 0
    fi

    echo "$tasks" | while read task; do
        echo -e "  • $task"
    done
}

# Buscar clima
get_weather() {
    if ! $INCLUDE_WEATHER; then
        return 0
    fi

    section "☀️" "CLIMA"

    # Usar wttr.in
    local weather=$(curl -s "wttr.in/São_Paulo?format=%c+%t+%f" 2>/dev/null || echo "Não disponível")

    if [ -z "$weather" ]; then
        echo -e "  ${YELLOW}Clima não disponível${NC}"
        return 0
    fi

    echo -e "  🌤️ $weather"
}

# Atualizar last run
update_last_run() {
    mkdir -p "$DATA_DIR"
    echo "{\"last_run\": \"$(date -Iseconds)\", \"format\": \"$FORMAT\"}" > "$LAST_RUN_FILE"
}

# Main
main() {
    # Criar diretório de dados
    mkdir -p "$DATA_DIR"

    # Carregar config
    load_config

    # Verificar dependências
    check_deps

    # Output baseado no formato
    if [ "$FORMAT" = "short" ]; then
        short_header
        echo -e "📧 $(gog gmail search "is:unread newer_than:1d" --max 3 --account me 2>/dev/null | grep -c "subject" || echo "0") emails"
        echo -e "📆 $(gog calendar events primary --from "${TODAY}T00:00:00" --to "${TODAY}T23:59:59" 2>/dev/null | grep -c "summary" || echo "0") eventos"
        echo -e "📋 tarefas pendentes"
        if $INCLUDE_WEATHER; then
            echo -e "☀️ $(curl -s "wttr.in/São_Paulo?format=%t" 2>/dev/null || echo "N/A")"
        fi
    else
        main_header
        $INCLUDE_EMAIL && get_emails
        $INCLUDE_CALENDAR && get_calendar
        $INCLUDE_TASKS && get_tasks
        $INCLUDE_WEATHER && get_weather

        echo ""
        echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${BLUE}⏰ Briefing gerado em $(date +%H:%M)${NC}"
        echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    fi

    # Atualizar last run
    update_last_run
}

main

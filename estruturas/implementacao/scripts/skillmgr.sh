#!/bin/bash
#==============================================================================
# skillmgr.sh - Gerenciador de Skills via Git para OpenClaw
#==============================================================================
# Gerencia skills instaladas a partir de repositórios git self-hosted
#
# Uso: ./skillmgr.sh [comando] [argumentos]
#
# Comandos:
#   init                - Inicializar estrutura de skills
#   sync                - Sincronizar todos os repositórios
#   list                - Listar skills disponíveis
#   list installed      - Listar skills instaladas
#   search [query]      - Buscar skills
#   install [nome]      - Instalar uma skill
#   update [nome]       - Atualizar uma skill
#   update all          - Atualizar todas as skills
#   remove [nome]       - Remover uma skill
#   info [nome]         - Mostrar detalhes de uma skill
#   repo add [name] [url] [branch] - Adicionar repositório
#   repo list           - Listar repositórios
#   repo remove [name]  - Remover repositório
#   create [nome]       - Criar nova skill (template)
#   help                - Mostrar esta ajuda
#==============================================================================

set -e

#----------------------------------------------------------------------
# CONFIGURAÇÃO
#----------------------------------------------------------------------

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Diretórios
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="${WORKSPACE_DIR:-$HOME/.openclaw/workspace-default}"
SKILLS_DIR="${WORKSPACE_DIR}/skills"
INSTALLED_DIR="${SKILLS_DIR}/installed"
AVAILABLE_DIR="${SKILLS_DIR}/available"
TEMPLATES_DIR="${SKILLS_DIR_DIR}/templates"

# Arquivos
REPOS_YAML="${SKILLS_DIR}/repos.yaml"
MANIFEST_YAML="${SKILLS_DIR}/skills.yaml"
MANIFEST_LOCK="${SKILLS_DIR}/skills.lock"

# Defaults
DEFAULT_BRANCH="main"
DEFAULT_PRIORITY=99

#----------------------------------------------------------------------
# FUNÇÕES DE LOG
#----------------------------------------------------------------------

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_step() { echo -e "${CYAN}[→]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }

#----------------------------------------------------------------------
# FUNÇÕES UTILITÁRIAS
#----------------------------------------------------------------------

# Verificar se arquivo YAML existe
yaml_exists() {
    [ -f "$1" ]
}

# Parse YAML simples (obter valor de chave)
yaml_get() {
    local file="$1"
    local key="$2"
    grep -oP "(?<=${key}: ).*" "$file" 2>/dev/null | head -1 || true
}

# Parse YAML array (obter todos os valores de uma chave)
yaml_get_all() {
    local file="$1"
    local key="$2"
    grep -oP "(?<=${key}: ).*" "$file" 2>/dev/null || true
}

# Parse YAML multilinha (blocos)
yaml_get_block() {
    local file="$1"
    local key="$2"
    awk -v key="$key" '
        $0 ~ "^" key ":" { found=1; sub(/^[^:]+: */, ""); printf "%s", $0; next }
        found && /^[[:space:]]/{ printf "%s", $0; next }
        found { exit }
    ' "$file" 2>/dev/null || true
}

# Backup de arquivo
backup_file() {
    local file="$1"
    if [ -f "$file" ]; then
        cp "$file" "${file}.bak.$(date +%s)"
        log_info "Backup criado: ${file}.bak"
    fi
}

# Obter data atual
now() {
    date +"%Y-%m-%d %H:%M:%S"
}

# Obter data ISO
today() {
    date +"%Y-%m-%d"
}

# Verificar dependências
check_deps() {
    local missing=0

    if ! command -v git &> /dev/null; then
        log_error "git não encontrado. Instale com: apt install git"
        missing=1
    fi

    return $missing
}

#----------------------------------------------------------------------
# INICIALIZAÇÃO
#----------------------------------------------------------------------

cmd_init() {
    log_step "Inicializando estrutura de skills..."

    # Criar diretórios
    mkdir -p "$INSTALLED_DIR" "$AVAILABLE_DIR"

    # Criar repos.yaml se não existir
    if [ ! -f "$REPOS_YAML" ]; then
        cat > "$REPOS_YAML" << 'YAMLEOF'
# Repositórios de Skills (Git self-hosted)
repositories: []
YAMLEOF
        log_success "repos.yaml criado"
    else
        log_info "repos.yaml já existe"
    fi

    # Criar skills.yaml se não existir
    if [ ! -f "$MANIFEST_YAML" ]; then
        cat > "$MANIFEST_YAML" << 'YAMLEOF'
# Manifesto de Skills Instaladas
installed_skills: []
updates_available: []
last_sync: null
YAMLEOF
        log_success "skills.yaml criado"
    else
        log_info "skills.yaml já existe"
    fi

    # Criar lock file
    touch "$MANIFEST_LOCK"

    log_success "Estrutura de skills inicializada"
}

#----------------------------------------------------------------------
# REPOSITORIES
#----------------------------------------------------------------------

# Listar repositórios configurados
cmd_repo_list() {
    log_step "Repositórios configurados:"
    echo ""

    if [ ! -f "$REPOS_YAML" ]; then
        log_warn "Nenhum repositório configurado"
        echo "Execute: $0 repo add [nome] [url] [branch]"
        return
    fi

    # Verificar se há repositórios
    if ! grep -q "name:" "$REPOS_YAML" 2>/dev/null; then
        log_warn "Nenhum repositório configurado"
        echo "Execute: $0 repo add [nome] [url] [branch]"
        return
    fi

    # Parse repositórios (formato simples)
    local in_repo=false
    local repo_name=""
    local repo_url=""
    local repo_branch=""
    local repo_enabled=""
    local repo_priority=""

    while IFS= read -r line || [ -n "$line" ]; do
        # Skip comments and empty lines
        [[ "$line" =~ ^[[:space:]]*# ]] && continue
        [[ -z "${line// }" ]] && continue

        if [[ "$line" =~ ^[[:space:]]*-[[:space:]]*name:[[:space:]]*(.+) ]]; then
            # Novo repo encontrado
            if $in_repo && [ -n "$repo_name" ]; then
                # Imprimir repo anterior
                local status_color="${GREEN}"
                [ "$repo_enabled" = "false" ] && status_color="${RED}"
                echo -e "  ${CYAN}${repo_name}${NC}"
                echo -e "    ${YELLOW}URL:${NC} ${repo_url}"
                echo -e "    ${YELLOW}Branch:${NC} ${repo_branch:-main}"
                echo -e "    ${YELLOW}Enabled:${NC} ${status_color}${repo_enabled:-true}${NC}"
                echo -e "    ${YELLOW}Priority:${NC} ${repo_priority:-99}"
                echo ""
            fi
            repo_name="${BASH_REMATCH[1]}"
            repo_url=""
            repo_branch=""
            repo_enabled=""
            repo_priority=""
            in_repo=true
        elif $in_repo; then
            if [[ "$line" =~ ^[[:space:]]*url:[[:space:]]*(.+) ]]; then
                repo_url="${BASH_REMATCH[1]}"
            elif [[ "$line" =~ ^[[:space:]]*branch:[[:space:]]*(.+) ]]; then
                repo_branch="${BASH_REMATCH[1]}"
            elif [[ "$line" =~ ^[[:space:]]*enabled:[[:space:]]*(.+) ]]; then
                repo_enabled="${BASH_REMATCH[1]}"
            elif [[ "$line" =~ ^[[:space:]]*priority:[[:space:]]*(.+) ]]; then
                repo_priority="${BASH_REMATCH[1]}"
            fi
        fi
    done < "$REPOS_YAML"

    # Imprimir último repo
    if $in_repo && [ -n "$repo_name" ]; then
        local status_color="${GREEN}"
        [ "$repo_enabled" = "false" ] && status_color="${RED}"
        echo -e "  ${CYAN}${repo_name}${NC}"
        echo -e "    ${YELLOW}URL:${NC} ${repo_url}"
        echo -e "    ${YELLOW}Branch:${NC} ${repo_branch:-main}"
        echo -e "    ${YELLOW}Enabled:${NC} ${status_color}${repo_enabled:-true}${NC}"
        echo -e "    ${YELLOW}Priority:${NC} ${repo_priority:-99}"
        echo ""
    fi
}

# Adicionar repositório
cmd_repo_add() {
    local name="$1"
    local url="$2"
    local branch="${3:-$DEFAULT_BRANCH}"

    if [ -z "$name" ] || [ -z "$url" ]; then
        log_error "Nome e URL são obrigatórios"
        echo "Uso: $0 repo add [nome] [url] [branch]"
        return 1
    fi

    # Validar URL
    if [[ ! "$url" =~ ^https?:// ]]; then
        log_error "URL inválida: $url"
        return 1
    fi

    # Verificar se repositório já existe
    if yaml_get "$REPOS_YAML" "$name" &>/dev/null; then
        log_error "Repositório '$name' já existe"
        return 1
    fi

    backup_file "$REPOS_YAML"

    # Adicionar ao YAML (formato simples)
    cat >> "$REPOS_YAML" << YAMLEOF

  - name: $name
    url: $url
    branch: $branch
    enabled: true
    priority: $DEFAULT_PRIORITY
    description: ""
    added_at: $(today)
YAMLEOF

    log_success "Repositório '$name' adicionado"

    # Opcional: clonar imediatamente
    echo ""
    read -p "Deseja clonar agora? (Y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        cmd_sync_single "$name"
    fi
}

# Remover repositório
cmd_repo_remove() {
    local name="$1"

    if [ -z "$name" ]; then
        log_error "Nome do repositório é obrigatório"
        echo "Uso: $0 repo remove [nome]"
        return 1
    fi

    if [ ! -f "$REPOS_YAML" ]; then
        log_error "Nenhum repositório configurado"
        return 1
    fi

    backup_file "$REPOS_YAML"

    # Remover bloco do repositório (simplificado)
    local in_repo=false
    local result=""

    while IFS= read -r line || [ -n "$line" ]; do
        [[ "$line" =~ ^[[:space:]]*-[[:space:]]*name:[[:space:]]*(.+) ]] && {
            local current_name="${BASH_REMATCH[1]}"
            if [ "$current_name" = "$name" ]; then
                in_repo=true
                continue
            fi
        }

        if $in_repo; then
            # Skip todas as linhas do repo atual
            [[ "$line" =~ ^[[:space:]]+-[[:space:]] ]] && continue
            [[ "$line" =~ ^[[:space:]]+[^#] ]] && [[ "$line" =~ :[[:space:]] ]] && continue
            [[ -z "${line// }" ]] && continue
            # Linha não é mais parte do repo
            in_repo=false
        fi

        result+="$line"$'\n'
    done < "$REPOS_YAML"

    echo "$result" > "$REPOS_YAML"

    # Remover do available também
    if [ -d "$AVAILABLE_DIR/$name" ]; then
        rm -rf "$AVAILABLE_DIR/$name"
        log_info "Diretório local removido: $AVAILABLE_DIR/$name"
    fi

    log_success "Repositório '$name' removido"
}

#----------------------------------------------------------------------
# SYNC
#----------------------------------------------------------------------

# Sincronizar um repositório específico
cmd_sync_single() {
    local repo_name="$1"

    local repo_url=""
    local repo_branch="$DEFAULT_BRANCH"
    local repo_enabled="true"

    # Parse do repositório
    if [ -f "$REPOS_YAML" ]; then
        local in_repo=false
        while IFS= read -r line || [ -n "$line" ]; do
            [[ "$line" =~ ^[[:space:]]*-[[:space:]]*name:[[:space:]]*(.+) ]] && {
                [ "${BASH_REMATCH[1]}" = "$repo_name" ] && in_repo=true || in_repo=false
            }
            $in_repo || continue
            [[ "$line" =~ ^[[:space:]]*url:[[:space:]]*(.+) ]] && repo_url="${BASH_REMATCH[1]}"
            [[ "$line" =~ ^[[:space:]]*branch:[[:space:]]*(.+) ]] && repo_branch="${BASH_REMATCH[1]}"
            [[ "$line" =~ ^[[:space:]]*enabled:[[:space:]]*(.+) ]] && repo_enabled="${BASH_REMATCH[1]}"
        done < "$REPOS_YAML"
    fi

    if [ "$repo_enabled" = "false" ]; then
        log_warn "Repositório '$repo_name' está desabilitado"
        return
    fi

    if [ -z "$repo_url" ]; then
        log_error "Repositório '$repo_name' não encontrado"
        return 1
    fi

    local repo_dir="$AVAILABLE_DIR/$repo_name"

    if [ -d "$repo_dir" ]; then
        log_step "Atualizando $repo_name..."
        if git -C "$repo_dir" pull --quiet 2>/dev/null; then
            log_success "$repo_name atualizado"
        else
            log_warn "Falha ao atualizar $repo_name (git pull)"
            # Tentar fetch
            if git -C "$repo_dir" fetch --quiet 2>/dev/null; then
                log_info "Fetch realizado, mas merge requer atenção manual"
            fi
        fi
    else
        log_step "Clonando $repo_name..."
        if git clone -b "$repo_branch" "$repo_url" "$repo_dir" 2>/dev/null; then
            log_success "$repo_name clonado"
        else
            log_error "Falha ao clonar $repo_name"
            log_info "Verifique: URL correta, conexão, e credenciais"
        fi
    fi
}

# Sincronizar todos os repositórios
cmd_sync() {
    log_step "Sincronizando repositórios..."
    echo ""

    if [ ! -f "$REPOS_YAML" ]; then
        log_error "repos.yaml não encontrado. Execute: $0 init"
        return 1
    fi

    # Verificar se há repositórios
    if ! grep -q "name:" "$REPOS_YAML" 2>/dev/null; then
        log_warn "Nenhum repositório configurado"
        echo "Adicione com: $0 repo add [nome] [url]"
        return
    fi

    local count=0
    local errors=0

    # Parse e sync cada repositório
    local in_repo=false
    local current_repo=""

    while IFS= read -r line || [ -n "$line" ]; do
        [[ "$line" =~ ^[[:space:]]*# ]] && continue
        [[ -z "${line// }" ]] && continue

        if [[ "$line" =~ ^[[:space:]]*-[[:space:]]*name:[[:space:]]*(.+) ]]; then
            if $in_repo && [ -n "$current_repo" ]; then
                # Sync repo anterior
                if cmd_sync_single "$current_repo"; then
                    ((count++))
                else
                    ((errors++))
                fi
            fi
            current_repo="${BASH_REMATCH[1]}"
            in_repo=true
        fi
    done < "$REPOS_YAML"

    # Sync último repo
    if $in_repo && [ -n "$current_repo" ]; then
        if cmd_sync_single "$current_repo"; then
            ((count++))
        else
            ((errors++))
        fi
    fi

    echo ""
    if [ $errors -eq 0 ]; then
        log_success "Sincronizados $count repositório(s)"
    else
        log_warn "Sincronizados $count, $errors erro(s)"
    fi

    # Atualizar last_sync
    sed -i "s|last_sync:.*|last_sync: $(now)|" "$MANIFEST_YAML" 2>/dev/null || true
}

#----------------------------------------------------------------------
# LIST
#----------------------------------------------------------------------

# Listar skills disponíveis
cmd_list() {
    log_step "Skills disponíveis:"
    echo ""

    local found=false
    local repo_name=""

    for repo_dir in "$AVAILABLE_DIR"/*/; do
        [ -d "$repo_dir" ] || continue
        repo_name=$(basename "$repo_dir")

        for skill_dir in "$repo_dir"/*/; do
            [ -d "$skill_dir" ] || continue
            local skill_name=$(basename "$skill_dir")
            local skill_path="$skill_dir/SKILL.md"

            if [ -f "$skill_path" ]; then
                found=true
                local desc=$(grep -m1 "^description:" "$skill_path" 2>/dev/null | sed 's/^description:[[:space:]]*//' || echo "Sem descrição")
                local version=$(grep -m1 "^version:" "$skill_path" 2>/dev/null | sed 's/^version:[[:space:]]*//' || echo "")

                # Verificar se está instalada
                local installed_marker=""
                if [ -d "$INSTALLED_DIR/$skill_name" ]; then
                    installed_marker=" ${GREEN}[installed]${NC}"
                fi

                echo -e "  ${CYAN}${skill_name}${NC}${version:+ v${version}}$installed_marker"
                echo -e "    ${YELLOW}Repo:${NC} $repo_name"
                echo -e "    ${desc}"
                echo ""
            fi
        done
    done

    if ! $found; then
        log_warn "Nenhuma skill encontrada"
        echo "Execute: $0 sync"
    fi
}

# Listar skills instaladas
cmd_list_installed() {
    log_step "Skills instaladas:"
    echo ""

    if [ ! -d "$INSTALLED_DIR" ] || [ -z "$(ls -A "$INSTALLED_DIR" 2>/dev/null)" ]; then
        log_warn "Nenhuma skill instalada"
        echo "Execute: $0 install [nome]"
        return
    fi

    for skill_dir in "$INSTALLED_DIR"/*/; do
        [ -d "$skill_dir" ] || continue
        local skill_name=$(basename "$skill_dir")
        local skill_path="$skill_dir/SKILL.md"

        local version=""
        local desc="Sem descrição"

        if [ -f "$skill_path" ]; then
            version=$(grep -m1 "^version:" "$skill_path" 2>/dev/null | sed 's/^version:[[:space:]]*//' || echo "")
            desc=$(grep -m1 "^description:" "$skill_path" 2>/dev/null | sed 's/^description:[[:space:]]*//' || echo "Sem descrição")
        fi

        echo -e "  ${GREEN}${skill_name}${NC}${version:+ v${version}}"
        echo -e "    ${desc}"
        echo ""
    done
}

#----------------------------------------------------------------------
# SEARCH
#----------------------------------------------------------------------

cmd_search() {
    local query="$1"

    if [ -z "$query" ]; then
        log_error "Query de busca é obrigatória"
        echo "Uso: $0 search [query]"
        return 1
    fi

    log_step "Buscando por '$query'..."
    echo ""

    local results=0

    for skill_dir in "$AVAILABLE_DIR"/*/*/; do
        [ -d "$skill_dir" ] || continue
        local skill_name=$(basename "$skill_dir")
        local skill_path="$skill_dir/SKILL.md"

        if [ -f "$skill_path" ]; then
            # Buscar no nome e descrição
            local content=$(cat "$skill_path" 2>/dev/null)

            if echo "$content" | grep -iq "$query"; then
                ((results++))
                local desc=$(grep -m1 "^description:" "$skill_path" 2>/dev/null | sed 's/^description:[[:space:]]*//' || echo "Sem descrição")
                local version=$(grep -m1 "^version:" "$skill_path" 2>/dev/null | sed 's/^version:[[:space:]]*//' || echo "")

                echo -e "  ${CYAN}${skill_name}${NC}${version:+ v${version}}"
                echo -e "    ${desc}"
                echo ""
            fi
        fi
    done

    if [ $results -eq 0 ]; then
        log_warn "Nenhuma skill encontrada para '$query'"
        echo "Execute: $0 sync"
    else
        log_success "$results skill(s) encontrada(s)"
    fi
}

#----------------------------------------------------------------------
# INFO
#----------------------------------------------------------------------

cmd_info() {
    local skill_name="$1"

    if [ -z "$skill_name" ]; then
        log_error "Nome da skill é obrigatório"
        echo "Uso: $0 info [nome]"
        return 1
    fi

    # Buscar skill
    local skill_path=""
    local repo_name=""

    for repo_dir in "$AVAILABLE_DIR"/*/; do
        [ -d "$repo_dir/$skill_name" ] || continue
        skill_path="$repo_dir/$skill_name/SKILL.md"
        repo_name=$(basename "$repo_dir")
        break
    done

    # Também procurar em installed
    if [ -z "$skill_path" ] && [ -d "$INSTALLED_DIR/$skill_name" ]; then
        skill_path="$INSTALLED_DIR/$skill_name/SKILL.md"
    fi

    if [ ! -f "$skill_path" ]; then
        log_error "Skill '$skill_name' não encontrada"
        return 1
    fi

    echo ""
    echo -e "${BOLD}${CYAN}Skill: $skill_name${NC}"
    echo -e "${YELLOW}Repo:${NC} ${repo_name:-installed}"
    echo ""

    # Parse e exibir SKILL.md
    local in_section=false
    local section_name=""

    while IFS= read -r line || [ -n "$line" ]; do
        # Headers
        if [[ "$line" =~ ^#\ +([^\ ]+) ]]; then
            echo ""
            echo -e "${BOLD}${BASH_REMATCH[1]}${NC}"
            continue
        fi

        # Frontmatter
        if [[ "$line" =~ ^---$ ]]; then
            $in_section && in_section=false || in_section=true
            continue
        fi
        $in_section && continue

        # Lists
        if [[ "$line" =~ ^[[:space:]]*[-*]\ +(.+) ]]; then
            echo "  • ${BASH_REMATCH[1]}"
            continue
        fi

        # Code blocks
        if [[ "$line" =~ ^\`\`\` ]]; then
            continue
        fi

        # Regular text
        [ -z "${line// }" ] && continue
        echo "  $line"

    done < "$skill_path"

    echo ""

    # Verificar se está instalada
    if [ -d "$INSTALLED_DIR/$skill_name" ]; then
        echo -e "${GREEN}[INSTALADA]${NC}"
    else
        echo -e "${YELLOW}[NÃO INSTALADA]${NC}"
        echo -e "Execute: ${CYAN}$0 install $skill_name${NC}"
    fi
}

#----------------------------------------------------------------------
# INSTALL
#----------------------------------------------------------------------

cmd_install() {
    local skill_name="$1"

    if [ -z "$skill_name" ]; then
        log_error "Nome da skill é obrigatório"
        echo "Uso: $0 install [nome]"
        return 1
    fi

    # Buscar skill
    local skill_source=""
    local skill_path=""

    for repo_dir in "$AVAILABLE_DIR"/*/; do
        [ -d "$repo_dir/$skill_name" ] || continue
        skill_source="$repo_dir"
        skill_path="$repo_dir/$skill_name"
        break
    done

    if [ ! -d "$skill_path" ]; then
        log_error "Skill '$skill_name' não encontrada"
        log_info "Execute: $0 sync"
        return 1
    fi

    if [ ! -f "$skill_path/SKILL.md" ]; then
        log_error "Skill '$skill_name' inválida (SKILL.md não encontrado)"
        return 1
    fi

    # Verificar se já está instalada
    if [ -d "$INSTALLED_DIR/$skill_name" ]; then
        log_warn "Skill '$skill_name' já está instalada"
        echo -n "Deseja reinstalar? (y/N): "
        read -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            return 0
        fi
        rm -rf "$INSTALLED_DIR/$skill_name"
    fi

    # Verificar dependências
    log_step "Verificando dependências..."
    local deps=$(grep -A20 "^requires:" "$skill_path/SKILL.md" 2>/dev/null | grep -m10 "skill:\|command:" || true)

    if [ -n "$deps" ]; then
        echo "$deps" | while IFS= read -r dep; do
            if [[ "$dep" =~ skill:\ ([^\ ]+) ]]; then
                local req_skill="${BASH_REMATCH[1]}"
                if [ ! -d "$INSTALLED_DIR/$req_skill" ]; then
                    log_warn "Dependência '$req_skill' não instalada"
                    echo -n "Instalar automaticamente? (Y/n): "
                    read -n 1 -r
                    echo
                    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
                        cmd_install "$req_skill"
                    fi
                fi
            elif [[ "$dep" =~ command:\ ([^\ ]+) ]]; then
                local req_cmd="${BASH_REMATCH[1]}"
                if ! command -v "$req_cmd" &>/dev/null; then
                    log_warn "Comando '$req_cmd' não encontrado"
                fi
            fi
        done
    fi

    # Instalar
    log_step "Instalando $skill_name..."

    mkdir -p "$INSTALLED_DIR/$skill_name"

    # Copiar arquivos
    cp -r "$skill_path"/. "$INSTALLED_DIR/$skill_name/"

    # Criar metadata de instalação
    local version=$(grep -m1 "^version:" "$skill_path/SKILL.md" 2>/dev/null | sed 's/^version:[[:space:]]*//' || echo "0.0.1")
    cat > "$INSTALLED_DIR/$skill_name/.skill-meta" << METAMEOF
name=$skill_name
version=$version
installed_at=$(today)
source=$(basename "$skill_source")
METAMEOF

    # Atualizar manifesto
    if [ -f "$MANIFEST_YAML" ]; then
        # Adicionar entrada (simplificado)
        local temp_manifest=$(mktemp)
        head -n 1 "$MANIFEST_YAML" > "$temp_manifest"
        cat >> "$temp_manifest" << MANIFESTEOF

  - name: $skill_name
    version: "$version"
    installed_at: "$(today)"
    status: active
    source: $(basename "$skill_source")
MANIFESTEOF
        mv "$temp_manifest" "$MANIFEST_YAML"
    fi

    log_success "$skill_name instalada!"

    # Instruções pós-instalação
    local install_script="$INSTALLED_DIR/$skill_name/scripts/install.sh"
    if [ -f "$install_script" ]; then
        echo ""
        log_info "Script de instalação encontrado"
        echo -n "Executar? (y/N): "
        read -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            chmod +x "$install_script"
            bash "$install_script"
        fi
    fi
}

#----------------------------------------------------------------------
# UPDATE
#----------------------------------------------------------------------

cmd_update() {
    local skill_name="$1"

    if [ -z "$skill_name" ]; then
        log_error "Nome da skill é obrigatório"
        echo "Uso: $0 update [nome]"
        return 1
    fi

    if [ ! -d "$INSTALLED_DIR/$skill_name" ]; then
        log_error "Skill '$skill_name' não está instalada"
        return 1
    fi

    # Encontrar source
    local source=""
    if [ -f "$INSTALLED_DIR/$skill_name/.skill-meta" ]; then
        source=$(grep "^source=" "$INSTALLED_DIR/$skill_name/.skill-meta" 2>/dev/null | cut -d= -f2 || true)
    fi

    if [ -z "$source" ]; then
        # Tentar encontrar no available
        for repo_dir in "$AVAILABLE_DIR"/*/; do
            [ -d "$repo_dir/$skill_name" ] && source=$(basename "$repo_dir") && break
        done
    fi

    if [ -z "$source" ]; then
        log_error "Não foi possível determinar source da skill"
        return 1
    fi

    # Sync do repositório
    log_step "Sincronizando repositório '$source'..."
    cmd_sync_single "$source"

    # Verificar se há atualização
    local current_version=""
    if [ -f "$INSTALLED_DIR/$skill_name/.skill-meta" ]; then
        current_version=$(grep "^version=" "$INSTALLED_DIR/$skill_name/.skill-meta" 2>/dev/null | cut -d= -f2 || true)
    fi

    local new_version=$(grep -m1 "^version:" "$AVAILABLE_DIR/$source/$skill_name/SKILL.md" 2>/dev/null | sed 's/^version:[[:space:]]*//' || echo "")

    if [ "$current_version" = "$new_version" ]; then
        log_info "Skill '$skill_name' já está na versão mais recente ($current_version)"
        return 0
    fi

    log_step "Atualizando $skill_name ($current_version → $new_version)..."

    # Backup da config local
    local config_backup=""
    if [ -f "$INSTALLED_DIR/$skill_name/config.yaml" ]; then
        config_backup=$(mktemp -d)
        cp "$INSTALLED_DIR/$skill_name/config.yaml" "$config_backup/"
    fi

    # Reinstalar
    rm -rf "$INSTALLED_DIR/$skill_name"
    mkdir -p "$INSTALLED_DIR/$skill_name"
    cp -r "$AVAILABLE_DIR/$source/$skill_name"/. "$INSTALLED_DIR/$skill_name/"

    # Restaurar config
    if [ -n "$config_backup" ] && [ -f "$config_backup/config.yaml" ]; then
        cp "$config_backup/config.yaml" "$INSTALLED_DIR/$skill_name/"
        rm -rf "$config_backup"
    fi

    # Atualizar metadata
    cat > "$INSTALLED_DIR/$skill_name/.skill-meta" << METAMEOF
name=$skill_name
version=$new_version
installed_at=$(today)
source=$source
updated_at=$(today)
METAMEOF

    log_success "$skill_name atualizada para v$new_version"
}

# Atualizar todas as skills
cmd_update_all() {
    log_step "Atualizando todas as skills..."
    echo ""

    # Sync todos os repos primeiro
    cmd_sync

    local count=0
    local errors=0

    for skill_dir in "$INSTALLED_DIR"/*/; do
        [ -d "$skill_dir" ] || continue
        local skill_name=$(basename "$skill_dir")

        if cmd_update "$skill_name"; then
            ((count++))
        else
            ((errors++))
        fi
    done

    echo ""
    if [ $errors -eq 0 ]; then
        log_success "Atualizadas $count skill(s)"
    else
        log_warn "Atualizadas $count, $errors erro(s)"
    fi
}

#----------------------------------------------------------------------
# REMOVE
#----------------------------------------------------------------------

cmd_remove() {
    local skill_name="$1"

    if [ -z "$skill_name" ]; then
        log_error "Nome da skill é obrigatório"
        echo "Uso: $0 remove [nome]"
        return 1
    fi

    if [ ! -d "$INSTALLED_DIR/$skill_name" ]; then
        log_error "Skill '$skill_name' não está instalada"
        return 1
    fi

    echo -n "Remover skill '$skill_name'? (y/N): "
    read -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        return 0
    fi

    # Executar script de uninstall se existir
    local uninstall_script="$INSTALLED_DIR/$skill_name/scripts/uninstall.sh"
    if [ -f "$uninstall_script" ]; then
        log_info "Executando script de desinstalação..."
        chmod +x "$uninstall_script"
        bash "$uninstall_script"
    fi

    # Remover
    rm -rf "$INSTALLED_DIR/$skill_name"
    log_success "$skill_name removida"

    # Atualizar manifesto (simplificado)
    if [ -f "$MANIFEST_YAML" ]; then
        local temp_manifest=$(mktemp)
        grep -v "name: $skill_name" "$MANIFEST_YAML" > "$temp_manifest" || true
        mv "$temp_manifest" "$MANIFEST_YAML"
    fi
}

#----------------------------------------------------------------------
# CREATE
#----------------------------------------------------------------------

cmd_create() {
    local skill_name="$1"

    if [ -z "$skill_name" ]; then
        log_error "Nome da skill é obrigatório"
        echo "Uso: $0 create [nome]"
        return 1
    fi

    # Validar nome (apenas alphanumeric e hifens)
    if [[ ! "$skill_name" =~ ^[a-zA-Z0-9][a-zA-Z0-9-]*$ ]]; then
        log_error "Nome inválido. Use apenas letras, números e hifens."
        return 1
    fi

    local skill_dir="$INSTALLED_DIR/$skill_name"

    if [ -d "$skill_dir" ]; then
        log_error "Skill '$skill_name' já existe"
        return 1
    fi

    log_step "Criando skill '$skill_name'..."
    echo ""

    # Criar estrutura
    mkdir -p "$skill_dir"/{scripts,references/{templates,docs}}

    # SKILL.md template
    cat > "$skill_dir/SKILL.md" << SKILLEOF
---
name: ${skill_name}
version: "0.1.0"
description: [Descrição da skill]
author: $(whoami)
repository: ""
tags: [custom]
requires:
  - command: curl
    description: HTTP client
platform: linux
---

# ${skill_name}

## Descrição
[Descreva o que esta skill faz]

## Pré-requisitos
[Liste pré-requisitos, se houver]

## Instalação
Automática via skillmgr.sh

## Uso

### Comando Principal
\`\`\`bash
[exemplo de uso]
\`\`\`

### Exemplos

#### Exemplo 1
\`\`\`bash
[comando de exemplo]
\`\`\`

## Configuração
[Se precisar de configuração, descreva aqui]

## Troubleshooting

**Problema:** [Descrição]
**Solução:** [Como resolver]

## Changelog

### 0.1.0 (${TODAY})
- Versão inicial
SKILLEOF

    # Script de instalação (opcional)
    cat > "$skill_dir/scripts/install.sh" << 'INSTALLEOF'
#!/bin/bash
# Script de instalação da skill
# Executado automaticamente após copiar arquivos

echo "Instalando skill..."
# Adicione aqui comandos de instalação específicos
echo "Skill instalada!"
INSTALLEOF
    chmod +x "$skill_dir/scripts/install.sh"

    # Script de desinstalação (opcional)
    cat > "$skill_dir/scripts/uninstall.sh" << 'UNINSTALLEOF'
#!/bin/bash
# Script de desinstalação da skill
# Executado antes de remover arquivos

echo "Desinstalando skill..."
# Adicione aqui comandos de limpeza
echo "Skill desinstalada!"
UNINSTALLEOF
    chmod +x "$skill_dir/scripts/uninstall.sh"

    # Metadata
    cat > "$skill_dir/.skill-meta" << 'METAEOF'
name=${skill_name}
version=0.1.0
installed_at=$(today)
source=local
METAEOF

    log_success "Skill '$skill_name' criada em: $skill_dir"
    echo ""
    log_info "Próximos passos:"
    echo "  1. Edite: $skill_dir/SKILL.md"
    echo "  2. Adicione scripts em: $skill_dir/scripts/"
    echo "  3. Teste a skill"
    echo "  4. Para publicar, commit e push para seu git"
}

#----------------------------------------------------------------------
# HELP
#----------------------------------------------------------------------

cmd_help() {
    cat << 'HELPEOF'
╔══════════════════════════════════════════════════════════════════╗
║                    skillmgr.sh - Gerenciador de Skills              ║
╚══════════════════════════════════════════════════════════════════╝

 USO: ./skillmgr.sh [comando] [argumentos]

 COMANDOS:

   init
     Inicializar estrutura de directories e arquivos

   sync
     Sincronizar todos os repositórios git

   list
     Listar skills disponíveis nos repositórios

   list installed
     Listar skills atualmente instaladas

   search [query]
     Buscar skills por nome ou descrição

   info [nome]
     Mostrar informações detalhadas de uma skill

   install [nome]
     Instalar uma skill

   update [nome]
     Atualizar uma skill específica

   update all
     Atualizar todas as skills instaladas

   remove [nome]
     Remover uma skill instalada

   create [nome]
     Criar uma nova skill (template)

   repo add [nome] [url] [branch]
     Adicionar um novo repositório git

   repo list
     Listar repositórios configurados

   repo remove [nome]
     Remover um repositório

 EXEMPLOS:

   Inicializar:
     ./skillmgr.sh init

   Adicionar repositório:
     ./skillmgr.sh repo add core https://git.example.com/skills/core.git main

   Sincronizar:
     ./skillmgr.sh sync

   Instalar skill:
     ./skillmgr.sh install gog

   Listar instaladas:
     ./skillmgr.sh list installed

   Atualizar todas:
     ./skillmgr.sh update all

 AMBIENTE:

   WORKSPACE_DIR   Diretório do workspace (default: ~/.openclaw/workspace-default)
   SKILLS_DIR      Diretório de skills (default: WORKSPACE_DIR/skills)

 ARQUIVOS:

   repos.yaml      Repositórios git configurados
   skills.yaml     Manifesto de skills instaladas

HELPEOF
}

#----------------------------------------------------------------------
# MAIN
#----------------------------------------------------------------------

main() {
    # Check deps
    check_deps || exit 1

    # Parse comando
    local command="${1:-help}"
    shift 2>/dev/null || true

    case "$command" in
        init)
            cmd_init
            ;;
        sync)
            cmd_sync
            ;;
        list)
            if [ "$1" = "installed" ]; then
                cmd_list_installed
            else
                cmd_list
            fi
            ;;
        search)
            cmd_search "$1"
            ;;
        info)
            cmd_info "$1"
            ;;
        install)
            cmd_install "$1"
            ;;
        update)
            if [ "$1" = "all" ]; then
                cmd_update_all
            else
                cmd_update "$1"
            fi
            ;;
        remove|rm|uninstall)
            cmd_remove "$1"
            ;;
        create)
            cmd_create "$1"
            ;;
        repo)
            case "$1" in
                add)
                    cmd_repo_add "$2" "$3" "$4"
                    ;;
                list|ls)
                    cmd_repo_list
                    ;;
                remove|rm)
                    cmd_repo_remove "$2"
                    ;;
                *)
                    echo "Uso: $0 repo [add|list|remove]"
                    ;;
            esac
            ;;
        help|--help|-h)
            cmd_help
            ;;
        *)
            log_error "Comando desconhecido: $command"
            echo "Use: $0 help"
            exit 1
            ;;
    esac
}

main "$@"

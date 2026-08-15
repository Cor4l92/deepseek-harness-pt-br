#!/usr/bin/env bash
# =============================================================================
# dsh-ptbr — instalador da tradução Português (Brasil) para o DeepSeek Harness
#
# Uso:  bash install.sh
# Alvo manual:  TARGET="/caminho/node_modules/@deepseek-ai" bash install.sh
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FILES_DIR="$SCRIPT_DIR/files"

echo ""
echo "=== dsh-ptbr — Tradução Português (Brasil) ==="

# 1) Descobrir onde está o node_modules/@deepseek-ai
candidates=()

if [[ -n "${TARGET:-}" ]]; then
    candidates+=("$TARGET")
else
    dsh_home="${DSH_HOME:-$HOME/.dsh}"
    candidates+=("$dsh_home/profiles/node_modules/@deepseek-ai")

    # Cache do npx
    npx_root="${XDG_CACHE_HOME:-$HOME/.npm/_npx}"
    if [[ -d "$npx_root" ]]; then
        for d in "$npx_root"/*/; do
            candidates+=("${d}node_modules/@deepseek-ai")
        done
    fi

    # Instalação global via npm
    npm_prefix="$(npm prefix -g 2>/dev/null || echo "")"
    if [[ -n "$npm_prefix" ]]; then
        candidates+=("$npm_prefix/lib/node_modules/@deepseek-ai")
    fi
fi

target_dir=""
for c in "${candidates[@]}"; do
    if [[ -f "$c/dsh-client-locale/lib/client.js" ]]; then
        target_dir="$c"
        break
    fi
done

if [[ -z "$target_dir" ]]; then
    echo "ERRO: não encontrei a pasta @deepseek-ai do DeepSeek Harness." >&2
    echo "Passe o caminho:  TARGET='/caminho/node_modules/@deepseek-ai' bash install.sh" >&2
    exit 1
fi

echo "Pasta alvo: $target_dir"

# 2) Backup
backup_dir="$SCRIPT_DIR/.backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup_dir"
echo "Criando backup em: $backup_dir"

find "$FILES_DIR" -type f | while read -r f; do
    rel="${f#"$FILES_DIR"/}"
    orig="$target_dir/$rel"
    if [[ -f "$orig" ]]; then
        mkdir -p "$(dirname "$backup_dir/$rel")"
        cp "$orig" "$backup_dir/$rel"
    fi
done

# 3) Copiar os arquivos traduzidos
copied=0
find "$FILES_DIR" -type f | while read -r f; do
    rel="${f#"$FILES_DIR"/}"
    dest="$target_dir/$rel"
    mkdir -p "$(dirname "$dest")"
    cp "$f" "$dest"
done

count="$(find "$FILES_DIR" -type f | wc -l | tr -d ' ')"
echo "Arquivos traduzidos aplicados: $count"

echo ""
echo "Pronto!"
echo "Para ativar o Português:"
echo "  1. Abra o DeepSeek Harness (dsh web) e vá em Configurações > Idioma"
echo "  2. Selecione 'Português (Brasil)'"
echo "  ou edite ~/.dsh/settings.yaml e defina locale.preference: pt"
echo ""
echo "Backup dos originais: $backup_dir"

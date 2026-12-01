#!/bin/bash
# Instalador do app "Automacao Sand Castle" (macOS, Apple Silicon)
# Uso:  curl -fsSL https://raw.githubusercontent.com/Brutus05/automacao-sandcastle-releases/main/install.sh | bash
# Rodar de novo atualiza para a versão mais nova. Senhas, checklists e relatórios são mantidos.
set -euo pipefail

REPO="Brutus05/automacao-sandcastle-releases"
APP_NAME="Automacao Sand Castle"
ASSET_PATTERN="mac-arm64.zip"

bold=$(tput bold 2>/dev/null || true); reset=$(tput sgr0 2>/dev/null || true)
say()  { printf "%s\n" "$*"; }
step() { printf "\n${bold}› %s${reset}\n" "$*"; }
fail() { printf "\n${bold}Erro:${reset} %s\n" "$*" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || fail "este instalador é só para macOS."
if [ "$(uname -m)" != "arm64" ] && [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" != "1" ]; then
  fail "este app é para Mac com Apple Silicon (M1, M2, M3, M4...). Este Mac é Intel."
fi

step "Procurando a versão mais nova"
API="https://api.github.com/repos/${REPO}/releases/latest"
JSON=$(curl -fsSL -H "Accept: application/vnd.github+json" "$API") || fail "não consegui acessar o GitHub. Confira a internet e tente de novo."
URL=$(printf "%s" "$JSON" | grep -o '"browser_download_url": *"[^"]*'"${ASSET_PATTERN}"'"' | head -1 | sed 's/.*"\(https[^"]*\)"/\1/')
TAG=$(printf "%s" "$JSON" | grep -o '"tag_name": *"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')
[ -n "$URL" ] || fail "nenhum arquivo para Mac encontrado na versão mais nova."
say "  Versão: ${TAG}"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

step "Baixando (cerca de 130 MB)"
curl -fL --progress-bar -o "$TMP/app.zip" "$URL" || fail "o download falhou. Tente de novo."

step "Preparando"
ditto -x -k "$TMP/app.zip" "$TMP/x" || fail "o arquivo baixado está corrompido. Tente de novo."
[ -d "$TMP/x/${APP_NAME}.app" ] || fail "o pacote baixado não contém o app."

# Fecha o app se estiver aberto
if pgrep -f "${APP_NAME}.app/Contents/MacOS" >/dev/null 2>&1; then
  say "  Fechando o app aberto..."
  osascript -e "tell application \"${APP_NAME}\" to quit" >/dev/null 2>&1 || true
  for _ in 1 2 3 4 5 6 7 8 9 10; do pgrep -f "${APP_NAME}.app/Contents/MacOS" >/dev/null 2>&1 || break; sleep 1; done
  pkill -f "${APP_NAME}.app/Contents/MacOS" >/dev/null 2>&1 || true
fi

# /Applications se der para escrever; senão, ~/Applications (sem senha de administrador)
DEST="/Applications"
if [ ! -w "$DEST" ]; then DEST="$HOME/Applications"; mkdir -p "$DEST"; fi

step "Instalando em ${DEST}"
rm -rf "${DEST}/${APP_NAME}.app"
ditto "$TMP/x/${APP_NAME}.app" "${DEST}/${APP_NAME}.app"
xattr -dr com.apple.quarantine "${DEST}/${APP_NAME}.app" 2>/dev/null || true

step "Pronto! Abrindo o app"
open "${DEST}/${APP_NAME}.app"
say ""
say "  Instalado: ${DEST}/${APP_NAME}.app (${TAG})"
say "  Para atualizar no futuro, rode o mesmo comando de novo."

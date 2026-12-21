#!/usr/bin/env bash
set -Eeuo pipefail

# ---------- config ----------
VANADIUM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOSMG="${LOSMG:-$HOME/LOSMG}"
# Alvo opcional para injetar o inherit-product-if-exists (fora da DT).
# Ex.: vendor/lineage/build/target/product/lineage_product.mk ou um .mk local.
TARGET_MK="${TARGET_MK:-}"

# ---------- log / erro ----------
log()  { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*" >&2; }
warn() { printf '[%s] AVISO: %s\n' "$(date +%H:%M:%S)" "$*" >&2; }
die()  { printf '[%s] ERRO: %s\n' "$(date +%H:%M:%S)" "$*" >&2; exit 1; }

require_cmd() {
    local c
    for c in "$@"; do
        command -v "$c" >/dev/null 2>&1 || die "comando não encontrado: $c"
    done
}

run() {
    if [ "${DRY_RUN:-0}" = 1 ]; then
        printf '[dry-run]'; printf ' %q' "$@"; printf '\n'
    else
        "$@"
    fi
}

usage() {
    cat <<'EOF'
Uso: setup.sh [--dry-run] [--target-mk /caminho/para/arquivo.mk]

  Baixa os prebuilts do Vanadium (arm64) e (opcionalmente) injeta a linha
  inherit-product-if-exists no .mk informado, sem tocar na device tree.

Variáveis: LOSMG (default ~/LOSMG), TARGET_MK, DRY_RUN=1
EOF
}

# ---------- passos ----------
baixar_prebuilts() {
    [ -x "$VANADIUM_DIR/download.sh" ] || die "download.sh não encontrado em $VANADIUM_DIR"
    log "Baixando/verificando prebuilts..."
    ( cd "$VANADIUM_DIR" && bash ./download.sh )
}

validar_overlay() {
    local xml="$VANADIUM_DIR/overlay/res/xml/config_webview_packages.xml"
    [ -f "$xml" ] || die "overlay ausente: $xml"
    log "Overlay WebView OK: $xml"
}

injetar_inherit() {
    local mk="$1" line
    [ -n "$mk" ] || return 0
    [ -f "$mk" ] || die "TARGET_MK não existe: $mk"

    line="\$(call inherit-product-if-exists, ${VANADIUM_DIR}/vanadium.mk)"
    if grep -Fq "$VANADIUM_DIR/vanadium.mk" "$mk"; then
        log "inherit já presente em $mk"
        return 0
    fi

    log "Injetando inherit em $mk"
    if [ "${DRY_RUN:-0}" = 1 ]; then
        printf '[dry-run] append: %s\n' "$line"
        return 0
    fi
    printf '\n# Vanadium (auto)\n%s\n' "$line" >> "$mk"
    log "OK: inherit adicionado em $mk"
}

main() {
    while [ $# -gt 0 ]; do
        case "$1" in
            --dry-run) DRY_RUN=1; shift ;;
            --target-mk) TARGET_MK="${2:-}"; shift 2 ;;
            -h|--help) usage; return 0 ;;
            *) die "arg desconhecido: $1" ;;
        esac
    done

    require_cmd bash curl sha256sum
    baixar_prebuilts
    validar_overlay

    if [ -n "$TARGET_MK" ]; then
        injetar_inherit "$TARGET_MK"
    else
        log "Nenhum --target-mk informado (nada fora do repo foi alterado)."
        log "Para integrar sem tocar na DT, rode com: --target-mk /caminho/para/um.mk"
        log "Ou adicione manualmente: \$(call inherit-product-if-exists, ${VANADIUM_DIR}/vanadium.mk)"
    fi

    log "Pronto. Pacotes/overlay: TrichromeChrome, TrichromeWebView, VanadiumConfig, VanadiumOverlay"
}

main "$@"

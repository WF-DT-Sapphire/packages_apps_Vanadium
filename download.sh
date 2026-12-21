#!/bin/bash
# Baixa os prebuilts do Vanadium (arm64) somente se ausentes ou com SHA256 divergente.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=version.env
source "$DIR/version.env"

fetch() {
    local name="$1" url="$2" sha="$3"
    local apk="$DIR/$name"
    local tmp="$apk.tmp"

    check_sha() {
        [[ -n "${sha:-}" && -s "$1" && "$(sha256sum "$1" | awk '{print $1}')" == "$sha" ]]
    }

    if [[ -s "$apk" ]] && check_sha "$apk"; then
        echo "$name ja presente e confere o SHA256 ($(stat -c%s "$apk") bytes) - skipping"
        return 0
    fi

    if [[ -s "$apk" ]]; then
        echo "$name presente mas o SHA256 nao confere - baixando novamente"
    fi

    echo "Baixando $name (ref ${REF})..."
    rm -f "$tmp"
    if command -v curl >/dev/null 2>&1; then
        curl -fL --retry 3 --connect-timeout 20 -o "$tmp" "$url"
    elif command -v wget >/dev/null 2>&1; then
        wget -q --show-progress -O "$tmp" "$url"
    else
        echo "ERRO: nem curl nem wget estao disponiveis" >&2
        exit 1
    fi

    if [[ ! -s "$tmp" ]]; then
        rm -f "$tmp"
        echo "ERRO: download vazio: $name" >&2
        exit 1
    fi

    if ! check_sha "$tmp"; then
        echo "ERRO: SHA256 nao confere para $name (esperado $sha, obtido $(sha256sum "$tmp" | awk '{print $1}'))" >&2
        rm -f "$tmp"
        exit 1
    fi

    mv "$tmp" "$apk"
    echo "OK: $name ($(stat -c%s "$apk") bytes, SHA256 confere)"
}

fetch "VanadiumBrowser.apk" "$BROWSER_URL" "$SHA256_BROWSER"
fetch "VanadiumWebView.apk" "$WEBVIEW_URL" "$SHA256_WEBVIEW"
fetch "VanadiumConfig.apk"  "$CONFIG_URL"  "$SHA256_CONFIG"

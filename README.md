### packages_apps_Vanadium

Vanadium (GrapheneOS) prebuilt para ROMs AOSP/Lineage (arm64) — download on demand.

Seguindo o padrão do `packages_apps_Titanium`: os APKs **não** ficam versionados. O `download.sh` baixa os APKs sob demanda usando a ref em `version.env`.

| Arquivo | Função |
|---|---|
| `version.env` | ref (branch/commit) + URLs + SHA256 dos APKs |
| `download.sh` | baixa os APKs se ausentes ou com SHA256 divergente (idempotente) |
| `setup.sh` | baixa + valida overlay; opcionalmente injeta `inherit-product-if-exists` num `.mk` (sem tocar na DT) |
| `vanadium.mk` | fragmento de produto (alternativa ao add_to_device_mk) |
| `Android.bp` | módulos `TrichromeChrome`, `TrichromeWebView`, `VanadiumConfig`, sysconfig |
| `overlay/` | RRO (`VanadiumOverlay`) que define Vanadium como WebView/provider e browser padrão |
| `.gitattributes` | marca `*.apk` como binário |

### Uso (estilo Titanium)
```bash
clone_repo "https://github.com/WF-DT-Sapphire/packages_apps_Vanadium.git" "main" "packages/apps/Vanadium"
bash packages/apps/Vanadium/download.sh

add_to_device_mk TrichromeChrome
add_to_device_mk TrichromeWebView
```

`TrichromeWebView/Chrome` já puxam `VanadiumConfig`, `VanadiumOverlay` e o sysconfig como dependências.

### Uso alternativo (sem DT)
```bash
bash setup.sh --target-mk /caminho/fora-da-dt/produto.mk
```

### packages_apps_Vanadium

Vanadium (GrapheneOS) prebuilt para ROMs AOSP/Lineage (arm64) — download on demand.

Seguindo o padrão do `packages_apps_Titanium`: os APKs **não** ficam versionados. O `download.sh` baixa os APKs sob demanda usando a ref em `version.env`.

| Arquivo | Função |
|---|---|
| `version.env` | ref (branch/commit) + URLs + SHA256 dos APKs |
| `download.sh` | baixa os APKs se ausentes ou com SHA256 divergente (idempotente) |
| `setup.sh` | baixa + valida overlay; opcionalmente injeta `inherit-product-if-exists` num `.mk` (sem tocar na DT) |
| `vanadium.mk` | fragmento de produto que adiciona os pacotes/overlay |
| `Android.bp` | módulos `TrichromeChrome`, `TrichromeWebView`, `VanadiumConfig` |
| `overlay/` | RRO (`VanadiumOverlay`) que define Vanadium como WebView/provider e browser padrão |
| `.gitattributes` | marca `*.apk` como binário |

### Uso rápido
```bash
bash setup.sh
# ou, para integrar automaticamente num .mk fora da DT:
bash setup.sh --target-mk /caminho/para/produto.mk
```

O `vanadium.mk` inclui:
- `TrichromeChrome` (override Browser2/Jelly)
- `TrichromeWebView` + `VanadiumConfig`
- `VanadiumOverlay` (config_webview_packages.xml + config_defaultBrowser)

> Observação: aponte `--target-mk` para um `.mk` fora da device tree (ex.: um fragmento local/vendor), conforme seu fluxo. Não é necessário mexer na DT.

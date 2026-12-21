# Vanadium (GrapheneOS) prebuilts - inclua este fragmento para ativar.
# Uso: $(call inherit-product-if-exists, /caminho/para/packages_apps_Vanadium/vanadium.mk)

VANADIUM_PATH := $(call my-dir)

PRODUCT_PACKAGES += \
    TrichromeChrome \
    TrichromeWebView \
    VanadiumConfig \
    VanadiumOverlay

PRODUCT_COPY_FILES += \
    $(VANADIUM_PATH)/sysconfig/preinstalled-packages-vanadium.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/preinstalled-packages-vanadium.xml

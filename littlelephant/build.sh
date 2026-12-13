#!/bin/bash
# Build Little Elephant firmware for ESP32-S31-Korvo-1 with the user's ESP-IDF
# master (idf63). Usage: littlelephant/build.sh [zh-CN|en-US]
set -eo pipefail
LANG_ID=${1:-zh-CN}
export IDF_PATH=/opt/espressif/esp-idf ADF_PATH=/opt/espressif/esp-adf
export IDF_PYTHON_ENV_PATH=$HOME/.espressif/python_env/idf6.3_py3.14_env
export ESP_IDF_PYTHON_ENV_PATH=$IDF_PYTHON_ENV_PATH
export ESP_COMPONENT_MIRROR=/opt/espressif/components-mirror IDF_PATH_FORCE=1 PYTHONNOUSERSITE=1
export PATH=$IDF_PYTHON_ENV_PATH/bin:$PATH
source "$IDF_PATH/export.sh" >/dev/null
cd "$(dirname "$0")/.."
python scripts/build.py espressif/esp32-s31-korvo-1 --language "$LANG_ID"
# Re-apply build.py's fragment plus the product settings in one fresh configure.
rm -f sdkconfig
idf.py -DIDF_TARGET=esp32s31 -DBOARD_NAME=esp32-s31-korvo-1 \
  "-DSDKCONFIG_DEFAULTS=sdkconfig.defaults;build/xiaozhi-build.sdkconfig.defaults;littlelephant/sdkconfig.$LANG_ID.defaults" \
  reconfigure >/dev/null
grep -E '^CONFIG_(OTA_URL|BOARD_TYPE_ESP32_S31_KORVO_1|USE_CUSTOM_WAKE_WORD|CUSTOM_WAKE_WORD|CUSTOM_WAKE_WORD_DISPLAY|SR_MN_CN_MULTINET7_QUANT|SR_MN_EN_MULTINET7_QUANT|LANGUAGE_[A-Z_]+)=' sdkconfig
idf.py build | grep -E 'error|FAILED|Project build complete|binary size' || true
idf.py merge-bin >/dev/null
ls -l build/xiaozhi.bin build/generated_assets.bin build/merged-binary.bin

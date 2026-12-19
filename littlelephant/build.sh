#!/bin/bash
# Build Little Elephant firmware with the user's ESP-IDF master (idf63).
# Usage: littlelephant/build.sh [korvo-1|s3] [zh-CN|en-US]
#   korvo-1  ESP32-S31-Korvo-1 (default)   -> build/     and ./sdkconfig
#   s3       Little Elephant S3 ZNHDWJV1.0 -> build-s3/  and build-s3/sdkconfig
# managed_components/ is shared, so do not build both boards at the same time.
set -eo pipefail
BOARD=korvo-1
case "${1:-}" in korvo-1|s3) BOARD=$1; shift ;; esac
LANG_ID=${1:-zh-CN}
cd "$(dirname "$0")/.."
PRODUCT=littlelephant/sdkconfig.$LANG_ID.defaults
[ -f "$PRODUCT" ] || { echo "No product settings: $PRODUCT (usage: $0 [korvo-1|s3] [zh-CN|en-US])" >&2; exit 1; }

export IDF_PATH=/opt/espressif/esp-idf ADF_PATH=/opt/espressif/esp-adf
export IDF_PYTHON_ENV_PATH=$HOME/.espressif/python_env/idf6.3_py3.14_env
export ESP_IDF_PYTHON_ENV_PATH=$IDF_PYTHON_ENV_PATH
export ESP_COMPONENT_MIRROR=/opt/espressif/components-mirror IDF_PATH_FORCE=1 PYTHONNOUSERSITE=1
export PATH=$IDF_PYTHON_ENV_PATH/bin:$PATH
source "$IDF_PATH/export.sh" >/dev/null

# Keep one dependencies.lock per chip, so switching boards does not re-resolve
# (and silently upgrade) the other board's component versions.
use_lock() {
  local have=""
  [ ! -f dependencies.lock ] || have=$(sed -n 's/^target: *//p' dependencies.lock)
  [ "$have" != "$1" ] || return 0
  [ -z "$have" ] || cp dependencies.lock "dependencies.lock.$have"
  if [ -f "dependencies.lock.$1" ]; then cp "dependencies.lock.$1" dependencies.lock
  else rm -f dependencies.lock; fi
}

if [ "$BOARD" = s3 ]; then
  OUT=build-s3 TARGET=esp32s3 SYMBOL=BOARD_TYPE_LITTLELEPHANT_S3
  BOARD_JSON=main/boards/longervision/littlelephant-s3/config.json
  SDKCONFIG=$PWD/$OUT/sdkconfig
  use_lock $TARGET
  mkdir -p $OUT
  # scripts/build.py always uses build/ and ./sdkconfig, so write the board
  # fragment here from the board's own config.json.
  python - "$BOARD_JSON" $SYMBOL "$LANG_ID" > $OUT/board.sdkconfig.defaults <<'PY'
import json, sys
path, symbol, lang = sys.argv[1:]
build = json.load(open(path))["builds"][0]
print(f"CONFIG_{symbol}=y", *build["sdkconfig_append"],
      f"CONFIG_LANGUAGE_{lang.upper().replace('-', '_')}=y", sep="\n")
PY
  IDF=(idf.py -B $OUT "-DSDKCONFIG=$SDKCONFIG")
  NAME=littlelephant-s3 FRAGMENT=$OUT/board.sdkconfig.defaults
else
  OUT=build TARGET=esp32s31 SYMBOL=BOARD_TYPE_ESP32_S31_KORVO_1
  SDKCONFIG=$PWD/sdkconfig
  use_lock $TARGET
  python scripts/build.py espressif/esp32-s31-korvo-1 --language "$LANG_ID"
  IDF=(idf.py)
  NAME=esp32-s31-korvo-1 FRAGMENT=build/xiaozhi-build.sdkconfig.defaults
fi

# Apply the board fragment plus the product settings in one fresh configure.
rm -f "$SDKCONFIG"
"${IDF[@]}" -DIDF_TARGET=$TARGET -DBOARD_NAME=$NAME \
  "-DSDKCONFIG_DEFAULTS=sdkconfig.defaults;$FRAGMENT;$PRODUCT" \
  reconfigure > $OUT/configure.log 2>&1 || { tail -40 $OUT/configure.log; exit 1; }
grep -E "^CONFIG_(OTA_URL|$SYMBOL|USE_DEVICE_AEC|USE_CUSTOM_WAKE_WORD|CUSTOM_WAKE_WORD|CUSTOM_WAKE_WORD_DISPLAY|SR_MN_CN_MULTINET7_QUANT|SR_MN_EN_MULTINET7_QUANT|LANGUAGE_[A-Z_]+)=" "$SDKCONFIG"
grep -q "^CONFIG_$SYMBOL=y" "$SDKCONFIG" || { echo "Board $SYMBOL was not selected" >&2; exit 1; }

"${IDF[@]}" build > $OUT/build.log 2>&1 || { grep -E -A8 'error:|^FAILED:|ERROR:|undefined reference|CMake Error' $OUT/build.log | head -80; echo "Build failed, see $OUT/build.log" >&2; exit 1; }
grep -E 'Project build complete|binary size' $OUT/build.log || true
"${IDF[@]}" merge-bin >/dev/null
ls -l $OUT/xiaozhi.bin $OUT/generated_assets.bin $OUT/merged-binary.bin

#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [[ $# -lt 3 ]]; then
    echo "Usage: $0 <device> <target> <flash> [<operation>]" >&2
    exit 1
fi

DEVICE="$1"
TARGET="$2"
FLASH="$3"
OPERATION="${4:-}"

if [ -z "$OPERATION" ]; then
    OPERATION=program
fi

case "$FLASH" in
  *.bin|*.hex) : ;;
  *)
      HEX="${FLASH}.hex"
      riscv64-unknown-elf-objcopy -O ihex -S "$FLASH" "$HEX"
      FLASH="$HEX"
      ;;
esac

$SCRIPT_DIR/wchisp/bin/x64/wchisp -p $DEVICE -c $SCRIPT_DIR/configs/$TARGET.ini -f $FLASH -o $OPERATION
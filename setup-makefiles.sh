#!/bin/bash
#
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Regenerate vendor/samsung/degaswifi makefiles from proprietary-files.txt.

set -e

DEVICE=degaswifi
VENDOR=samsung

MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "$MY_DIR" ]]; then MY_DIR="$PWD"; fi

LINEAGE_ROOT="$MY_DIR"/../../..

HELPER="$LINEAGE_ROOT"/vendor/lineage/build/tools/extract_utils.sh
if [ ! -f "$HELPER" ]; then
    echo "Unable to find helper script at $HELPER"
    exit 1
fi
. "$HELPER"

setup_vendor "$DEVICE" "$VENDOR" "$LINEAGE_ROOT"

write_headers

write_makefiles "$MY_DIR"/proprietary-files.txt true

write_footers

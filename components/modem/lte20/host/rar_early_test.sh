#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-or-later
# Real lte20_pdsch() decode test for single-slot RAR early exit, >=296-bit TBs, and full-subframe fallback.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../../.." && pwd)
phy=$repo/components/common/lte_phy
out=${OUT:-$here/build}
mkdir -p "$out/inc"
: > "$out/inc/sdkconfig.h"

flags="-O2 -g -Wall -Wextra -Wno-unused-parameter -Wno-sign-compare -Wno-unused-function -fno-strict-aliasing -D_GNU_SOURCE -DCONFIG_LTE_PHY_ANY_CELL=1 \
 -fsanitize=address,undefined -fno-sanitize-recover=all \
 -include $repo/components/common/sdr_os/include/sdr_builtins.h \
 -I$out/inc -I$repo/components/tower/enb/host/stub \
 -I$repo/components/modem/lte20 -I$repo/components/modem/lte20/include \
 -I$phy -I$phy/include -I$repo/components/common/esp_sdr/include -I$repo/components/common/sdr_os/include \
 -I$repo/components/modem/lte_ue -I$repo/components/modem/lte_ue/include"
srcs="$here/rar_early_test.c $repo/components/modem/lte20/lte20_pdsch.c \
 $phy/cbsegm.c $phy/crc.c $phy/ra.c $phy/rm_turbo.c $phy/sequence.c $phy/tc_interl_lte.c \
 $phy/turbo.c $phy/turbo_ref.c $phy/vecstub.c $repo/components/tower/enb/host/host_stubs.c"
# shellcheck disable=SC2086
${CC:-cc} $flags $srcs -lm -o "$out/rar_early_test"
"$out/rar_early_test"

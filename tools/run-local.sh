#!/bin/sh
# Lokalny build simpmd z aktualneho repa + spustenie (bez sudo, nic sa neinstaluje do /usr).
#   tools/run-local.sh            prebuildovat (ak treba), obnovit data a spustit
#   tools/run-local.sh -n         len prebuildovat a obnovit data
#   tools/run-local.sh JETPAC     prebuildovat a rovno spustit hru (nazov podla games.lst, na velkosti pismen nezalezi)
#   tools/run-local.sh --list     vypisat nazvy hier
# Build: ~/tmp/simpmd-local/{src,bin}, data (plochy adresar): /data/jose/tmp/ss-share/ (PMD_SHARE)
set -e
REPO=$(cd "$(dirname "$0")/.." && pwd)/simpmd
L=$HOME/tmp/simpmd-local
SHARE=/data/jose/tmp/ss-share/
mkdir -p "$L/src" "$L/bin" "$SHARE"
cp "$REPO/Makefile" "$L/Makefile"
rsync -a --delete --exclude='*.o' --exclude='*.dep' "$REPO/src/" "$L/src/"
make -C "$L/src" -j"$(nproc)" PMD_BUILD=RELEASE PMD_SHARE="$SHARE" >"$L/build.log" 2>&1 || { tail -30 "$L/build.log"; exit 1; }
# The files of the working tree replace those that differ (also newer ones in the share: the data must be of this version).
put() { cmp -s "$1" "$2" || cp "$1" "$2"; }
for f in "$REPO"/data/roms/* "$REPO"/data/font/* "$REPO"/data/logo/* "$REPO"/data/games.lst; do put "$f" "$SHARE/${f##*/}"; done
find "$REPO/data/tapes" -type f | while read -r f; do put "$f" "$SHARE/${f##*/}"; done
mkdir -p "$SHARE/screenshots"
for f in "$REPO"/data/screenshots/*.png; do put "$f" "$SHARE/screenshots/${f##*/}"; done
echo "build OK: $L/bin/simpmd, data: $SHARE"
[ "$1" = "-n" ] && exit 0
cd "$L/bin" && exec ./simpmd "$@"

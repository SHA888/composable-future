#!/usr/bin/env bash
# PX calibration logger (CF-R02-B-P1-R1 REV-003 practice-exposed repeat; copy of ../pxlog.sh). Usage:
#   pxlog.sh start <OBL>          record obligation start
#   pxlog.sh check <OBL> <file>   one compile-check iteration; output kept in attempts/
#   pxlog.sh end <OBL> <outcome>  record obligation end
set -u
D="$(cd "$(dirname "$0")" && pwd)"; L="$D/px_events.csv"; LEAN="$D/../../../lean"
[ -f "$L" ] || echo "utc,obligation,event,iteration,exit,detail" > "$L"
now() { date -u +%FT%TZ; }
case "$1" in
  start) echo "$(now),$2,start,,," >> "$L" ;;
  end)   echo "$(now),$2,end,,,$3" >> "$L" ;;
  check)
    n=$(( $(grep -c ",$2,check," "$L") + 1 ))
    out="$D/attempts/$2_iter$(printf %02d $n).log"
    cp "$LEAN/$3" "$D/attempts/$2_iter$(printf %02d $n).lean"
    (cd "$LEAN" && timeout 600 lake env lean "$3") > "$out" 2>&1; rc=$?
    echo "$(now),$2,check,$n,$rc,$(basename "$out")" >> "$L"
    cat "$out"; echo "[iteration $n exit $rc]" ;;
esac

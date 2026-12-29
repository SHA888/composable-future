#!/usr/bin/env bash
# logsession.sh ID STAGE REP SCEN PROMPT START OUTPUT [EDITS]  -- append one session record
cd "$(dirname "$0")/.." || exit 1
p=prompts/$5; o=../../lean/Research/R02B/P2/$7
ps=$(sha256sum "$p" | cut -d' ' -f1); os=$( [ -f "$o" ] && sha256sum "$o" | cut -d' ' -f1 || echo MISSING)
echo "$1,$2,$3,$4,$5,$ps,$6,$(date -u +%FT%TZ),lean/Research/R02B/P2/$7,$os,claude-opus-5-5,${8:-none}" >> sessions.csv

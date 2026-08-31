#!/usr/bin/env bash
# Compact system strip for the dash window (macOS).
# Real btop needs >=24 rows at any width, so it lives in `prefix B` instead.

B=$'\e[1m'; DIM=$'\e[2m'; BLU=$'\e[38;5;111m'; GRN=$'\e[38;5;150m'
ORG=$'\e[38;5;215m'; RED=$'\e[38;5;210m'; RST=$'\e[0m'

bar() { # pct width
  local pct=${1%.*} w=$2 f c
  [ "$pct" -gt 100 ] && pct=100; [ "$pct" -lt 0 ] && pct=0
  f=$(( pct * w / 100 ))
  if   [ "$pct" -ge 85 ]; then c=$RED
  elif [ "$pct" -ge 60 ]; then c=$ORG
  else c=$GRN; fi
  printf '%s' "$c"
  for ((i=0;i<f;i++)); do printf '█'; done
  printf '%s' "${DIM}"
  for ((i=f;i<w;i++)); do printf '░'; done
  printf '%s' "$RST"
}

ncpu=$(sysctl -n hw.ncpu)
read -r l1 l5 l15 <<<"$(sysctl -n vm.loadavg | tr -d '{}')"
cpu_pct=$(awk -v l="$l1" -v n="$ncpu" 'BEGIN{p=l/n*100; if(p>100)p=100; printf "%d", p}')

# memory via vm_stat
eval "$(vm_stat | awk -F: '
  /page size of/ {gsub(/[^0-9]/,"",$0); ps=$0}
  /Pages free/          {gsub(/[^0-9]/,"",$2); free=$2}
  /Pages active/        {gsub(/[^0-9]/,"",$2); act=$2}
  /Pages inactive/      {gsub(/[^0-9]/,"",$2); ina=$2}
  /Pages wired down/    {gsub(/[^0-9]/,"",$2); wir=$2}
  /Pages occupied by compressor/ {gsub(/[^0-9]/,"",$2); comp=$2}
  END{ used=(act+wir+comp)*ps; tot=(free+act+ina+wir+comp)*ps;
       printf "MEM_USED=%d; MEM_TOT=%d\n", used, tot }')"
MEM_TOT=$(sysctl -n hw.memsize)   # authoritative; vm_stat pages miss speculative
mem_pct=$(( MEM_TOT > 0 ? MEM_USED * 100 / MEM_TOT : 0 ))
mem_gb=$(awk -v u="$MEM_USED" -v t="$MEM_TOT" 'BEGIN{printf "%.1f/%.0fG", u/1073741824, t/1073741824}')

# /System/Volumes/Data is the writable volume; / is the read-only system snapshot
DVOL=/System/Volumes/Data; [ -d "$DVOL" ] || DVOL=/
read -r dsz dused dpct <<<"$(df -H "$DVOL" | awk 'NR==2{gsub(/%/,"",$5); print $2, $3, $5}')"

batt=$(pmset -g batt 2>/dev/null | awk -F'[;\t]' '/InternalBattery/{gsub(/[^0-9]/,"",$2); print $2; exit}')
bstate=$(pmset -g batt 2>/dev/null | awk -F';' '/InternalBattery/{gsub(/^ +| +$/,"",$2); print $2; exit}')

echo
printf '  %s%-7s%s %s  %s%3d%%%s   %sload%s %s %s %s  %sacross %s cores%s\n' \
  "$B$BLU" "CPU" "$RST" "$(bar "$cpu_pct" 28)" "$B" "$cpu_pct" "$RST" \
  "$DIM" "$RST" "$l1" "$l5" "$l15" "$DIM" "$ncpu" "$RST"

printf '  %s%-7s%s %s  %s%3d%%%s   %s%s%s\n' \
  "$B$BLU" "MEM" "$RST" "$(bar "$mem_pct" 28)" "$B" "$mem_pct" "$RST" \
  "$DIM" "$mem_gb" "$RST"

printf '  %s%-7s%s %s  %s%3d%%%s   %s%s used of %s%s\n' \
  "$B$BLU" "DISK" "$RST" "$(bar "$dpct" 28)" "$B" "$dpct" "$RST" \
  "$DIM" "$dused" "$dsz" "$RST"

if [ -n "$batt" ]; then
  printf '  %s%-7s%s %s  %s%3d%%%s   %s%s%s\n' \
    "$B$BLU" "BATT" "$RST" "$(bar "$batt" 28)" "$B" "$batt" "$RST" \
    "$DIM" "$bstate" "$RST"
fi

echo
printf '  %stop cpu%s  ' "$DIM" "$RST"
ps -Aceo pcpu,comm -r 2>/dev/null | awk 'NR>1 && NR<=5 {printf "%s %.0f%%   ", $2, $1}'
echo
printf '  %sprefix B%s for full btop\n' "$DIM" "$RST"

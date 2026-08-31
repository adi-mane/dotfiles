#!/usr/bin/env bash
# Status-bar segment: battery percentage with a charging indicator.
line=$(pmset -g batt 2>/dev/null | grep InternalBattery) || exit 0
pct=$(printf '%s' "$line" | grep -oE '[0-9]+%' | head -1)
[ -z "$pct" ] && exit 0
case "$line" in
  *charging*)  icon="" ;;
  *charged*)   icon="" ;;
  *) case "${pct%\%}" in
       [0-9]|1[0-9]) icon="" ;;
       2[0-9]|3[0-9]) icon="" ;;
       4[0-9]|5[0-9]|6[0-9]) icon="" ;;
       *) icon="" ;;
     esac ;;
esac
printf '%s %s' "$icon" "$pct"

#!/usr/bin/env bash
# Status-bar segment: battery percentage with a charging indicator.
# Nerd Font icons are written as UTF-8 byte escapes ($'\x..'), which macOS's
# bash 3.2 understands, so editors and tools can't strip them from the file.
line=$(pmset -g batt 2>/dev/null | grep InternalBattery) || exit 0
pct=$(printf '%s' "$line" | grep -oE '[0-9]+%' | head -1)
[ -z "$pct" ] && exit 0
# "discharging" and "not charging" contain "charging": match them first.
case "$line" in
  *discharging*) state=battery ;;
  *"not charging"*) state=plugged ;;
  *charging*) state=charging ;;
  *charged*) state=plugged ;;
  *) state=battery ;;
esac
case "$state" in
  charging) icon=$'\xef\x83\xa7' ;;  # U+F0E7 bolt
  plugged)  icon=$'\xef\x87\xa6' ;;  # U+F1E6 plug
  *) case "${pct%\%}" in
       [0-9]|1[0-9]) icon=$'\xef\x89\x84' ;;          # U+F244 battery empty
       2[0-9]|3[0-9]) icon=$'\xef\x89\x83' ;;         # U+F243 battery quarter
       4[0-9]|5[0-9]|6[0-9]) icon=$'\xef\x89\x82' ;;  # U+F242 battery half
       *) icon=$'\xef\x89\x80' ;;                     # U+F240 battery full
     esac ;;
esac
printf '%s %s' "$icon" "$pct"

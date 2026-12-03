#!/usr/bin/env bash
# Clipboard history on instantmenu (replaced wofi).
# Shows entry contents without cliphist's numeric IDs; the ID travels as value=.

if pgrep -x instantmenu > /dev/null; then
    pkill -x instantmenu
    exit
fi

id=$(cliphist list |
     awk -F'\t' '{ id = $1; sub(/^[^\t]*\t/, ""); printf "{value=%s} %s\n", id, $0 }' |
     instantmenu -a 0 --no-outside-close --line-height 30 -i --reject-no-match -p "Clip" -l 15 --width 600 --position center) || exit 0

[[ $id =~ ^[0-9]+$ ]] || exit 1
cliphist decode "$id" | wl-copy

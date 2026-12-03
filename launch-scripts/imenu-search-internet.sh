#!/usr/bin/env bash
# Web search prompt on instantmenu (replaced wofi).

if pgrep -x instantmenu > /dev/null; then
    pkill -x instantmenu
    exit
fi

term=$(instantmenu -a 0 --no-outside-close --line-height 30 --input-only -p "Search" --placeholder "DuckDuckGo…" \
                   --width 400 --position center < /dev/null) || exit 0
[[ -n $term ]] || exit 0

# Full percent-encoding (the old sed only handled spaces and &).
encoded=$(jq -rn --arg q "$term" '$q | @uri')
"${BROWSER:-xdg-open}" "https://duckduckgo.com/?t=h_&q=$encoded&ia=web"

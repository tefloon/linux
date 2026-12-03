#!/usr/bin/env bash
# App launcher on instantmenu (replaced wofi).
#
# instantmenu has no drun mode, so this builds the list from .desktop files:
#   label = Name, hidden search terms = GenericName + Keywords,
#   icon  = a Nerd Font glyph picked from Categories (no real app icons),
#   value = desktop ID, which is what gets launched.
#
#   imenu-launch.sh          toggle the menu
#   imenu-launch.sh --list   print the generated items (for debugging)

list_apps() {
    local dirs d
    # User dir first: per the XDG spec, the first desktop ID found wins.
    IFS=: read -ra dirs <<< "${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
    for d in "${dirs[@]}"; do
        [[ -d $d/applications ]] && find -L "$d/applications" -name '*.desktop' -type f 2>/dev/null
    done |
    awk '{ id = $0; sub(/.*\/applications\//, "", id); gsub("/", "-", id)
           if (!seen[id]++) print }' |
    tr '\n' '\0' |
    xargs -0 -r awk -v desktop="${XDG_CURRENT_DESKTOP:-Hyprland}" '
        function q(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); return "\"" s "\"" }
        function inlist(list, envs,   n, a, i) {
            n = split(list, a, ";")
            for (i = 1; i <= n; i++) if (a[i] != "" && index(":" envs ":", ":" a[i] ":")) return 1
            return 0
        }
        function icon(c) {
            if (c ~ /TerminalEmulator/)        return "codterminal"
            if (c ~ /WebBrowser/)              return "codglobe"
            if (c ~ /Email/)                   return "codmail"
            if (c ~ /Chat|InstantMessaging/)   return "facomments"
            if (c ~ /Development|IDE/)         return "codcode"
            if (c ~ /Game/)                    return "fagamepad"
            if (c ~ /Audio|Music/)             return "famusic"
            if (c ~ /Video|AudioVideo/)        return "fafilevideo"
            if (c ~ /Graphics/)                return "fafileimage"
            if (c ~ /Office|TextEditor/)       return "fafiletext"
            if (c ~ /Education/)               return "fagraduationcap"
            if (c ~ /Science/)                 return "codbeaker"
            if (c ~ /Settings/)                return "codsettingsgear"
            if (c ~ /FileManager/)             return "codfolder"
            if (c ~ /System|Utility/)          return "codtools"
            return "codrocket"
        }
        function flush(   id, m, line) {
            if (file == "" || name == "" || type != "Application" || hidden == "true" || nodisp == "true") return
            if (only != "" && !inlist(only, desktop)) return
            if (notin != "" && inlist(notin, desktop)) return
            id = file; sub(/.*\/applications\//, "", id); gsub("/", "-", id)
            m = generic " " keywords; gsub(/;/, " ", m); gsub(/^ +| +$/, "", m)
            line = "{icon=" icon(cats) " value=" q(id)
            if (m != "") line = line " match=" q(m)
            if (name ~ /^\{/) name = "{" name
            print line "} " name
        }
        FNR == 1 { flush(); file = FILENAME; insec = 0
                   name = generic = keywords = cats = type = hidden = nodisp = only = notin = "" }
        /^\[/ { insec = ($0 == "[Desktop Entry]"); next }
        !insec { next }
        { k = $0; sub(/=.*/, "", k); v = $0; sub(/^[^=]*=/, "", v)
          sub(/[ \t]+$/, "", k); sub(/^[ \t]+/, "", v) }
        k == "Name"        { name = v }
        k == "GenericName" { generic = v }
        k == "Keywords"    { keywords = v }
        k == "Categories"  { cats = v }
        k == "Type"        { type = v }
        k == "Hidden"      { hidden = v }
        k == "NoDisplay"   { nodisp = v }
        k == "OnlyShowIn"  { only = v }
        k == "NotShowIn"   { notin = v }
        END { flush() }
    ' | sort -t'}' -k2 -f
}

# Cached list: rebuilt only when an applications dir changed (install/removal
# bumps the dir mtime), so the menu opens with all items in its first frame.
# Not ~/.cache/instantmenu/: that's where the frecency cache "apps" lives.
cache=${XDG_CACHE_HOME:-$HOME/.cache}/imenu-launch/apps.list

cached_apps() {
    local d stale=0
    if [[ ! -s $cache ]]; then
        stale=1
    else
        for d in "${XDG_DATA_HOME:-$HOME/.local/share}" ${XDG_DATA_DIRS//:/ }; do
            [[ $d/applications -nt $cache ]] && { stale=1; break; }
        done
    fi
    if (( stale )); then
        mkdir -p "${cache%/*}"
        list_apps > "$cache.tmp" && mv "$cache.tmp" "$cache"
    fi
    cat "$cache"
}

case $1 in
    --list)    list_apps; exit ;;
    --refresh) rm -f "$cache"; cached_apps > /dev/null; exit ;;
esac

if pgrep -x instantmenu > /dev/null; then
    pkill -x instantmenu
    exit
fi

choice=$(cached_apps | instantmenu -a 0 --no-outside-close --line-height 30 -i --reject-no-match -p "Launch" -l 12 --width 600 \
                                 --position center --frecency-cache apps) || exit 0
# Accept only something shaped like a desktop ID we generated.
[[ $choice == *.desktop && $choice != */* && $choice != -* ]] || exit 1

# uwsm only accepts IDs matching [a-zA-Z0-9_][a-zA-Z0-9_.-]*.desktop, but Steam
# names shortcuts after the game ("Slay the Spire 2.desktop"). Those go via
# gtk-launch (GIO accepts any ID), still wrapped in a uwsm scope.
if uwsm check is-active 2>/dev/null; then
    if [[ $choice =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.-]*\.desktop$ ]]; then
        exec uwsm app -- "$choice"
    else
        exec uwsm app -- gtk-launch "${choice%.desktop}"
    fi
else
    exec gtk-launch "${choice%.desktop}"
fi

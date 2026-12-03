#!/usr/bin/env bash

# PDF Documents
xdg-mime default org.pwmt.zathura.desktop application/pdf

# Images
xdg-mime default org.gnome.Loupe.desktop image/jpeg
xdg-mime default org.gnome.Loupe.desktop image/png
xdg-mime default org.gnome.Loupe.desktop image/gif
xdg-mime default org.gnome.Loupe.desktop image/webp
xdg-mime default org.gnome.Loupe.desktop image/bmp
xdg-mime default org.gnome.Loupe.desktop image/tiff
xdg-mime default org.gnome.Loupe.desktop image/svg+xml

# Text files and code
xdg-mime default sublime_text.desktop text/plain
xdg-mime default sublime_text.desktop text/x-python
xdg-mime default sublime_text.desktop text/x-shellscript
xdg-mime default sublime_text.desktop text/x-csrc
xdg-mime default sublime_text.desktop text/x-c++src
xdg-mime default sublime_text.desktop application/javascript
xdg-mime default sublime_text.desktop application/json
xdg-mime default sublime_text.desktop text/css
xdg-mime default sublime_text.desktop text/xml
xdg-mime default sublime_text.desktop text/x-log
xdg-mime default sublime_text.desktop application/x-yaml

# Office documents (LibreOffice)
# Word processing (Writer)
xdg-mime default libreoffice-writer.desktop application/vnd.openxmlformats-officedocument.wordprocessingml.document  # .docx
xdg-mime default libreoffice-writer.desktop application/msword                    # .doc
xdg-mime default libreoffice-writer.desktop application/vnd.oasis.opendocument.text           # .odt

# Spreadsheets (Calc)
xdg-mime default libreoffice-calc.desktop application/vnd.openxmlformats-officedocument.spreadsheetml.sheet        # .xlsx
xdg-mime default libreoffice-calc.desktop application/vnd.ms-excel             # .xls
xdg-mime default libreoffice-calc.desktop application/vnd.oasis.opendocument.spreadsheet    # .ods

# Presentations (Impress)
xdg-mime default libreoffice-impress.desktop application/vnd.openxmlformats-officedocument.presentationml.presentation # .pptx
xdg-mime default libreoffice-impress.desktop application/vnd.ms-powerpoint        # .ppt
xdg-mime default libreoffice-impress.desktop application/vnd.oasis.opendocument.presentation   # .odp

# Video files (uosc/mpv)
xdg-mime default mpv.desktop video/mp4
xdg-mime default mpv.desktop video/x-msvideo        # .avi
xdg-mime default mpv.desktop video/quicktime        # .mov
xdg-mime default mpv.desktop video/x-matroska       # .mkv
xdg-mime default mpv.desktop video/webm
xdg-mime default mpv.desktop video/x-flv            # .flv
xdg-mime default mpv.desktop video/3gpp             # .3gp
xdg-mime default mpv.desktop video/x-ms-wmv         # .wmv
xdg-mime default mpv.desktop video/ogg              # .ogv

# Audio files (system default is usually fine, but you could set Spotify for music)
# Note: These would only apply to local audio files, not streaming

# Archives (file manager or archive manager)
xdg-mime default dev.noctalia.luciole.desktop application/zip
xdg-mime default dev.noctalia.luciole.desktop application/x-tar
xdg-mime default dev.noctalia.luciole.desktop application/x-compressed-tar
xdg-mime default dev.noctalia.luciole.desktop application/x-bzip-compressed-tar
xdg-mime default dev.noctalia.luciole.desktop application/x-xz-compressed-tar
xdg-mime default dev.noctalia.luciole.desktop application/x-rar-compressed

# E-books (Calibre)
xdg-mime default calibre-ebook-viewer.desktop application/epub+zip
xdg-mime default calibre-ebook-viewer.desktop application/x-mobipocket-ebook
xdg-mime default calibre-ebook-viewer.desktop application/vnd.amazon.ebook

# Terminal
xdg-mime default foot.desktop application/x-terminal-emulator

# File manager
xdg-mime default dev.noctalia.luciole.desktop inode/directory

# Email (if you handle email files)
# xdg-mime default thunderbird.desktop x-scheme-handler/mailto

# Torrents
xdg-mime default org.qbittorrent.qBittorrent.desktop application/x-bittorrent

# Configuration files
xdg-mime default sublime_text.desktop text/x-ini
xdg-mime default sublime_text.desktop application/x-desktop

xdg-mime default helium.desktop text/html
xdg-mime default helium.desktop x-scheme-handler/http
xdg-mime default helium.desktop x-scheme-handler/https

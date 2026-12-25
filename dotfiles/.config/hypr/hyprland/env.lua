-- Environment variables
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

-- ######### Input method ##########
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("SDL_IM_MODULE", "fcitx")
hl.env("GLFW_IM_MODULE", "ibus")
hl.env("INPUT_METHOD", "fcitx")

-- XDG and GNOME compatibility
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("SDL_VIDEODRIVER", "wayland")

-- Redirect every SDL2 program to the system SDL (sdl2-compat on SDL3).
-- Shipped games often bundle an ancient libSDL2 -- itch.io FNA builds such as
-- Celeste carry one from ~2019, which stalls on modern controllers. SDL reads
-- this at startup and forwards its API jump table to the library named here.
-- If the override cannot be loaded (32-bit processes, Steam's container) SDL
-- warns and falls back to the bundled copy, so this is safe to set globally.
-- Escape hatch for a game that dislikes it:  SDL_DYNAMIC_API= ./TheGame
hl.env("SDL_DYNAMIC_API", "/usr/lib/libSDL2-2.0.so.0")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("GNOME_DESKTOP_SESSION_ID", "")

-- ############ Wayland #############
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- ############ Themes #############
hl.env("QT_QUICK_CONTROLS_STYLE", "org.kde.desktop")
-- hl.env("GTK_THEME", "Adwaita:dark")
hl.env("GTK_THEME", "adw-gtk3-dark")

-- Cursor
hl.env("HYPRCURSOR_THEME", "catppuccin-mocha-dark-cursors")
hl.env("HYPRCURSOR_SIZE", "28")
hl.env("XCURSOR_THEME", "catppuccin-mocha-dark-cursors")
hl.env("XCURSOR_SIZE", "28")

hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

hl.env("BROWSER", "helium-browser")

-- ######## Wayland #########
-- Tearing
-- hl.env("WLR_DRM_NO_ATOMIC", "1")
-- hl.env("WLR_NO_HARDWARE_CURSORS", "1")

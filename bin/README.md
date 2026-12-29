# Custom Scripts

Located in `bin/` and automatically symlinked to `~/.local/bin`:

- [`caesar`](#caesar---caesar-cipher) — shift letters N places (Caesar cipher)
- [`cb`](#cb---clipboard-copy-tool) — print to stdout and copy to the clipboard in one pipe
- [`ccs`](#ccs---claude-code-sessions) — pick a Claude Code project or past session to start/resume
- [`create-playlist`](#create-playlist) — build an M3U playlist for an album folder (Jellyfin-friendly)
- [`dictate`](#dictate---voice-dictation) — voice dictation: record, transcribe with Whisper, type into the focused window
- [`get-transcript`](#get-transcript---youtube-transcript-fetcher) — fetch a YouTube transcript to a file
- [`gp`](#gp---inline-function-plotter) — plot math functions inline in the terminal (sixel), with sliders
- [`graduate`](#graduate---symlink-helper) — move a config file to dotfiles repo and symlink it back
- [`jpg2pdf`](#jpg2pdf---images-to-pdf) — combine a folder's JPG/PNG files into one PDF
- [`kebabify`](#kebabify) — rename files and folders to kebab-case
- [`lxc`](#lxc---disposable-arch-container) — spin up a throwaway Arch container
- [`mdv`](#mdv---markdown-to-pdf) — create a temporary PDF from an MD and display it
- [`mdd`](#mdd---markdown-directory-formatter) — dump directory contents as markdown for AI tools
- [`music-viz`](#music-viz---music-analysis-for-llms) — turn a song into plots + a text report an LLM can "listen" to
- [`ocr`](#ocr---ocr-screen-selection) — OCR a screen selection to the clipboard
- [`picker`](#picker---color-picker) — pick a screen colour to the clipboard
- [`screen-dimmer`](#screen-dimmer---screen-brightness-dimmer) — control screen brightness
- [`screenshot`](#screenshot---screenshot-to-clipboard) — screenshot a region to the clipboard
- [`screenshot-with-window`](#screenshot-with-window---screenshot-with-annotation) — screenshot, annotate, then copy
- [`screenshot-float`](#screenshot-float---pin-a-screenshot-on-screen) — pin a region as a floating window (SUPER+F11)
- [`tokens`](#tokens---token-counter) — count tokens in text or files
- [`vault-backup`](#vault-backup---vaultwarden-to-bitwarden-mirror) — mirror the Vaultwarden vault into Bitwarden cloud
- [`wallpaper`](#wallpaper---hyprpaper-picker) — pick a wallpaper in fzf with live desktop preview

## `cb` - Clipboard Copy Tool
Prints to stdout AND copies to the clipboard (Wayland or X11) simultaneously. Perfect for piping command output:

```bash
   echo "Hello World" | cb
   cat file.txt | cb
```

## `ccs` - Claude Code Sessions
Project and session picker for Claude Code, built on the `~/claude/projects` notes:

```bash
   ccs                 # pick a project, start a fresh session in its folder (ctrl-o: its conversations)
   ccs desk            # a unique query skips the picker
   ccs -c              # pick a past conversation to resume (ctrl-n: fresh session in its folder)
   ccs -l 50           # list the 50 most recent sessions
   ccs -p desktop -l   # one project's sessions
   ccs --rename 1a2b3c4d "new name"
```
Session IDs can be any unique prefix (e.g. the first 8 characters).

## create-playlist

Build an **Extended M3U playlist** for one or more album folders — made for
getting ripped CDs into Jellyfin with correct track order and names.

### What it does

For each directory given (default: the current one), `create-playlist`:

1. **Scans audio files** in the folder, non-recursively — `mp3`, `flac`, `m4a`,
   `aac`, `ogg`, `opus`, `wma`, `wav` (case-insensitive). Cover art and other
   non-audio files are ignored.
2. **Reads tags** with a single `ffprobe` call per file: duration plus
   `disc`, `track`, `title` and `artist`.
3. **Sorts by disc, then track**, so `10` follows `9` instead of `1`. Files with
   no track tag fall back to a natural filename sort and land last.
4. **Labels each entry** as `Artist - Title`, falling back to just the title, or
   to the filename (minus extension) when tags are missing.
5. **Writes `<folder name>.m3u8` inside the folder**, using bare filenames so the
   playlist stays valid when the album is copied to Jellyfin.

### Notes

- **Skips folders with no audio** with a notice, instead of writing a broken file.
- **Batch-friendly** — pass many folders at once; a bad path is reported and the
  rest still process (exit status is non-zero if any fail).
- Handles `N/M` tag forms (`1/10` → `1`) and missing `disc` tags (default `1`).

### Usage

```sh
   create-playlist                 # the current directory
   create-playlist .               # the current directory
   create-playlist ~/rips/*/       # every album folder in a rip session
```

## `dictate` - Voice Dictation
First call starts recording, second call transcribes with whisper.cpp (GPU, Vulkan) and
types the text into the focused window with `wtype` (also copied to the clipboard):

```bash
   dictate pl          # toggle; LANG = en (default) | pl | auto
   dictate start en    # push-to-talk: bind to key press…
   dictate stop        # …and to key release
   dictate warm        # preload the cleanup model into VRAM (run at login)
```

- Uses `whisper-server` if it's listening (model stays in VRAM, ~0.2 s), otherwise one-shot `whisper-cli`.
- A VAD model stops Whisper from inventing text for silence.
- English output is cleaned up by S1-mini via ollama (fillers, false starts, self-corrections);
  falls back to the raw text if ollama is down. Last raw/clean pair: `$XDG_RUNTIME_DIR/dictate/`.
- Configured through `DICTATE_*` env vars (models, server URL, cleanup on/off and style); see the script header.

## get-transcript - YouTube Transcript Fetcher
Fetch a YouTube video's transcript and save it as a kebab-case `.txt` file:

```bash
   get-transcript https://youtu.be/VIDEO_ID
   get-transcript -o ~/downloads/transcripts VIDEO_ID   # save elsewhere (dir is created)
```

## `gp` - Inline Function Plotter
Plot functions right in foot (sixel, via gnuplot), written the way you'd write them on paper:
`^` for powers, `e`/`pi`, `ln`, implicit multiplication (`2x`, `3(x+1)`).

```bash
   gp sin(x)
   gp 2x^2 - 3x + 1
   gp 'tan(x), 1/x' -5 5             # several functions, optional x range
   gp b^x, x^2 0 3000 b=1.001..1.1   # slider for b
```
Slider keys: ←/→ or h/l step, H/L big step, `a` toggles fixed/per-frame y axis, `q` quits.
In zsh use the `noglob gp` alias so `( )` and `^` reach the script untouched.

## graduate - Symlink Helper
Adopt one or more individual files into your dotfiles repo, moving each
one into the mirrored location under the repo and symlinking it back.

```bash
  graduate <file1> [file2] [file3] ...
```

Paths can be relative (to your current directory) or absolute, e.g.:
```bash
   cd ~/.config/waybar
   graduate config.jsonc config_L.jsonc scripts/script1.sh
```
or
```
   graduate ~/.zshrc ~/.gitconfig
```
This operates strictly on a PER-FILE basis - it never walks directories
and never symlinks a directory, only individual files you name
explicitly. Directory structure in the repo is recreated with mkdir -p
as needed.

## caesar - Caesar Cipher
Shift every letter N places; case kept, everything else untouched.
```bash
   echo "Kasia lubi placki" | caesar 4     # Oewme pyfm tpegom
   caesar 4 Kasia lubi placki              # same, text as arguments
   caesar -d 4 Oewme pyfm tpegom           # decode (same as caesar -4)
   caesar 32 aaaa bbb                      # digits cycle per letter: dcdc ede
   caesar --pl 1 Zażółć                    # 32-letter Polish alphabet: Źąapmd
```

## `jpg2pdf` - Images to PDF
Combine all JPG/PNG files in a folder, in alphabetical order, into one PDF:

```bash
   jpg2pdf                       # current dir → <dirname>.pdf inside it
   jpg2pdf ~/scans out.pdf
```

## kebabify
Rename files and folders to clean **kebab-case**.
```bash
   Mój Ważny Plik'ów.TAR.GZ  →  moj-wazny-plikow.tar.gz
```

### What it does

For each name, `kebabify`:

1. **Lowercases** everything.
2. **Transliterates accents** to ASCII — Polish letters via an explicit map
   (`ż→z`, `ł→l`, `ą→a`, …) plus a Unicode NFKD fallback for other accented characters.
3. **Strips apostrophes** so `it's → its` (letters join instead of getting a hyphen).
4. Turns every other **non-alphanumeric run into a single hyphen**, trimming
   leading/trailing hyphens.
5. **Truncates by whole words** once the name passes a length limit (default `20`),
   never cutting mid-word.
6. **Preserves the extension**, including double extensions like `.tar.gz`,
   `.tar.bz2`, `.tar.xz`, `.tar.zst`.

### Safety

- **Collision-safe** — if the target name already exists, appends `-2`, `-3`, …
  so nothing is overwritten (checked case-insensitively).
- **Skips dotfiles/dotdirs** (anything starting with `.`) — hidden directories
  are not descended into either, so `.git` and friends are left completely alone.
- **Skips well-known project files** — `CLAUDE.md`, `README.md`, `HANDOFF.md`
  (case-insensitive).
- **Folders recurse fully** and the folder itself is renamed too, done
  **bottom-up** so child paths stay valid throughout the walk.

### Usage

```sh
   kebabify [options] PATH [PATH ...]
```

| Flag | Effect |
|------|--------|
| `PATH ...` | one or more files/folders to rename (required) |
| `-l, --limit N` | word-truncation length threshold (default: `20`) |
| `-n, --dry-run` | print planned renames without changing anything |
| `-R, --no-recurse` | for a folder, rename only the folder, not its contents |

### Examples

```sh
   kebabify -n .              # preview renaming everything here, incl. this folder
   kebabify ~/music/album     # rename a folder and its contents
   kebabify -R ~/music/album  # rename just the folder, leave contents alone
   kebabify *.mp3             # let the shell pick the targets
```

Note that `kebabify .` renames the current directory too. Your shell follows the
inode, so nothing breaks, but the prompt shows the old name until you `cd .`.
Passing no path at all is an error rather than an implicit `.` — a no-argument
command that recursively renames your whole working tree is a bad typo to have.

## `lxc` - Disposable Arch Container
Spin up a throwaway Arch LXC container, drop into a shell, and automatically destroy it on exit. Optionally bind-mount a host directory (read-only) — handy for testing this setup against your real repo without risking it:

```bash
   lxc                           # Ephemeral container named "archtest"
   lxc dotfiles-test ~/linux     # Mount ~/linux read-only for testing
```

## `mdv` - Markdown to PDF
Create a temporary PDF file in `/tmp` using `pandoc` and `weasyprint`. Display in Zathura then tear all the temp files down after the window is closed.

## `mdd` - Markdown Directory Formatter
Recursively converts directory contents to markdown format with syntax highlighting. Prints to `stdout` and copies to clipboard.

Great for sharing code context with AI tools:

```bash
   mdd /path/to/project
   mdd .  # Current directory
   mdd -n src  # print only, don't copy (also --nc)
```

## `music-viz` - Music Analysis for LLMs
Turn an audio file into pictures and a text report an LLM can "listen" to (a `uv run --script`,
dependencies install themselves):

```bash
   music-viz song.flac               # writes ./song-viz/
   music-viz song.flac -o out/ --no-separate
```

Outputs `overview.png` (waveform, loudness, spectrogram, chroma, melody, beats, brightness, stereo
width, with sections shaded), `spectrum.png`, `ssm.png` (self-similarity / form), `report.md`
(tempo, key, loudness, sections, chords, melody notes) and `stems/`. By default demucs splits off the
vocal first (~2 GB download on first run, then ~40 s/song on CPU) so the melody comes from the vocal
and the chords from the accompaniment.

## `ocr` - OCR Screen Selection
Select a region of the screen and extract text using Tesseract OCR (supports Polish and English). Text is copied to clipboard:

```bash
   ocr  # Select region, text is copied to clipboard
```

## `picker` - Color Picker
Pick a color from anywhere on screen using hyprpicker. Color is copied to clipboard in hex format:

```bash
   picker  # Click anywhere to pick color
```

## `screen-dimmer` - Screen Brightness Dimmer
Compiled utility for controlling screen brightness/dimming:

```bash
   screen-dimmer  # Run the screen dimmer utility
```

## `screenshot` - Screenshot to Clipboard
Take a screenshot of a selected region and copy directly to clipboard:

```bash
   screenshot  # Select region, image copied to clipboard
```

## `screenshot-with-window` - Screenshot with Annotation
Take a screenshot with satty annotation tool for markup before copying:

```bash
   screenshot-with-window  # Select region, annotate, then copy
```

## `screenshot-float` - Pin a Screenshot on Screen
Snipaste-style pin: capture a region and show it as a bare floating window (swayimg),
same size and spot as the capture. No overlay, no pan/zoom. Move with SUPER+drag, close with q/Esc.

```bash
   screenshot-float  # Select region, it stays pinned in place
```

## `tokens` - Token Counter
Count tokens in text or files using tiktoken (OpenAI's tokenizer):

```bash
   tokens file.txt        # Count tokens in file
   echo "text" | tokens   # Count tokens from stdin
```

## `vault-backup` - Vaultwarden to Bitwarden Mirror
Mirror the self-hosted Vaultwarden vault into a Bitwarden cloud account. It snapshots the cloud
item IDs, imports a fresh export, then deletes the snapshotted items, so the cloud vault is never
empty and a failed run can just be re-run.

```bash
   vault-backup --dry-run
   vault-backup
```
The master password comes from the keyring (`secret-tool store --label='vault-backup master password' service vault-backup type master-password`) or a prompt. A fresh login needs a TOTP code, so the first run must be interactive.

## `wallpaper` - hyprpaper picker

fzf over `~/.local/share/wallpapers` with a sixel preview (chafa). Moving through
the list sets the wallpaper live via `hyprctl hyprpaper`; Enter keeps it, Esc restores.

```bash
   wallpaper                     # browse
   wallpaper ~/downloads/x.jpg   # copy into assets/wallpapers, link it, browse with it on top
   WALLPAPER_FIT=contain wallpaper
```

Persistence: `hyprpaper.conf` loads `~/.local/share/wallpapers/current`, a symlink
the script repoints on Enter.

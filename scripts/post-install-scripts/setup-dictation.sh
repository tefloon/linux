#!/usr/bin/env bash
#
# setup-dictation.sh: everything bin/dictate needs besides the packages
# (whisper-cpp, ggml-vulkan, wtype, ollama-vulkan in install-packages.sh).
#
#   - Whisper model + VAD model in ~/.local/share/whisper, checked by SHA-256
#   - ollama.service enabled, the S1-mini cleanup model pulled
#   - whisper-server.service (user unit from dotfiles) enabled
#
# Safe to re-run: present models are only re-checked, not downloaded again.
# The Hyper_L key bindings and `dictate warm` at login live in the Hyprland config.

SUBSCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SUBSCRIPT_DIR/../status.sh"

MODEL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/whisper"
# name|url|sha256 (the hashes are Hugging Face's x-linked-etag, checked 2026-12-10)
MODELS=(
    "ggml-large-v3-turbo-q5_0.bin|https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo-q5_0.bin|394221709cd5ad1f40c46e6031ca61bce88931e6e088c188294c6d5a55ffa7e2"
    "ggml-silero-v5.1.2.bin|https://huggingface.co/ggml-org/whisper-vad/resolve/main/ggml-silero-v5.1.2.bin|29940d98d42b91fbd05ce489f3ecf7c72f0a42f027e4875919a28fb4c04ea2cf"
)
# Keep in step with DICTATE_CLEAN_MODEL's default in bin/dictate
CLEAN_MODEL="hf.co/superwhisper/s1-mini-GGUF:F16"
OLLAMA_URL="http://localhost:11434"

mkdir -p "$MODEL_DIR"

# --- Whisper models -----------------------------------------------------
for entry in "${MODELS[@]}"; do
    IFS='|' read -r name url sha <<< "$entry"
    file="$MODEL_DIR/$name"

    CURRENT_STEP_MESSAGE="Whisper model $name"
    status_msg
    if [[ -f "$file" ]] && echo "$sha  $file" | sha256sum -c --status; then
        status_skip "Already present"
        continue
    fi
    # Download next to the target and move into place only when the hash
    # matches, so an interrupted or corrupt download never looks finished
    if curl -fL --retry 3 -o "$file.part" "$url" >>"$LOG_FILE" 2>&1 \
       && echo "$sha  $file.part" | sha256sum -c --status; then
        mv "$file.part" "$file"
        status_ok
    else
        rm -f "$file.part"
        status_skip "Download failed or checksum mismatch: $url"
    fi
done

# --- ollama + cleanup model ---------------------------------------------
CURRENT_STEP_MESSAGE="Enabling ollama.service"
status_msg
if sudo systemctl enable --now ollama.service >>"$LOG_FILE" 2>&1; then
    status_ok
else
    status_skip "Could not enable ollama.service (sudo or package missing, see $LOG_FILE)"
fi

CURRENT_STEP_MESSAGE="Waiting for ollama"
status_msg
for _ in {1..30}; do
    curl -sf --max-time 2 "$OLLAMA_URL/api/version" >/dev/null && break
    sleep 1
done
if curl -sf --max-time 2 "$OLLAMA_URL/api/version" >/dev/null; then
    status_ok

    CURRENT_STEP_MESSAGE="Pulling $CLEAN_MODEL"
    status_msg
    if ollama pull "$CLEAN_MODEL" >>"$LOG_FILE" 2>&1; then
        status_ok
    else
        status_skip "Pull failed; dictate types raw Whisper text until it works"
    fi
else
    status_skip "ollama did not answer at $OLLAMA_URL; pull $CLEAN_MODEL later"
fi

# --- whisper-server -----------------------------------------------------
CURRENT_STEP_MESSAGE="Enabling whisper-server.service (user)"
status_msg
systemctl --user daemon-reload 2>/dev/null
if systemctl --user enable --now whisper-server.service >>"$LOG_FILE" 2>&1; then
    status_ok
else
    status_skip "Could not enable it; dictate falls back to whisper-cli (slower)"
fi

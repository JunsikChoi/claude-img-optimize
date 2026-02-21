#!/usr/bin/env bash
set -euo pipefail

# img-optimize installer for Claude Code
# https://github.com/JunsikChoi/claude-img-optimize

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"
SKILL_DIR="${HOME}/.claude/skills/img-optimize"

echo "=== img-optimize installer ==="
echo ""

# 1. Install Pillow
echo "[1/3] Installing Pillow..."
if python3 -c "import PIL" 2>/dev/null; then
    echo "  Pillow already installed."
else
    pip install Pillow --quiet 2>/dev/null || pip3 install Pillow --quiet
    echo "  Pillow installed."
fi

# 2. Install CLI script
echo "[2/3] Installing img-optimize CLI..."
mkdir -p "$BIN_DIR"

if [ -f "$SCRIPT_DIR/scripts/img-optimize" ]; then
    cp "$SCRIPT_DIR/scripts/img-optimize" "$BIN_DIR/img-optimize"
else
    # Running from curl pipe — download the script
    echo "  Downloading script..."
    curl -fsSL "https://raw.githubusercontent.com/JunsikChoi/claude-img-optimize/main/scripts/img-optimize" \
        -o "$BIN_DIR/img-optimize"
fi
chmod +x "$BIN_DIR/img-optimize"
echo "  Installed to $BIN_DIR/img-optimize"

# 3. Install skill
echo "[3/3] Installing Claude Code skill..."
mkdir -p "$SKILL_DIR"

if [ -f "$SCRIPT_DIR/SKILL.md" ]; then
    cp "$SCRIPT_DIR/SKILL.md" "$SKILL_DIR/SKILL.md"
else
    curl -fsSL "https://raw.githubusercontent.com/JunsikChoi/claude-img-optimize/main/SKILL.md" \
        -o "$SKILL_DIR/SKILL.md"
fi
echo "  Installed to $SKILL_DIR/SKILL.md"

# 4. Check PATH
echo ""
if echo "$PATH" | tr ':' '\n' | grep -qx "$BIN_DIR"; then
    echo "Done! Run 'img-optimize --help' to verify."
else
    echo "Done! Add ~/.local/bin to your PATH:"
    echo ""
    echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
    echo ""
    echo "Then run 'img-optimize --help' to verify."
fi

# 5. Optional: Tesseract hint
echo ""
echo "[Optional] For OCR support, install Tesseract:"
echo "  Ubuntu/Debian: sudo apt install tesseract-ocr"
echo "  macOS:         brew install tesseract"

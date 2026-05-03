#!/usr/bin/env bash
# setup.sh — one-time setup for deepseek-worker
# Run once per machine. After this, all three tools are on your PATH.
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/bin"
VENV_DIR="$SCRIPT_DIR/.venv"

echo ""
echo "=== deepseek-worker setup ==="
echo ""

# ── 1. Python venv ──────────────────────────────────────────────────────────
echo "Setting up Python virtual environment..."
python3 -m venv "$VENV_DIR"
"$VENV_DIR/bin/pip" install -q --upgrade pip
"$VENV_DIR/bin/pip" install -q -r "$SCRIPT_DIR/requirements.txt"
echo "  ✓ venv ready at $VENV_DIR"
echo ""

# ── 2. ~/bin wrappers ────────────────────────────────────────────────────────
mkdir -p "$BIN_DIR"

for tool in ask-deepseek deepseek-write extract-chat; do
    TARGET="$BIN_DIR/$tool"
    cat > "$TARGET" << EOF
#!/usr/bin/env bash
exec "$VENV_DIR/bin/python3" "$SCRIPT_DIR/bin/$tool" "\$@"
EOF
    chmod +x "$TARGET"
    echo "  ✓ linked $TARGET"
done
echo ""

# ── 3. PATH check ────────────────────────────────────────────────────────────
if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
    echo "⚠️  $BIN_DIR is not on your PATH."
    echo "   Add this line to your ~/.zshrc or ~/.bashrc:"
    echo ""
    echo '     export PATH="$HOME/bin:$PATH"'
    echo ""
    echo "   Then run:  source ~/.zshrc"
    echo ""
fi

# ── 4. API key ───────────────────────────────────────────────────────────────
if [ -n "$DEEPSEEK_API_KEY" ]; then
    echo "  ✓ DEEPSEEK_API_KEY is already set."
else
    echo "DEEPSEEK_API_KEY is not set."
    echo ""
    echo "  Get your key at: https://platform.deepseek.com/api-keys"
    echo ""
    read -p "  Paste your DeepSeek API key (or press Enter to skip): " api_key
    if [ -n "$api_key" ]; then
        # Detect shell rc file
        if [ -f "$HOME/.zshrc" ]; then
            RC="$HOME/.zshrc"
        elif [ -f "$HOME/.bashrc" ]; then
            RC="$HOME/.bashrc"
        else
            RC="$HOME/.profile"
        fi
        echo "" >> "$RC"
        echo "export DEEPSEEK_API_KEY=\"$api_key\"" >> "$RC"
        echo ""
        echo "  ✓ Added DEEPSEEK_API_KEY to $RC"
        echo "    Run: source $RC"
    else
        echo "  Skipped. Remember to set it before using the tools:"
        echo "    export DEEPSEEK_API_KEY=your_key_here"
    fi
fi

echo ""
echo "=== Setup complete ==="
echo ""
echo "Next step: copy CLAUDE.md.snippet into your project's CLAUDE.md"
echo ""
echo "  cat CLAUDE.md.snippet >> /path/to/your/project/CLAUDE.md"
echo ""

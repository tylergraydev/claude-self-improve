#!/usr/bin/env bash
set -euo pipefail

# ============================================================================
# Claude Self-Improve Installer
# Sets up Turbo + custom self-improvement skills for Claude Code
# ============================================================================

TURBO_REPO="https://github.com/tobihagemann/turbo.git"
TURBO_DIR="$HOME/.turbo/repo"
SKILLS_DIR="$HOME/.claude/skills"
TURBO_CONFIG="$HOME/.turbo/config.json"
SELF_IMPROVE_REPO="${SELF_IMPROVE_REPO:-https://github.com/YOUR_USERNAME/claude-self-improve.git}"
SELF_IMPROVE_DIR="$HOME/.claude-self-improve"

# If running via curl pipe or from outside the repo, clone ourselves first
if [ ! -f "$(dirname "$0")/skills/nightly-optimize/SKILL.md" ] 2>/dev/null; then
    info "Bootstrapping: cloning claude-self-improve repo..."
    if [ -d "$SELF_IMPROVE_DIR" ]; then
        git -C "$SELF_IMPROVE_DIR" pull --ff-only 2>/dev/null || true
    else
        git clone "$SELF_IMPROVE_REPO" "$SELF_IMPROVE_DIR"
    fi
    SCRIPT_DIR="$SELF_IMPROVE_DIR"
else
    SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
fi

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()   { echo -e "${RED}[ERROR]${NC} $1"; }

# ============================================================================
# Pre-flight checks
# ============================================================================

echo ""
echo "============================================"
echo "  Claude Self-Improve Installer"
echo "============================================"
echo ""

# Check for git
if ! command -v git &> /dev/null; then
    err "git is required but not installed."
    exit 1
fi

# Check for Claude Code skills directory
mkdir -p "$SKILLS_DIR"

# ============================================================================
# Step 1: Clone or update Turbo
# ============================================================================

info "Step 1/7: Setting up Turbo..."

if [ -d "$TURBO_DIR" ]; then
    info "Turbo repo exists at $TURBO_DIR, pulling latest..."
    git -C "$TURBO_DIR" pull --ff-only 2>/dev/null || warn "Could not pull latest Turbo (offline or dirty state). Using existing."
    ok "Turbo updated."
else
    info "Cloning Turbo to $TURBO_DIR..."
    mkdir -p "$HOME/.turbo"
    git clone "$TURBO_REPO" "$TURBO_DIR"
    ok "Turbo cloned."
fi

# ============================================================================
# Step 2: Copy Turbo skills
# ============================================================================

info "Step 2/7: Copying Turbo skills to $SKILLS_DIR..."

TURBO_SKILL_COUNT=0
for skill_dir in "$TURBO_DIR"/skills/*/; do
    skill_name=$(basename "$skill_dir")
    if [ -d "$skill_dir" ]; then
        cp -r "$skill_dir" "$SKILLS_DIR/$skill_name"
        TURBO_SKILL_COUNT=$((TURBO_SKILL_COUNT + 1))
    fi
done

ok "Copied $TURBO_SKILL_COUNT Turbo skills."

# ============================================================================
# Step 3: Install custom skills
# ============================================================================

info "Step 3/7: Installing custom skills (nightly-optimize, learn)..."

for skill_dir in "$SCRIPT_DIR"/skills/*/; do
    skill_name=$(basename "$skill_dir")
    if [ -d "$skill_dir" ]; then
        cp -r "$skill_dir" "$SKILLS_DIR/$skill_name"
        info "  Installed: $skill_name"
    fi
done

ok "Custom skills installed."

# ============================================================================
# Step 4: Create Turbo config
# ============================================================================

info "Step 4/7: Creating Turbo config..."

if [ -f "$TURBO_CONFIG" ]; then
    warn "Config already exists at $TURBO_CONFIG, skipping."
else
    CURRENT_HEAD=$(git -C "$TURBO_DIR" rev-parse HEAD)
    cat > "$TURBO_CONFIG" << EOF
{
  "repoMode": "clone",
  "excludeSkills": [],
  "lastUpdateHead": "$CURRENT_HEAD",
  "configVersion": 1
}
EOF
    ok "Config created at $TURBO_CONFIG"
fi

# ============================================================================
# Step 5: Global gitignore for .turbo/
# ============================================================================

info "Step 5/7: Adding .turbo/ to global gitignore..."

GLOBAL_GITIGNORE="$HOME/.config/git/ignore"
mkdir -p "$(dirname "$GLOBAL_GITIGNORE")"

if [ -f "$GLOBAL_GITIGNORE" ] && grep -q "^\.turbo/$" "$GLOBAL_GITIGNORE" 2>/dev/null; then
    ok ".turbo/ already in global gitignore."
else
    echo '.turbo/' >> "$GLOBAL_GITIGNORE"
    ok "Added .turbo/ to $GLOBAL_GITIGNORE"
fi

# ============================================================================
# Step 6: Generate permissions.allow entries
# ============================================================================

info "Step 6/7: Generating permissions.allow entries..."

PERMS_FILE="$HOME/.claude-self-improve/permissions-to-add.txt"
echo "# Add these to the \"permissions.allow\" array in ~/.claude/settings.json" > "$PERMS_FILE"
echo "# You can do this manually or paste them in." >> "$PERMS_FILE"
echo "" >> "$PERMS_FILE"

for skill_dir in "$SKILLS_DIR"/*/; do
    skill_name=$(basename "$skill_dir")
    if [ -f "$skill_dir/SKILL.md" ]; then
        echo "\"Skill($skill_name)\"" >> "$PERMS_FILE"
    fi
done

ok "Permission entries written to $PERMS_FILE"
echo ""
warn "IMPORTANT: You need to add these to ~/.claude/settings.json"
warn "Run this to see the entries:"
echo ""
echo "  cat $PERMS_FILE"
echo ""

# ============================================================================
# Step 7: Optional - context tracking status line
# ============================================================================

info "Step 7/7: Context tracking..."

SETTINGS_FILE="$HOME/.claude/settings.json"

echo ""
echo "Would you like to add the context-tracking status line to Claude Code?"
echo "This shows remaining context percentage in your status bar."
echo ""
read -p "Add status line? [y/N] " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    if [ -f "$SETTINGS_FILE" ]; then
        # Check if statusLine already exists
        if grep -q "statusLine" "$SETTINGS_FILE" 2>/dev/null; then
            warn "statusLine already exists in settings.json, skipping."
        else
            warn "Please manually add this to your ~/.claude/settings.json:"
            echo ""
            cat << 'STATUSEOF'
  "statusLine": {
    "type": "command",
    "command": "jq -r '\"\\(.context_window.remaining_percentage | floor)% context left\"'"
  }
STATUSEOF
            echo ""
        fi
    else
        warn "$SETTINGS_FILE not found. Create it or add the statusLine config manually."
    fi
else
    info "Skipped status line setup."
fi

# ============================================================================
# Done
# ============================================================================

echo ""
echo "============================================"
echo -e "  ${GREEN}Installation Complete!${NC}"
echo "============================================"
echo ""
echo "  Turbo skills:  $TURBO_SKILL_COUNT installed"
echo "  Custom skills: nightly-optimize, learn"
echo "  Turbo repo:    $TURBO_DIR"
echo "  Skills dir:    $SKILLS_DIR"
echo ""
echo "  Next steps:"
echo "  1. Add permissions from: $PERMS_FILE"
echo "  2. Open Claude Code in any project"
echo "  3. Run /learn at the end of each session"
echo "  4. Run /nightly-optimize to improve a skill overnight"
echo ""
echo "  To update Turbo later: /update-turbo in Claude Code"
echo "  To update custom skills: re-run this installer"
echo ""

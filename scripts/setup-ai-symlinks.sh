#!/bin/bash

set -euo pipefail

# AI configuration symlinks
SOURCE_AGENTS="$HOME/.ai/AGENTS.md"
SOURCE_COMMANDS="$HOME/.ai/commands"
SOURCE_SKILLS="$HOME/.ai/skills"

# Validate source files exist
[[ ! -f "$SOURCE_AGENTS" ]] && { echo "錯誤: $SOURCE_AGENTS 不存在"; exit 1; }
[[ ! -d "$SOURCE_COMMANDS" ]] && { echo "錯誤: $SOURCE_COMMANDS 不存在"; exit 1; }
[[ ! -d "$SOURCE_SKILLS" ]] && { echo "錯誤: $SOURCE_SKILLS 不存在"; exit 1; }

# Ensure target directories exist
mkdir -p "$HOME/.cursor" "$HOME/.cursor/rules" "$HOME/.claude" "$HOME/.codex"

# Remove existing symlinks/files to avoid conflicts
rm -f "$HOME/.cursor/AGENTS.md"
rm -f "$HOME/.claude/CLAUDE.md"
rm -f "$HOME/.codex/AGENTS.md"
rm -f "$HOME/.claude/commands"
rm -f "$HOME/.codex/commands"
rm -f "$HOME/.claude/skills"
rm -f "$HOME/.codex/skills"

# Symlink AGENTS.md
ln -sf "$SOURCE_AGENTS" "$HOME/.cursor/AGENTS.md"
ln -sf "$SOURCE_AGENTS" "$HOME/.claude/CLAUDE.md"
ln -sf "$SOURCE_AGENTS" "$HOME/.codex/AGENTS.md"

# Symlink commands directory
ln -sf "$SOURCE_COMMANDS" "$HOME/.claude/commands"
ln -sf "$SOURCE_COMMANDS" "$HOME/.codex/commands"

# Symlink skills directory
ln -sf "$SOURCE_SKILLS" "$HOME/.claude/skills"
ln -sf "$SOURCE_SKILLS" "$HOME/.codex/skills"

# Create Cursor global rules file
cat > "$HOME/.cursor/rules/agents.mdc" << 'EOF'
---
description: Global agent rules from AGENTS.md
alwaysApply: true
---

MUST READ: @~/.cursor/AGENTS.md
EOF

# Verify all symlinks are created correctly
echo ""
echo "驗證符號連結..."

VERIFY_FAILED=0

check_symlink() {
    local link_path="$1"
    local expected_target="$2"
    local link_name="$3"

    if [[ ! -L "$link_path" ]]; then
        echo "✗ $link_name: 不是符號連結"
        VERIFY_FAILED=1
        return
    fi

    local actual_target=$(readlink "$link_path")
    if [[ "$actual_target" != "$expected_target" ]]; then
        echo "✗ $link_name: 目標錯誤"
        echo "  預期: $expected_target"
        echo "  實際: $actual_target"
        VERIFY_FAILED=1
        return
    fi

    echo "✓ $link_name → $actual_target"
}

check_symlink "$HOME/.cursor/AGENTS.md" "$SOURCE_AGENTS" ".cursor/AGENTS.md"
check_symlink "$HOME/.claude/CLAUDE.md" "$SOURCE_AGENTS" ".claude/CLAUDE.md"
check_symlink "$HOME/.codex/AGENTS.md" "$SOURCE_AGENTS" ".codex/AGENTS.md"
check_symlink "$HOME/.claude/commands" "$SOURCE_COMMANDS" ".claude/commands"
check_symlink "$HOME/.codex/commands" "$SOURCE_COMMANDS" ".codex/commands"
check_symlink "$HOME/.claude/skills" "$SOURCE_SKILLS" ".claude/skills"
check_symlink "$HOME/.codex/skills" "$SOURCE_SKILLS" ".codex/skills"

# Verify Cursor rules file
if [[ -f "$HOME/.cursor/rules/agents.mdc" ]]; then
    echo "✓ .cursor/rules/agents.mdc 已創建"
else
    echo "✗ .cursor/rules/agents.mdc: 創建失敗"
    VERIFY_FAILED=1
fi

echo ""
if [[ $VERIFY_FAILED -eq 0 ]]; then
    echo "✓ 所有符號連結驗證通過"
    exit 0
else
    echo "✗ 部分符號連結建立失敗"
    exit 1
fi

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
mkdir -p "$HOME/.cursor" "$HOME/.claude" "$HOME/.codex"

# Track skipped items for final report
SKIPPED_ITEMS=()

# Interactive handler for existing paths
handle_existing_path() {
    local target_path="$1"
    local source_path="$2"
    local display_name="${target_path/#$HOME/~}"
    
    # If target doesn't exist, create symlink directly
    if [[ ! -e "$target_path" && ! -L "$target_path" ]]; then
        ln -sf "$source_path" "$target_path"
        return 0
    fi
    
    # If already a symlink, remove and recreate
    if [[ -L "$target_path" ]]; then
        rm -f "$target_path"
        ln -sf "$source_path" "$target_path"
        return 0
    fi
    
    # Real file/directory exists - ask user
    echo ""
    echo "⚠️  $display_name 已存在 (非 symlink)"
    if [[ -d "$target_path" ]]; then
        echo "   類型: 目錄"
    else
        echo "   類型: 檔案"
    fi
    
    while true; do
        echo -n "   選擇: (b)ackup 並建立 symlink / (s)kip 跳過 / (o)verwrite 覆蓋: "
        read -r choice
        
        case "$choice" in
            b|B)
                local timestamp=$(date +%Y%m%d_%H%M%S)
                local backup_path="${target_path}.backup-${timestamp}"
                mv "$target_path" "$backup_path"
                ln -sf "$source_path" "$target_path"
                echo "   ✓ 已備份至: ${backup_path/#$HOME/~}"
                return 0
                ;;
            s|S)
                SKIPPED_ITEMS+=("$display_name")
                echo "   ⊘ 已跳過"
                return 1
                ;;
            o|O)
                echo "   ⚠️  即將刪除原有內容..."
                rm -rf "$target_path"
                ln -sf "$source_path" "$target_path"
                echo "   ✓ 已覆蓋並建立 symlink"
                return 0
                ;;
            *)
                echo "   無效選項，請輸入 b、s 或 o"
                ;;
        esac
    done
}

# Handle AGENTS.md symlinks
handle_existing_path "$HOME/.cursor/AGENTS.md" "$SOURCE_AGENTS"
handle_existing_path "$HOME/.claude/CLAUDE.md" "$SOURCE_AGENTS"
handle_existing_path "$HOME/.codex/AGENTS.md" "$SOURCE_AGENTS"

# Handle commands directory symlinks
handle_existing_path "$HOME/.claude/commands" "$SOURCE_COMMANDS"
handle_existing_path "$HOME/.codex/commands" "$SOURCE_COMMANDS"

# Handle skills directory symlinks
handle_existing_path "$HOME/.claude/skills" "$SOURCE_SKILLS"
handle_existing_path "$HOME/.codex/skills" "$SOURCE_SKILLS"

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

echo ""

# Report skipped items
if [[ ${#SKIPPED_ITEMS[@]} -gt 0 ]]; then
    echo ""
    echo "⚠️  以下項目已跳過："
    for item in "${SKIPPED_ITEMS[@]}"; do
        echo "   - $item"
    done
fi

echo ""
if [[ $VERIFY_FAILED -eq 0 ]]; then
    echo "✓ 所有符號連結驗證通過"
    exit 0
else
    echo "✗ 部分符號連結建立失敗"
    exit 1
fi

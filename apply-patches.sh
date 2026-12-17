#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOP_DIR="$(cd "$SCRIPT_DIR/../../.." && pwd)"

apply_patch() {
    local repo_rel="$1"
    local patch_file="$SCRIPT_DIR/patches/$2"
    local repo_dir="$TOP_DIR/$repo_rel"

    if [ ! -d "$repo_dir" ]; then
        echo "[SKIP] $repo_rel not found"
        return 0
    fi

    if git -C "$repo_dir" apply --reverse --check "$patch_file" >/dev/null 2>&1; then
        echo "[OK] Already applied: $2 -> $repo_rel"
    elif git -C "$repo_dir" apply --check "$patch_file" >/dev/null 2>&1; then
        git -C "$repo_dir" apply "$patch_file"
        echo "[APPLIED] $2 -> $repo_rel"
    else
        echo "[FAIL] Could not apply $2 -> $repo_rel"
        return 1
    fi
}

apply_patch "system/vold" "system_vold-fscrypt-v1-legacy-keyring.patch"
apply_patch "system/sepolicy" "system_sepolicy-hal_hwcrypto_default-board-api.patch"

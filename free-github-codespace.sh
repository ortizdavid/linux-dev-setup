#!/usr/bin/env bash
set -u

INSTALL_DIR="${HOME}/.local/bin"
TARGET_BIN="${INSTALL_DIR}/free-codespace"
SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}" 2>/dev/null || readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"

# Self-install into ~/.local/bin if running from another location (e.g., cloned repo)
if [ "${SCRIPT_PATH}" != "${TARGET_BIN}" ] && [ -f "${SCRIPT_PATH}" ]; then
    echo "=== Installing free-codespace globally ==="
    mkdir -p "${INSTALL_DIR}"
    cp "${SCRIPT_PATH}" "${TARGET_BIN}"
    chmod +x "${TARGET_BIN}"

    if [ -f "${HOME}/.bashrc" ]; then
        grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "${HOME}/.bashrc" || \
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> "${HOME}/.bashrc"
    fi

    echo "-> Installed to ${TARGET_BIN}"
    echo "-> Run 'source ~/.bashrc' once (or open a new terminal) to use 'free-codespace' from anywhere."
    echo ""
fi

echo "=== Cleaning Codespace caches and temporary files ==="

# PHP / Composer
if command -v composer >/dev/null 2>&1; then
    echo "-> Clearing Composer cache..."
    composer clear-cache 2>/dev/null || true
fi

# Node.js / npm / yarn / pnpm (keeps project node_modules intact)
if command -v npm >/dev/null 2>&1; then
    echo "-> Cleaning npm cache..."
    npm cache clean --force 2>/dev/null || true
fi

if command -v yarn >/dev/null 2>&1; then
    echo "-> Cleaning Yarn cache..."
    yarn cache clean 2>/dev/null || true
fi

if command -v pnpm >/dev/null 2>&1; then
    echo "-> Pruning pnpm store..."
    pnpm store prune 2>/dev/null || true
fi

# User and VS Code Server caches
echo "-> Clearing user and VS Code VSIX extension caches..."
rm -rf "${HOME}/.cache/"* "${HOME}/.vscode-remote/data/CachedExtensionVSIXs/"* 2>/dev/null || true

# Python / pip
if command -v pip >/dev/null 2>&1; then
    echo "-> Purging pip cache..."
    pip cache purge 2>/dev/null || true
fi

# .NET / NuGet
if command -v dotnet >/dev/null 2>&1; then
    echo "-> Clearing local NuGet/.NET caches..."
    dotnet nuget locals all --clear 2>/dev/null || true
fi

# Go (keeps -modcache intact to avoid re-downloading modules)
if command -v go >/dev/null 2>&1; then
    echo "-> Cleaning Go build cache..."
    go clean -cache 2>/dev/null || true
fi

# System temporary files
echo "-> Cleaning /tmp and /var/tmp..."
sudo rm -rf /tmp/* /var/tmp/* 2>/dev/null || true

# Docker (removes only stopped containers; preserves images and volumes)
if command -v docker >/dev/null 2>&1; then
    echo "-> Pruning stopped Docker containers..."
    docker container prune -f 2>/dev/null || true

    echo ""
    echo "=== Preserved Docker volumes ==="
    docker volume ls 2>/dev/null || true
fi

echo ""
echo "=== Current disk space ==="
df -h / /workspaces 2>/dev/null || df -h /

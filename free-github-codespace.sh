#!/usr/bin/env bash
set -u

INSTALL_DIR="${HOME}/.local/bin"
TARGET_BIN="${INSTALL_DIR}/free-codespace"
GLOBAL_LINK="/usr/local/bin/free-codespace"
SCRIPT_PATH="$(realpath "${BASH_SOURCE[0]}" 2>/dev/null || readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"

# Self-install globally if running from another location (e.g., cloned repo)
if [ "${SCRIPT_PATH}" != "${TARGET_BIN}" ] && [ "${SCRIPT_PATH}" != "${GLOBAL_LINK}" ] && [ -f "${SCRIPT_PATH}" ]; then
    echo "=== Installing free-codespace globally ==="
    mkdir -p "${INSTALL_DIR}"
    cp "${SCRIPT_PATH}" "${TARGET_BIN}"
    chmod +x "${TARGET_BIN}"

    if [ -f "${HOME}/.bashrc" ]; then
        grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "${HOME}/.bashrc" || \
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> "${HOME}/.bashrc"
    fi

    if command -v sudo >/dev/null 2>&1; then
        sudo ln -sf "${TARGET_BIN}" "${GLOBAL_LINK}" 2>/dev/null || true
    fi

    sleep 1
    echo "-> Installed to ${TARGET_BIN} (and linked at ${GLOBAL_LINK})"
    echo "-> 'free-codespace' is ready to use immediately from any directory."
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

# Java / Gradle / Maven (preserves ~/.m2/repository)
if [ -d "${HOME}/.gradle" ]; then
    echo "-> Cleaning Gradle caches and daemon logs..."
    rm -rf "${HOME}/.gradle/caches/"* "${HOME}/.gradle/daemon/"* 2>/dev/null || true
fi

if [ -d "${HOME}/.m2" ]; then
    echo "-> Cleaning Maven temporary cache files..."
    find "${HOME}/.m2/repository" -type f \( -name "*.lastUpdated" -o -name "_remote.repositories" \) -delete 2>/dev/null || true
fi

# User and VS Code Server caches (including obsolete extensions and /vscode/serverCache)
echo "-> Clearing user and VS Code Server caches..."
rm -rf "${HOME}/.cache/"* \
       "${HOME}/.vscode-remote/data/CachedExtensionVSIXs/"* \
       "${HOME}/.vscode-remote/extensions/.obsolete" \
       /vscode/serverCache/* 2>/dev/null || true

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

# System temporary files and apt package archives
echo "-> Cleaning /tmp, /var/tmp, and apt archives..."
sudo rm -rf /tmp/* /var/tmp/* 2>/dev/null || true
if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get clean 2>/dev/null || true
    sudo apt-get autoremove -y 2>/dev/null || true
fi

# Docker (removes stopped containers and build cache; preserves images and volumes)
if command -v docker >/dev/null 2>&1; then
    echo "-> Pruning stopped Docker containers and build cache..."
    docker container prune -f 2>/dev/null || true
    docker builder prune -a -f 2>/dev/null || true

    echo ""
    echo "=== Preserved Docker volumes ==="
    docker volume ls 2>/dev/null || true
fi

echo ""
echo "=== Current disk space ==="
df -h / /workspaces 2>/dev/null || df -h /

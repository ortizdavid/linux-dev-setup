#!/usr/bin/env bash
set -u

echo "=== Limpando caches e arquivos temporários do Codespace ==="

# PHP / Composer
if command -v composer >/dev/null 2>&1; then
    echo "-> Limpando cache do Composer..."
    composer clear-cache 2>/dev/null || true
fi

# Caches do usuário e VS Code Server
echo "-> Limpando caches de usuário e extensões VSIX..."
rm -rf "${HOME}/.cache/"* "${HOME}/.vscode-remote/data/CachedExtensionVSIXs/"* 2>/dev/null || true

# Python / pip
if command -v pip >/dev/null 2>&1; then
    echo "-> Limpando cache do pip..."
    pip cache purge 2>/dev/null || true
fi

# .NET / NuGet
if command -v dotnet >/dev/null 2>&1; then
    echo "-> Limpando caches locais do NuGet/.NET..."
    dotnet nuget locals all --clear 2>/dev/null || true
fi

# Go (mantém -modcache intacto para evitar redownload de dependências)
if command -v go >/dev/null 2>&1; then
    echo "-> Limpando build cache do Go..."
    go clean -cache 2>/dev/null || true
fi

# Arquivos temporários do sistema
echo "-> Limpando /tmp e /var/tmp..."
sudo rm -rf /tmp/* /var/tmp/* 2>/dev/null || true

# Docker (remove apenas containers parados; preserva imagens e volumes)
if command -v docker >/dev/null 2>&1; then
    echo "-> Removendo containers parados..."
    docker container prune -f 2>/dev/null || true

    echo ""
    echo "=== Volumes Docker preservados ==="
    docker volume ls 2>/dev/null || true
fi

echo ""
echo "=== Espaço em disco atual ==="
df -h / /workspaces 2>/dev/null || df -h /

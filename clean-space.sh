cat << 'EOF' > clean-space.sh
#!/bin/bash

echo "==> Cleaning Docker system caches and unused images..."
docker system prune -a --volumes -f
docker builder prune -a -f

echo "==> Cleaning npm caches..."
npm cache clean --force

echo "==> Cleaning VS Code remote server extensions and local caches..."
rm -rf ~/.vscode-remote/extensions/.obsolete ~/.cache/* /vscode/serverCache/* ~/.npm/_cacache 2>/dev/null || true

echo "==> Cleaning package manager archives..."
sudo apt-get clean
sudo apt-get autoremove -y

echo "==> Current Disk Space Status:"
df -h /

echo "✨ Cleanup complete!"
EOF

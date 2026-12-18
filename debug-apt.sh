#!/bin/bash
# Ejecutar en la VM: bash debug-apt.sh

echo "=== 1. Verificar .sources instalado ==="
cat /etc/apt/sources.list.d/kebianos-apt.sources 2>/dev/null || echo "NO EXISTE"

echo -e "\n=== 2. Verificar keyring ==="
ls -la /usr/share/keyrings/kebianos-apt.gpg 2>/dev/null || echo "NO EXISTE"

echo -e "\n=== 3. Limpiar TODO ==="
sudo rm -rf /var/lib/apt/lists/*
sudo rm -rf /var/cache/apt/archives/partial/*
sudo apt clean

echo -e "\n=== 4. Probar descarga directa ==="
echo "--- InRelease ---"
curl -s https://kebianos.github.io/kebianos-apt/dists/penguin/InRelease | head -20
echo -e "\n--- Packages ---"
curl -s https://kebianos.github.io/kebianos-apt/dists/penguin/main/binary-all/Packages

echo -e "\n=== 5. Verificar hashes locales vs remotos ==="
REMOTE_PKG_SHA256=$(curl -s https://kebianos.github.io/kebianos-apt/dists/penguin/main/binary-all/Packages | sha256sum | cut -d' ' -f1)
REMOTE_PKG_GZ_SHA256=$(curl -s https://kebianos.github.io/kebianos-apt/dists/penguin/main/binary-all/Packages.gz | sha256sum | cut -d' ' -f1)
RELEASE_PKG_SHA256=$(curl -s https://kebianos.github.io/kebianos-apt/dists/penguin/InRelease | grep -A1 "SHA256:" | tail -1 | awk '{print $1}')
RELEASE_PKG_GZ_SHA256=$(curl -s https://kebianos.github.io/kebianos-apt/dists/penguin/InRelease | grep -A2 "SHA256:" | tail -1 | awk '{print $1}')

echo "Packages sha256:      $REMOTE_PKG_SHA256"
echo "InRelease dice:       $RELEASE_PKG_SHA256"
echo "Packages.gz sha256:   $REMOTE_PKG_GZ_SHA256"
echo "InRelease dice:       $RELEASE_PKG_GZ_SHA256"

echo -e "\n=== 6. apt update con debug ==="
sudo apt update -o Debug::Acquire::http=true 2>&1 | grep -E "kebianos|GET|200|404|Hash|Release|Fail|Error" | head -40
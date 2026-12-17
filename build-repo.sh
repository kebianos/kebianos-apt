#!/bin/bash
# Replica el workflow de GitHub Actions localmente
# Uso: ./build-repo.sh [GPG_KEY_ID]

set -euo pipefail

REPO_DIR="/home/daniel/Documentos/Proyecto predeterminado/kebianos-apt"
GPG_KEY_ID="${1:-A7804D659121CD71}"

cd "$REPO_DIR"

echo "=== Limpiando builds anteriores ==="
rm -rf dists/penguin

echo "=== Generando Packages y Packages.gz ==="
mkdir -p dists/penguin/main/binary-all

# Generar Packages manualmente (evita depender de dpkg-scanpackages)
DEB_FILE=$(ls pool/main/*.deb | head -1)
DEB_SIZE=$(wc -c < "$DEB_FILE")
DEB_MD5=$(md5sum "$DEB_FILE" | cut -d' ' -f1)
DEB_SHA1=$(sha1sum "$DEB_FILE" | cut -d' ' -f1)
DEB_SHA256=$(sha256sum "$DEB_FILE" | cut -d' ' -f1)
DEB_FILENAME=$(basename "$DEB_FILE")

cat > dists/penguin/main/binary-all/Packages <<EOF
Package: kebianos-apt-repo
Version: 1.0.0
Architecture: all
Maintainer: KebianOS Developers <dev@kebianos.org>
Installed-Size: 21
Depends: gpg
Filename: pool/main/$DEB_FILENAME
Size: $DEB_SIZE
MD5sum: $DEB_MD5
SHA1: $DEB_SHA1
SHA256: $DEB_SHA256
Section: admin
Priority: optional
Homepage: https://github.com/kebianos/kebianos-apt
Description: APT repository configuration for KebianOS
 This package configures the KebianOS APT repository by installing
 the repository source list and the GPG verification key.
 .
 The repository provides KebianOS-specific packages for Debian-based
 distributions.

EOF
gzip -9c dists/penguin/main/binary-all/Packages > dists/penguin/main/binary-all/Packages.gz

echo "=== Generando Release con hashes ==="
cd dists/penguin

md5_packages=$(md5sum main/binary-all/Packages | cut -d' ' -f1)
size_packages=$(wc -c < main/binary-all/Packages)
md5_packages_gz=$(md5sum main/binary-all/Packages.gz | cut -d' ' -f1)
size_packages_gz=$(wc -c < main/binary-all/Packages.gz)

sha256_packages=$(sha256sum main/binary-all/Packages | cut -d' ' -f1)
sha256_packages_gz=$(sha256sum main/binary-all/Packages.gz | cut -d' ' -f1)

sha512_packages=$(sha512sum main/binary-all/Packages | cut -d' ' -f1)
sha512_packages_gz=$(sha512sum main/binary-all/Packages.gz | cut -d' ' -f1)

cat > Release <<EOF
Origin: KebianOS
Label: KebianOS APT Repository
Suite: penguin
Codename: penguin
Version: 1.0
Architectures: all
Components: main
Description: Official KebianOS APT repository
Date: $(date -Ru)

MD5Sum:
 $md5_packages $size_packages main/binary-all/Packages
 $md5_packages_gz $size_packages_gz main/binary-all/Packages.gz

SHA256:
 $sha256_packages $size_packages main/binary-all/Packages
 $sha256_packages_gz $size_packages_gz main/binary-all/Packages.gz

SHA512:
 $sha512_packages $size_packages main/binary-all/Packages
 $sha512_packages_gz $size_packages_gz main/binary-all/Packages.gz
EOF

echo "=== Firmando InRelease y Release.gpg ==="
gpg --batch --pinentry-mode loopback --default-key "$GPG_KEY_ID" --digest-algo SHA256 --clearsign -o InRelease Release
gpg --batch --pinentry-mode loopback --default-key "$GPG_KEY_ID" -abs -o Release.gpg Release

echo "=== Exportando clave pública ==="
cd "$REPO_DIR"
gpg --export -a "$GPG_KEY_ID" > key.gpg

echo "=== Verificando firmas ==="
gpg --verify dists/penguin/Release.gpg dists/penguin/Release
gpg --verify dists/penguin/InRelease

echo ""
echo "=== DONE ==="
echo "Repo listo en: $REPO_DIR"
echo "Para servir localmente: cd $REPO_DIR && python3 -m http.server 8000"
echo "Luego en /etc/apt/sources.list.d/kebianos.sources:"
echo "  Types: deb"
echo "  URIs: http://localhost:8000"
echo "  Suites: penguin"
echo "  Components: main"
echo "  Architectures: all"
echo "  Signed-By: /usr/share/keyrings/kebianos-apt.gpg"
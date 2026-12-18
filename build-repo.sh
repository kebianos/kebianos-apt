#!/usr/bin/env bash
# Genera y firma el repositorio APT de KebianOS.
# Uso: ./build-repo.sh [ID_O_HUELLA_GPG]
# Ejecutar desde cualquier directorio; se usa la carpeta del script.

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GPG_KEY_ID="${1:-A7804D659121CD71}"
DIST_DIR="$REPO_DIR/dists/penguin"
INDEX_DIR="$DIST_DIR/main/binary-all"

cd "$REPO_DIR"

# Comprobar dependencias antes de borrar los índices anteriores.
for cmd in dpkg-scanpackages gzip gpg md5sum sha256sum sha512sum wc date; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: falta el comando $cmd" >&2
        exit 1
    fi
done

if [[ ! -d pool/main ]]; then
    echo "ERROR: no existe pool/main/" >&2
    exit 1
fi

if ! find pool/main -type f -name '*.deb' -print -quit | grep -q .; then
    echo "ERROR: no hay paquetes .deb en pool/main/" >&2
    exit 1
fi

if ! gpg --list-secret-keys "$GPG_KEY_ID" >/dev/null 2>&1; then
    echo "ERROR: no encuentro la clave privada GPG $GPG_KEY_ID" >&2
    exit 1
fi

echo "=== Generando índices ==="
rm -rf -- "$DIST_DIR"
mkdir -p "$INDEX_DIR"

# --multiversion incluye todas las versiones presentes.
# Filename queda relativo a la raíz del repositorio: pool/main/...
dpkg-scanpackages --multiversion --arch all pool/main /dev/null \
    > "$INDEX_DIR/Packages"

if [[ ! -s "$INDEX_DIR/Packages" ]]; then
    echo "ERROR: Packages quedó vacío. Revisa la arquitectura de los .deb." >&2
    exit 1
fi

# -n evita guardar el nombre y la fecha del archivo dentro del gzip.
gzip -n -9 -c "$INDEX_DIR/Packages" > "$INDEX_DIR/Packages.gz"

echo "=== Generando Release ==="
cd "$DIST_DIR"

# No añadir líneas vacías entre los campos de Release.
{
    cat <<EOF
Origin: KebianOS
Label: KebianOS APT Repository
Suite: penguin
Codename: penguin
Version: 1.0
Architectures: all
Components: main
Description: Official KebianOS APT repository
Date: $(LC_ALL=C date -Ru)
EOF

    for algorithm in MD5Sum SHA256 SHA512; do
        printf '%s:\n' "$algorithm"

        case "$algorithm" in
            MD5Sum) hash_cmd=md5sum ;;
            SHA256) hash_cmd=sha256sum ;;
            SHA512) hash_cmd=sha512sum ;;
        esac

        for file in main/binary-all/Packages main/binary-all/Packages.gz; do
            hash="$("$hash_cmd" "$file")"
            hash="${hash%% *}"
            size="$(wc -c < "$file")"
            printf ' %s %s %s\n' "$hash" "$size" "$file"
        done
    done
} > Release

echo "=== Firmando Release ==="
gpg --batch --yes --local-user "$GPG_KEY_ID" --digest-algo SHA256 \
    --clearsign --output InRelease Release

gpg --batch --yes --local-user "$GPG_KEY_ID" --digest-algo SHA256 \
    --armor --detach-sign --output Release.gpg Release

echo "=== Exportando clave pública ==="
gpg --batch --yes --armor --export "$GPG_KEY_ID" > "$REPO_DIR/key.gpg"

echo "=== Verificando firmas ==="
gpg --verify Release.gpg Release
gpg --verify InRelease

echo "=== Listo ==="
echo "Repositorio: $REPO_DIR"
echo "Revisa los cambios antes de subirlos a GitHub."

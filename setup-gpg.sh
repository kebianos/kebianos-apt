#!/bin/bash
# Script para generar clave GPG y configurar GitHub Secrets
# Ejecutar LOCALMENTE (no en CI)

set -euo pipefail

KEY_NAME="KebianOS Archive"
KEY_EMAIL="danny.mg302@gmail.com"
KEY_PASSPHRASE="${1:-}"  # Opcional: pasar passphrase como argumento

echo "=== Generando clave GPG para $KEY_NAME ==="

if [ -z "$KEY_PASSPHRASE" ]; then
    read -s -p "Introduce passphrase para la clave GPG: " KEY_PASSPHRASE
    echo
    read -s -p "Confirma passphrase: " KEY_PASSPHRASE2
    echo
    if [ "$KEY_PASSPHRASE" != "$KEY_PASSPHRASE2" ]; then
        echo "❌ Las passphrases no coinciden"
        exit 1
    fi
fi

# Generar clave
cat > /tmp/gpg-gen-key <<EOF
%no-protection
Key-Type: RSA
Key-Length: 4096
Subkey-Type: RSA
Subkey-Length: 4096
Name-Real: $KEY_NAME
Name-Email: $KEY_EMAIL
Expire-Date: 0
Passphrase: $KEY_PASSPHRASE
%commit
EOF

gpg --batch --generate-key /tmp/gpg-gen-key
rm /tmp/gpg-gen-key

# Obtener key ID
KEY_ID=$(gpg --list-secret-keys --with-colons "$KEY_EMAIL" | awk -F: '/^sec/ {print $5}' | head -1)
echo "✅ Clave generada: $KEY_ID"

# Exportar clave privada (para GitHub Secret GPG_PRIVATE_KEY)
gpg --export-secret-keys --armor "$KEY_ID" > private.key
echo "📄 Clave privada guardada en: private.key"
echo "   → Copia su contenido a GitHub Secret: GPG_PRIVATE_KEY"

# Exportar clave pública (para usuarios + GitHub Pages)
gpg --export --armor "$KEY_ID" > public.key
echo "📄 Clave pública guardada en: public.key"
echo "   → Copia a kebianos-apt/kebianos-archive-keyring.gpg y haz commit"

# Exportar passphrase (para GitHub Secret GPG_PASSPHRASE)
echo "$KEY_PASSPHRASE" > passphrase.txt
echo "📄 Passphrase guardada en: passphrase.txt"
echo "   → Copia su contenido a GitHub Secret: GPG_PASSPHRASE"

echo ""
echo "=== PRÓXIMOS PASOS ==="
echo "1. Ve a: https://github.com/kebianos/kebianos-apt/settings/secrets/actions"
echo "2. Añade 2 secrets:"
echo "   - GPG_PRIVATE_KEY  (contenido de private.key)"
echo "   - GPG_PASSPHRASE   (contenido de passphrase.txt)"
echo ""
echo "3. Copia public.key a kebianos-apt/kebianos-archive-keyring.gpg:"
echo "   cp public.key kebianos-archive-keyring.gpg"
echo "   git add kebianos-archive-keyring.gpg && git commit -m 'Add GPG public key' && git push"
echo ""
echo "4. ¡Borrar archivos temporales!"
echo "   shred -u private.key public.key passphrase.txt"
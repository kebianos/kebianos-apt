# KebianOS APT Repository (Manual .deb Publishing)

Repositorio APT simple: **tú pones los .deb en `manual-debs/`, haces push, y el workflow genera metadatos, firma y publica en GitHub Pages**.

## 📦 Paquetes disponibles

| Paquete | Descripción |
|---------|-------------|
| `kebianos-archive-keyring` | **Instalador del repo** (clave GPG + sources.list) |
| `kebianos-desktop-common` | Meta-paquete KDE Plasma + apps para Kebian OS |
| `kebianos-meta-codecs` | Meta-paquete codecs multimedia (100% software libre) |

## 🚀 Instalación recomendada (para usuarios)

### Opción A: Paquete `kebianos-archive-keyring` (más fácil)

```bash
# 1. Descargar e instalar el paquete del repositorio
wget https://kebianos.github.io/kebianos-apt/pool/main/kebianos-archive-keyring_2026.12.13+kebianos0.0.1-1_all.deb
sudo apt install ./kebianos-archive-keyring_2026.12.13+kebianos0.0.1-1_all.deb

# 2. Actualizar e instalar paquetes de KebianOS
sudo apt update
sudo apt install kebianos-desktop-common kebianos-meta-codecs
```

> **Ventaja**: Instala clave GPG + sources.list automáticamente, usa formato moderno `.sources`.

---

### Opción B: Manual (clave + sources.list)

```bash
# 1. Clave GPG
wget -qO- https://kebianos.github.io/kebianos-apt/kebianos-archive-keyring.gpg | sudo gpg --dearmor -o /usr/share/keyrings/kebianos-archive-keyring.gpg

# 2. Repositorio (formato moderno .sources)
sudo tee /etc/apt/sources.list.d/kebianos.sources > /dev/null <<'EOF'
Types: deb
URIs: https://kebianos.github.io/kebianos-apt/
Suites: trixie
Components: main
Architectures: all amd64
Signed-By: /usr/share/keyrings/kebianos-archive-keyring.gpg
EOF

# 3. Actualizar e instalar
sudo apt update
sudo apt install kebianos-desktop-common kebianos-meta-codecs
```

---

### Opción C: Sin verificación GPG (solo testing)

```bash
echo "deb [trusted=yes] https://kebianos.github.io/kebianos-apt/ trixie main" | sudo tee /etc/apt/sources.list.d/kebianos.list
sudo apt update
sudo apt install kebianos-desktop-common kebianos-meta-codecs
```

---

## 🔧 Uso: Cómo añadir/actualizar paquetes (para desarrolladores)

```bash
# 1. Compila tus paquetes LOCALMENTE
cd kebianos-desktop-common && make build-clean
cd ../kebianos-meta-codecs && make build-clean
cd ../kebianos-archive-keyring && make build-clean

# 2. Copia los .deb a manual-debs/
cp kebianos-desktop-common/*.deb \
   kebianos-meta-codecs/*.deb \
   kebianos-archive-keyring/*.deb \
   kebianos-apt/manual-debs/

# 3. Commit y push
cd kebianos-apt
git add manual-debs/*.deb
git commit -m "Publish: desktop-common 2026.12.13+kebianos0.0.1-1, meta-codecs 2026.12.13+kebianos0.0.1-1, archive-keyring 2026.12.13+kebianos0.0.1-1"
git push
```

**El workflow hace todo automáticamente:**
1. Detecta `.deb` en `manual-debs/`
2. Genera `Packages.gz`, `Release`, `InRelease`, `Release.gpg`
3. Firma con GPG (si configuraste secrets)
4. Publica en GitHub Pages

---

## 🔐 Configurar firma GPG (opcional pero recomendado)

### Generar clave
```bash
gpg --full-generate-key
# RSA 4096, sin expiración, "KebianOS Archive <danny.mg302@gmail.com>"
```

### Exportar para GitHub Secrets
```bash
KEY_ID=$(gpg --list-secret-keys --with-colons "danny.mg302@gmail.com" | awk -F: '/^sec/ {print $5}' | head -1)
gpg --export-secret-keys --armor "$KEY_ID" > private.key
gpg --export --armor "$KEY_ID" > public.key
```

### En GitHub (repo `kebianos-apt` → Settings → Secrets → Actions)
| Secret | Valor |
|--------|-------|
| `GPG_PRIVATE_KEY` | `cat private.key` |
| `GPG_PASSPHRASE` | Tu passphrase |

### Publicar clave pública en el repo
```bash
cp public.key /home/danny/Documentos/projects/kebianos-apt/kebianos-archive-keyring.gpg
git add kebianos-archive-keyring.gpg && git commit -m "Add GPG public key" && git push
```

---

## 📁 Estructura del repo publicado

```
https://kebianos.github.io/kebianos-apt/
├── index.html
├── kebianos-archive-keyring.gpg
├── pool/main/
│   ├── kebianos-archive-keyring_*.deb
│   ├── kebianos-desktop-common_*.deb
│   ├── kebianos-meta-codecs_*.deb
│   ├── Packages
│   ├── Packages.gz
│   ├── Release
│   ├── Release.gpg
│   └── InRelease
└── dists/trixie/
    ├── Release
    ├── Release.gpg
    ├── InRelease
    └── main/binary-all/
        ├── Packages
        └── Packages.gz
```

---

## 🛠️ Desarrollo local (probar antes de push)

```bash
# Generar repo local de prueba
mkdir -p test-repo/pool/main
cp kebianos-apt/manual-debs/*.deb test-repo/pool/main/
cd test-repo/pool/main
dpkg-scanpackages . /dev/null | gzip -9c > Packages.gz
dpkg-scanpackages . /dev/null > Packages
```

---

## 📝 Notas

- **Solo tú decides qué .deb publicas** (control total)
- **Build local** → copia a `manual-debs/` → `git push`
- **Arquitectura**: `all` (meta-paquetes)
- **Distro objetivo**: Debian 13 (trixie)
- **Firma GPG**: Automática si configuras secrets
- **Formato repo**: Moderno `.sources` (Debian 12+/apt 2.4+)

---

## 🐛 Troubleshooting

### Error "signatures couldn't be verified"
```bash
sudo rm /usr/share/keyrings/kebianos-archive-keyring.gpg
wget -qO- https://kebianos.github.io/kebianos-apt/kebianos-archive-keyring.gpg | sudo gpg --dearmor -o /usr/share/keyrings/kebianos-archive-keyring.gpg
sudo apt update
```

### Paquete no aparece
1. Verifica que el .deb está en `manual-debs/` en el repo
2. Mira Actions: https://github.com/kebianos/kebianos-apt/actions
3. Fuerza rebuild: `git commit --allow-empty -m "trigger rebuild" && git push`
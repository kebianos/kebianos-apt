# KebianOS APT Repository

Repositorio APT automático para paquetes de Kebian OS, hosteado en GitHub Pages.

## 📦 Paquetes incluidos

| Paquete | Descripción |
|---------|-------------|
| `kebianos-desktop-common` | Meta-paquete KDE Plasma + apps para Kebian OS |
| `kebianos-meta-codecs` | Meta-paquete codecs multimedia (100% software libre) |

## 🚀 Uso rápido

### 1. Añadir clave GPG (recomendado)
```bash
# Descargar e instalar clave
wget -qO- https://kebianos.github.io/kebianos-apt/kebianos-archive-keyring.gpg | sudo gpg --dearmor -o /usr/share/keyrings/kebianos-archive-keyring.gpg
```

### 2. Añadir repositorio
```bash
echo "deb [signed-by=/usr/share/keyrings/kebianos-archive-keyring.gpg] https://kebianos.github.io/kebianos-apt/ trixie main" | sudo tee /etc/apt/sources.list.d/kebianos.list
sudo apt update
```

### 3. Instalar paquetes
```bash
sudo apt install kebianos-desktop-common kebianos-meta-codecs
```

---

## ⚠️ Sin verificación GPG (solo testing)
```bash
echo "deb [trusted=yes] https://kebianos.github.io/kebianos-apt/ trixie main" | sudo tee /etc/apt/sources.list.d/kebianos.list
sudo apt update
```

---

## 🔧 Cómo funciona

1. **Push a `main`** en cualquiera de los 3 repositorios dispara el workflow
2. **GitHub Actions** compila ambos paquetes (`make build-clean`)
3. Genera metadatos APT (`Packages.gz`, `Release`, `InRelease`, `Release.gpg`)
4. **Despliega a GitHub Pages** automáticamente

### Repositorios fuente
- `kebianos/kebianos-desktop-common`
- `kebianos/kebianos-meta-codecs`
- `kebianos/kebianos-apt` (este repo, solo para workflow + Pages)

---

## 🔐 Firmar paquetes (opcional pero recomendado)

### Generar clave GPG
```bash
gpg --full-generate-key
# Tipo: RSA and RSA, 4096 bits, sin expiración
# Nombre: KebianOS Archive
# Email: danny.mg302@gmail.com
```

### Exportar claves para GitHub Secrets
```bash
# Clave privada (para firmar en CI)
gpg --export-secret-keys --armor "KebianOS Archive" > private.key

# Clave pública (para usuarios)
gpg --export --armor "KebianOS Archive" > public.key
```

### Añadir a GitHub Secrets (repo `kebianos-apt` → Settings → Secrets → Actions)
| Secret | Valor |
|--------|-------|
| `GPG_PRIVATE_KEY` | Contenido de `private.key` |
| `GPG_PASSPHRASE` | Passphrase de la clave GPG |

### Publicar clave pública en el repo
```bash
# Copiar public.key a la raíz del repo (se servirá via GitHub Pages)
cp public.key /home/danny/Documentos/projects/kebianos-apt/kebianos-archive-keyring.gpg
git add kebianos-archive-keyring.gpg && git commit -m "Add GPG public key" && git push
```

---

## 📁 Estructura del repo publicado

```
https://kebianos.github.io/kebianos-apt/
├── index.html                    # Página de bienvenida
├── kebianos-archive-keyring.gpg  # Clave pública GPG
├── pool/main/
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
    └── main/
        └── binary-all/
            ├── Packages
            └── Packages.gz
```

---

## 🛠️ Desarrollo local

### Probar build local
```bash
cd kebianos-desktop-common && make build-clean
cd ../kebianos-meta-codecs && make build-clean
```

### Generar repo local
```bash
mkdir -p local-repo/pool/main
cp kebianos-desktop-common/*.deb kebianos-meta-codecs/*.deb local-repo/pool/main/
cd local-repo/pool/main
dpkg-scanpackages . /dev/null | gzip -9c > Packages.gz
dpkg-scanpackages . /dev/null > Packages
```

---

## 📝 Notas

- **Arquitectura**: `all` (meta-paquetes sin binarios)
- **Distro objetivo**: Debian 13 (trixie) / derivadas compatibles
- **Actualizaciones**: Automáticas al hacer push a `main` en repos fuente
- **Retención**: Artifacts 30 días, Pages permanente

---

## 🐛 Troubleshooting

### Error "The following signatures couldn't be verified"
```bash
# Reimportar clave
sudo rm /usr/share/keyrings/kebianos-archive-keyring.gpg
wget -qO- https://kebianos.github.io/kebianos-apt/kebianos-archive-keyring.gpg | sudo gpg --dearmor -o /usr/share/keyrings/kebianos-archive-keyring.gpg
sudo apt update
```

### Paquete no encontrado
```bash
# Verificar que el workflow pasó
# https://github.com/kebianos/kebianos-apt/actions
# Forzar rebuild: push vacío o "Run workflow" en Actions
```

---

## 📄 Licencia

GPL-3.0-or-later — Ver `LICENSE` en cada paquete fuente.
# KebianOS APT Repository (Manual .deb Publishing)

Repositorio APT simple: **tú pones los .deb en `manual-debs/`, haces push, y el workflow genera metadatos, firma y publica en GitHub Pages**.

## 📦 Uso: Cómo añadir paquetes

```bash
# 1. Compila tus paquetes LOCALMENTE (o descárgalos)
cd kebianos-desktop-common && make build-clean
cd ../kebianos-meta-codecs && make build-clean

# 2. Copia los .deb a manual-debs/
cp kebianos-desktop-common/*.deb kebianos-meta-codecs/*.deb \
   /home/danny/Documentos/projects/kebianos-apt/manual-debs/

# 3. Commit y push
cd /home/danny/Documentos/projects/kebianos-apt
git add manual-debs/*.deb
git commit -m "Add new packages: desktop-common 2026.12.13+kebianos0.0.2-1, meta-codecs 2026.12.13+kebianos0.0.1-1"
git push
```

**¡Eso es todo!** El workflow:
1. Detecta `.deb` nuevos en `manual-debs/`
2. Genera `Packages.gz`, `Release`, `InRelease`, `Release.gpg`
3. Firma con GPG (si configuraste secrets)
4. Publica en GitHub Pages

---

## 🚀 Uso para usuarios finales

### 1. Añadir clave GPG (recomendado)
```bash
wget -qO- https://kebianos.github.io/kebianos-apt/kebianos-archive-keyring.gpg | sudo gpg --dearmor -o /usr/share/keyrings/kebianos-archive-keyring.gpg
```

### 2. Añadir repositorio
```bash
echo "deb [signed-by=/usr/share/keyrings/kebianos-archive-keyring.gpg] https://kebianos.github.io/kebianos-apt/ trixie main" | sudo tee /etc/apt/sources.list.d/kebianos.list
sudo apt update
```

### 3. Instalar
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

### Publicar clave pública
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
cp manual-debs/*.deb test-repo/pool/main/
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
# KebianOS APT Repository

Official APT repository for KebianOS packages.

## Repository URL

```
https://kebianos.github.io/kebianos-apt/
```

## Quick Setup (Client)

```bash
# 1. Add GPG key
curl -fsSL https://kebianos.github.io/kebianos-apt/key.gpg | sudo gpg --dearmor -o /usr/share/keyrings/kebianos-apt.gpg

# 2. Add repository
echo "deb [signed-by=/usr/share/keyrings/kebianos-apt.gpg] https://kebianos.github.io/kebianos-apt stable main" | sudo tee /etc/apt/sources.list.d/kebianos-apt.list

# 3. Update & install
sudo apt update
sudo apt install <package-name>
```

## For Developers

### Adding a new package

```bash
# 1. Copy your .deb to pool/main/
cp mi-paquete_1.0_amd64.deb pool/main/

# 2. Commit and push
git add pool/main/mi-paquete_1.0_amd64.deb
git commit -m "Add mi-paquete 1.0"
git push origin main
```

### GitHub Actions does the rest automatically:
- Scans `pool/main/` for `.deb` files
- Generates `Packages` and `Packages.gz`
- Creates/updates `Release` file
- Signs `InRelease` and `Release.gpg`
- Publishes to GitHub Pages

## Repository Structure

```
.
├── .github/workflows/apt-repo.yml  # Automation
├── pool/main/                      # <-- PUT .deb FILES HERE
├── dists/stable/                   # Generated (auto)
│   ├── main/binary-amd64/
│   │   ├── Packages
│   │   ├── Packages.gz
│   │   ├── Release
│   │   ├── InRelease
│   │   └── Release.gpg
│   └── Release
├── key.gpg                         # Public GPG key (auto)
└── README.md
```

## GPG Key

- **Key ID**: `558C319C8AE47FD4`
- **Fingerprint**: `AEF7 A743 570C 3418 6BA8 D2FA 558C 319C 8AE4 7FD4`
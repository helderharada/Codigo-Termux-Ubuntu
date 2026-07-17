cat > ~/instalar-linux.sh <<'SCRIPT'
#!/data/data/com.termux/files/usr/bin/bash

set -e

UBUNTU_NAME="ubuntu"
UBUNTU_IMAGE="ubuntu:24.04"
BIN_DIR="$HOME/bin"

verde="\033[1;32m"
amarelo="\033[1;33m"
vermelho="\033[1;31m"
normal="\033[0m"

echo -e "${verde}========================================${normal}"
echo -e "${verde}  INSTALAÇÃO DO LINUX NO TERMUX${normal}"
echo -e "${verde}  Ubuntu 24.04 + XFCE + Termux:X11${normal}"
echo -e "${verde}========================================${normal}"
echo

echo -e "${amarelo}[1/7] Atualizando o Termux...${normal}"
pkg update -y
pkg upgrade -y

echo -e "${amarelo}[2/7] Instalando pacotes necessários...${normal}"
pkg install -y \
    proot-distro \
    x11-repo \
    git \
    curl \
    wget \
    nano \
    openssh

pkg install -y termux-x11-nightly

echo -e "${amarelo}[3/7] Verificando o Ubuntu...${normal}"

if proot-distro list 2>/dev/null | grep -qE "^${UBUNTU_NAME}[[:space:]]|${UBUNTU_NAME}.*installed"; then
    echo "Ubuntu já está instalado."
else
    echo "Instalando Ubuntu 24.04..."
    proot-distro install "$UBUNTU_IMAGE"
fi

echo -e "${amarelo}[4/7] Atualizando o Ubuntu...${normal}"

proot-distro login "$UBUNTU_NAME" --shared-tmp -- bash -lc '
export DEBIAN_FRONTEND=noninteractive

apt update
apt upgrade -y

apt install -y \
    xfce4 \
    xfce4-goodies \
    dbus-x11 \
    sudo \
    nano \
    vim \
    git \
    curl \
    wget \
    unzip \
    zip \
    tar \
    htop \
    net-tools \
    iproute2 \
    openssh-client \
    openssh-server \
    python3 \
    python3-pip \
    python3-venv \
    build-essential \
    ca-certificates \
    locales

apt autoremove -y
apt clean

mkdir -p /tmp/runtime-root
chmod 700 /tmp/runtime-root

update-locale LANG=C.UTF-8 2>/dev/null || true
'

echo -e "${amarelo}[5/7] Criando comandos rápidos...${normal}"

mkdir -p "$BIN_DIR"

cat > "$BIN_DIR/linux" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
proot-distro login ubuntu --shared-tmp
EOF

cat > "$BIN_DIR/desktop" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash

pkill termux-x11 2>/dev/null || true
sleep 1

termux-x11 :1 -legacy-drawing >/dev/null 2>&1 &
sleep 3

am start --user 0 \
    -n com.termux.x11/com.termux.x11.MainActivity \
    >/dev/null 2>&1 || true

proot-distro login ubuntu --shared-tmp -- bash -lc '
export DISPLAY=:1
export XDG_RUNTIME_DIR=/tmp/runtime-root

mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"

dbus-launch --exit-with-session startxfce4
'
EOF

cat > "$BIN_DIR/desktop-normal" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash

pkill termux-x11 2>/dev/null || true
sleep 1

termux-x11 :1 >/dev/null 2>&1 &
sleep 3

am start --user 0 \
    -n com.termux.x11/com.termux.x11.MainActivity \
    >/dev/null 2>&1 || true

proot-distro login ubuntu --shared-tmp -- bash -lc '
export DISPLAY=:1
export XDG_RUNTIME_DIR=/tmp/runtime-root

mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR"

dbus-launch --exit-with-session startxfce4
'
EOF

cat > "$BIN_DIR/parar-desktop" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash

proot-distro kill ubuntu 2>/dev/null || true
pkill termux-x11 2>/dev/null || true

am broadcast \
    -a com.termux.x11.ACTION_STOP \
    -p com.termux.x11 \
    >/dev/null 2>&1 || true

echo "Desktop encerrado."
EOF

cat > "$BIN_DIR/atualizar-linux" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash

set -e

echo "Atualizando Termux..."
pkg update -y
pkg upgrade -y
pkg autoremove -y
pkg clean

echo
echo "Atualizando Ubuntu..."

proot-distro login ubuntu --shared-tmp -- bash -lc '
export DEBIAN_FRONTEND=noninteractive

apt update
apt full-upgrade -y
apt autoremove -y
apt clean
'

echo
echo "Termux e Ubuntu atualizados."
EOF

chmod +x \
    "$BIN_DIR/linux" \
    "$BIN_DIR/desktop" \
    "$BIN_DIR/desktop-normal" \
    "$BIN_DIR/parar-desktop" \
    "$BIN_DIR/atualizar-linux"

echo -e "${amarelo}[6/7] Configurando os comandos no terminal...${normal}"

for arquivo in "$HOME/.bashrc" "$HOME/.zshrc"; do
    touch "$arquivo"

    if ! grep -q 'export PATH="$HOME/bin:$PATH"' "$arquivo"; then
        echo 'export PATH="$HOME/bin:$PATH"' >> "$arquivo"
    fi
done

export PATH="$HOME/bin:$PATH"

echo -e "${amarelo}[7/7] Finalizando...${normal}"

echo
echo -e "${verde}========================================${normal}"
echo -e "${verde} INSTALAÇÃO CONCLUÍDA${normal}"
echo -e "${verde}========================================${normal}"
echo
echo "Comandos disponíveis:"
echo
echo "  linux             Entrar no Ubuntu pelo terminal"
echo "  desktop           Abrir Ubuntu com XFCE"
echo "  desktop-normal    Abrir sem modo de compatibilidade"
echo "  atualizar-linux   Atualizar Termux e Ubuntu"
echo "  parar-desktop     Encerrar Ubuntu e Termux:X11"
echo
echo -e "${amarelo}Falta instalar o aplicativo Android Termux:X11.${normal}"
echo "Depois feche e abra o Termux novamente."
SCRIPT

chmod +x ~/instalar-linux.sh
bash ~/instalar-linux.sh

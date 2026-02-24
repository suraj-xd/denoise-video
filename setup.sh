#!/usr/bin/env bash
set -euo pipefail

echo ""
echo "========================================="
echo "  Denoise Video — One-Click Installer"
echo "========================================="
echo ""

OS="$(uname -s)"
step=1
total=4

progress() {
  echo ""
  echo "[$step/$total] $1"
  echo "-----------------------------------------"
  step=$((step + 1))
}

install_mac() {
  # --- Step 1: Homebrew ---
  progress "Checking for Homebrew (Mac package manager)..."

  if command -v brew >/dev/null 2>&1; then
    echo "✓ Homebrew already installed."
  else
    echo "Homebrew not found. Installing now..."
    echo "(You may be asked for your Mac password — that's normal.)"
    echo ""
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

    if [[ -f /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -f /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
    echo "✓ Homebrew installed."
  fi

  # --- Step 2: ffmpeg ---
  progress "Installing ffmpeg (audio/video toolkit)..."

  if command -v ffmpeg >/dev/null 2>&1; then
    echo "✓ ffmpeg already installed."
  else
    brew install ffmpeg
    echo "✓ ffmpeg installed."
  fi

  # --- Step 3: DeepFilterNet ---
  progress "Installing DeepFilterNet3 (AI noise removal)..."

  if command -v uv >/dev/null 2>&1; then
    echo "✓ uv already installed."
  else
    echo "Installing uv (Python tool manager)..."
    brew install uv
    echo "✓ uv installed."
  fi

  install_deepfilter
}

install_linux() {
  # --- Step 1: System packages ---
  progress "Updating package lists..."

  if command -v apt-get >/dev/null 2>&1; then
    PKG_MGR="apt"
    sudo apt-get update -qq
  elif command -v dnf >/dev/null 2>&1; then
    PKG_MGR="dnf"
  elif command -v pacman >/dev/null 2>&1; then
    PKG_MGR="pacman"
  else
    echo "Error: Could not detect package manager (apt, dnf, or pacman)."
    echo "Please install ffmpeg and uv manually, then re-run this script."
    exit 1
  fi
  echo "✓ Detected package manager: $PKG_MGR"

  # --- Step 2: ffmpeg ---
  progress "Installing ffmpeg (audio/video toolkit)..."

  if command -v ffmpeg >/dev/null 2>&1; then
    echo "✓ ffmpeg already installed."
  else
    case "$PKG_MGR" in
      apt)    sudo apt-get install -y ffmpeg ;;
      dnf)    sudo dnf install -y ffmpeg ;;
      pacman) sudo pacman -S --noconfirm ffmpeg ;;
    esac
    echo "✓ ffmpeg installed."
  fi

  # --- Step 3: DeepFilterNet ---
  progress "Installing DeepFilterNet3 (AI noise removal)..."

  if command -v uv >/dev/null 2>&1; then
    echo "✓ uv already installed."
  else
    echo "Installing uv (Python tool manager)..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
    echo "✓ uv installed."
  fi

  install_deepfilter
}

install_deepfilter() {
  if command -v deepFilter >/dev/null 2>&1; then
    echo "✓ DeepFilterNet already installed."
  else
    echo "Installing DeepFilterNet3 (this may take a minute)..."
    uv tool install deepfilternet --python 3.11 \
      --with "torch==2.1.2" \
      --with "torchaudio==2.1.2" \
      --with soundfile
    echo "✓ DeepFilterNet3 installed."
  fi
}

install_script() {
  progress "Installing the denoise-video command..."

  SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
  INSTALL_DIR="$HOME/.local/bin"
  mkdir -p "$INSTALL_DIR"

  cp "$SCRIPT_DIR/denoise-video" "$INSTALL_DIR/denoise-video"
  chmod +x "$INSTALL_DIR/denoise-video"

  if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
    SHELL_RC=""
    if [[ -f "$HOME/.zshrc" ]]; then
      SHELL_RC="$HOME/.zshrc"
    elif [[ -f "$HOME/.bashrc" ]]; then
      SHELL_RC="$HOME/.bashrc"
    elif [[ -f "$HOME/.bash_profile" ]]; then
      SHELL_RC="$HOME/.bash_profile"
    fi

    if [[ -n "$SHELL_RC" ]]; then
      if ! grep -q "$INSTALL_DIR" "$SHELL_RC" 2>/dev/null; then
        echo "" >> "$SHELL_RC"
        echo "export PATH=\"$INSTALL_DIR:\$PATH\"" >> "$SHELL_RC"
        echo "→ Added $INSTALL_DIR to your PATH in $SHELL_RC"
        echo "  (Run: source $SHELL_RC   or just restart your terminal)"
      fi
    fi
  fi

  echo "✓ denoise-video installed to $INSTALL_DIR/denoise-video"
}

case "$OS" in
  Darwin) install_mac ;;
  Linux)  install_linux ;;
  *)
    echo "Error: This installer supports macOS and Linux."
    echo "For Windows, please use setup.bat instead."
    exit 1
    ;;
esac

install_script

echo ""
echo "========================================="
echo "  ✓ All done! Setup complete."
echo "========================================="
echo ""
echo "HOW TO USE:"
echo ""
echo "  1. Open a terminal"
echo "  2. Type:  denoise-video /path/to/your/video.mp4"
echo ""
echo "  Tip: You can drag a file from your file manager into"
echo "  the terminal window to paste its path automatically."
echo ""
echo "  Your cleaned video will appear in a 'cleaned' folder"
echo "  next to the original."
echo ""
echo "If 'denoise-video' is not found, restart your terminal first."
echo ""

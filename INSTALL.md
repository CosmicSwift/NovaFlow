# Installing NovaFlow

This guide provides step-by-step instructions to install the **NovaFlow** toolchain, runtime, and syntax utilities across mobile terminals and desktop operating systems.

---

## System Requirements

Before installing NovaFlow, ensure your environment meets the following baseline dependencies:
* **Git** (for cloning the repository)
* **Python 3.9+** (required for the ANSI 256 syntax highlighter)
* **Lua 5.4+** (required for the diagnostic error linter)
* **GNU Make** (required for building and packaging `.nf` projects)

---

## Mobile Installation

### Android (Termux)

1. **Update Termux packages:**
   ```bash
   pkg update && pkg upgrade -y
   ```

2. **Install required dependencies:**
   ```bash
   pkg install git python lua54 make -y
   ```

3. **Clone the NovaFlow repository:**
   ```bash
   git clone https://github.com ~/.novaflow
   cd ~/.novaflow
   ```

4. **Build and link the toolchain:**
   ```bash
   make install PREFIX=\$PREFIX
   ```

5. **Verify the installation:**
   ```bash
   novaflow --version
   ```

---

### iOS / iPadOS (iSH Shell)

iSH runs an Alpine Linux userland on iOS. Use `apk` to install the required packages.

1. **Update Alpine repositories:**
   ```sh
   apk update && apk upgrade
   ```

2. **Install required dependencies:**
   ```sh
   apk add git python3 lua5.4 make bash
   ```

3. **Create a symbolic link for Lua (if needed):**
   ```sh
   ln -sf /usr/bin/lua5.4 /usr/bin/lua
   ```

4. **Clone the NovaFlow repository:**
   ```sh
   git clone https://github.com ~/.novaflow
   cd ~/.novaflow
   ```

5. **Build and install to `/usr/local`:**
   ```sh
   make install PREFIX=/usr/local
   ```

6. **Verify the installation:**
   ```sh
   novaflow --version
   ```

---

## Desktop Installation

### Linux (Debian / Ubuntu)

1. **Install dependencies:**
   ```bash
   sudo apt update
   sudo apt install -y git python3 lua5.4 build-essential
   ```

2. **Clone and install NovaFlow:**
   ```bash
   git clone https://github.com ~/.novaflow
   cd ~/.novaflow
   sudo make install
   ```

### Linux (Arch / Manjaro)

1. **Install dependencies:**
   ```bash
   sudo pacman -Syu --needed git python lua make
   ```

2. **Clone and install NovaFlow:**
   ```bash
   git clone https://github.com ~/.novaflow
   cd ~/.novaflow
   sudo make install
   ```

### macOS

1. **Install Homebrew** (if not already installed):
   ```bash
   /bin/bash -c "\$(curl -fsSL https://githubusercontent.com)"
   ```

2. **Install dependencies via Homebrew:**
   ```bash
   brew install git python lua make
   ```

3. **Clone and install NovaFlow:**
   ```bash
   git clone https://github.com ~/.novaflow
   cd ~/.novaflow
   sudo make install
   ```

### Windows (WSL2 / Git Bash)

NovaFlow runs natively in Unix-like environments. Using **Windows Subsystem for Linux (WSL2)** is recommended.

1. **Open PowerShell as Administrator and install WSL:**
   ```powershell
   wsl --install
   ```
   *(Restart your computer if prompted, then open the Ubuntu terminal.)*

2. **Inside WSL, install dependencies:**
   ```bash
   sudo apt update && sudo apt install -y git python3 lua5.4 build-essential
   ```

3. **Clone and install NovaFlow:**
   ```bash
   git clone https://github.com ~/.novaflow
   cd ~/.novaflow
   sudo make install
   ```

---

## Post-Installation Verification

Create a test file named `hello.nf` to confirm the compiler, highlighter, and linter work properly:

```bash
cat << 'EOF' > hello.nf
star main() {
    pulse "Hello, Cosmos" ~> emit
}
EOF

make lint FILE=hello.nf
make highlight FILE=hello.nf
```

---

## Troubleshooting

* **`novaflow: command not found`**: Ensure `/usr/local/bin` (or `$PREFIX/bin` on Termux) is included in your shell's `$PATH`. Add `export PATH="$HOME/.novaflow/bin:$PATH"` to your `~/.bashrc` or `~/.zshrc`.
* **Lua version mismatch**: Some systems install Lua as `lua5.4` instead of `lua`. Update the shebang in the linter script or create a symlink pointing `lua` to `lua5.4`.
* **Permission denied on iSH**: iSH runs as `root` by default, so `sudo` is unnecessary and not installed. Run `make install` directly.
* 

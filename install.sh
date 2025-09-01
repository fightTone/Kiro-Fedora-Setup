#!/bin/bash

# Kiro Code Editor Installation Script for Fedora Linux
# Usage: ./install.sh <path-to-kiro.tar.gz>

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if tar.gz file is provided
if [ $# -eq 0 ]; then
    print_error "Please provide the path to Kiro tar.gz file"
    echo "Usage: $0 <path-to-kiro.tar.gz>"
    exit 1
fi

KIRO_ARCHIVE="$1"

# Check if file exists
if [ ! -f "$KIRO_ARCHIVE" ]; then
    print_error "File '$KIRO_ARCHIVE' not found!"
    exit 1
fi

# Check if file is a tar.gz
if [[ ! "$KIRO_ARCHIVE" == *.tar.gz ]]; then
    print_warning "File doesn't have .tar.gz extension. Proceeding anyway..."
fi

print_status "Starting Kiro installation..."

# Create temporary directory for extraction
TEMP_DIR=$(mktemp -d)
cd "$TEMP_DIR"

print_status "Extracting $KIRO_ARCHIVE..."
tar -xzf "$KIRO_ARCHIVE"

# Find the Kiro directory (it might have different names)
KIRO_DIR=$(find . -maxdepth 1 -type d -name "*iro*" | head -1)
if [ -z "$KIRO_DIR" ]; then
    # Fallback: look for directory with kiro executable
    KIRO_DIR=$(find . -maxdepth 2 -name "kiro" -type f -executable | head -1 | xargs dirname)
    if [ -z "$KIRO_DIR" ]; then
        print_error "Could not find Kiro executable in the archive!"
        rm -rf "$TEMP_DIR"
        exit 1
    fi
fi

KIRO_DIR=$(basename "$KIRO_DIR")
print_status "Found Kiro directory: $KIRO_DIR"

# Create local directories
print_status "Creating local directories..."
mkdir -p "$HOME/.local/applications"
mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/.local/share/applications"

# Move Kiro to applications directory
print_status "Installing Kiro to ~/.local/applications/..."
if [ -d "$HOME/.local/applications/Kiro" ]; then
    print_warning "Existing Kiro installation found. Backing up..."
    mv "$HOME/.local/applications/Kiro" "$HOME/.local/applications/Kiro.backup.$(date +%s)"
fi

mv "$KIRO_DIR" "$HOME/.local/applications/Kiro"

# Create symbolic link
print_status "Creating symbolic link..."
ln -sf "$HOME/.local/applications/Kiro/kiro" "$HOME/.local/bin/kiro"

# Find icon file
print_status "Finding icon file..."
ICON_PATH=""
for icon_name in "code-icon.svg" "kiro.png" "app.png" "icon.png"; do
    FOUND_ICON=$(find "$HOME/.local/applications/Kiro" -name "$icon_name" | head -1)
    if [ -n "$FOUND_ICON" ]; then
        ICON_PATH="$FOUND_ICON"
        break
    fi
done

if [ -z "$ICON_PATH" ]; then
    # Fallback: use any SVG or PNG icon found
    ICON_PATH=$(find "$HOME/.local/applications/Kiro" -name "*.svg" -o -name "*.png" | head -1)
fi

if [ -z "$ICON_PATH" ]; then
    print_warning "No icon found, using generic icon"
    ICON_PATH="text-editor"
fi

# Create desktop entry
print_status "Creating desktop entry..."
cat > "$HOME/.local/share/applications/kiro.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Kiro
Comment=Kiro Code Editor
Exec=$HOME/.local/applications/Kiro/kiro %F
Icon=$ICON_PATH
Terminal=false
MimeType=text/plain;inode/directory;
Categories=Development;TextEditor;
StartupWMClass=Kiro
Keywords=editor;development;programming;
EOF

# Make desktop entry executable
chmod +x "$HOME/.local/share/applications/kiro.desktop"

# Update desktop database
print_status "Updating desktop database..."
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$HOME/.local/share/applications"
else
    print_warning "update-desktop-database not found. Desktop entry may not appear immediately."
fi

# Clean up
rm -rf "$TEMP_DIR"

print_status "Installation completed successfully!"
echo ""
echo "You can now:"
echo "  • Search for 'Kiro' in your applications menu"
echo "  • Run 'kiro' from terminal (if ~/.local/bin is in your PATH)"
echo "  • Run '$HOME/.local/bin/kiro' directly"
echo ""

# Check if ~/.local/bin is in PATH
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    print_warning "~/.local/bin is not in your PATH"
    echo "To add it, run:"
    echo "  echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.bashrc"
    echo "  source ~/.bashrc"
fi

print_status "Enjoy using Kiro Code Editor!"
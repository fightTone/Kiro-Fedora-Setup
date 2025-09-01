# Kiro Code Editor Installation for Fedora Linux

This repository contains scripts and documentation for installing the Kiro Code Editor on Fedora Linux systems.

## About Kiro

Kiro is a code editor that provides a modern development environment. This setup installs Kiro locally in your user directory and creates the necessary desktop integration.

## Quick Installation

For a one-click installation, run:

```bash
chmod +x install.sh
./install.sh /path/to/your/kiro.tar.gz
```

## Manual Installation Steps

If you prefer to install manually, follow these steps:

### Prerequisites

- Downloaded Kiro tar.gz file from the official website
- Fedora Linux system
- Basic terminal access

### Installation Process

1. **Extract the Kiro archive:**
   ```bash
   tar -xzf your-kiro-file.tar.gz
   ```

2. **Move Kiro to local applications directory:**
   ```bash
   mkdir -p ~/.local/applications
   mv Kiro ~/.local/applications/
   ```

3. **Create symbolic link for command-line access:**
   ```bash
   mkdir -p ~/.local/bin
   ln -s ~/.local/applications/Kiro/kiro ~/.local/bin/kiro
   ```

4. **Create desktop entry for GUI access:**
   ```bash
   mkdir -p ~/.local/share/applications
   # Desktop entry creation (see install.sh for details)
   ```

5. **Update desktop database:**
   ```bash
   update-desktop-database ~/.local/share/applications
   ```

### Adding to PATH (Optional)

To run Kiro from anywhere in the terminal:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

## Usage

After installation, you can:

- **Launch from Applications Menu:** Search for "Kiro" in your application launcher
- **Launch from Terminal:** 
  - With PATH: `kiro`
  - Direct path: `~/.local/bin/kiro`

## File Structure After Installation

```
~/.local/
├── applications/
│   └── Kiro/              # Main application files
├── bin/
│   └── kiro               # Symbolic link to executable
└── share/
    └── applications/
        └── kiro.desktop   # Desktop entry file
```

## Troubleshooting

### Icon Not Showing
If the Kiro icon doesn't appear in your application menu:
1. Wait a few minutes for the desktop environment to refresh
2. Log out and back in
3. Run: `update-desktop-database ~/.local/share/applications`

### Application Not Found
If you can't find Kiro in your applications:
1. Verify the desktop file exists: `ls ~/.local/share/applications/kiro.desktop`
2. Check file permissions: `ls -la ~/.local/share/applications/kiro.desktop`
3. Update the desktop database: `update-desktop-database ~/.local/share/applications`

## Uninstallation

To remove Kiro:

```bash
rm -rf ~/.local/applications/Kiro
rm ~/.local/bin/kiro
rm ~/.local/share/applications/kiro.desktop
update-desktop-database ~/.local/share/applications
```

## Notes

- This installation method doesn't require sudo privileges
- Kiro is installed only for the current user
- The installation preserves the original tar.gz file
- Desktop integration works with most Fedora desktop environments (GNOME, KDE, XFCE, etc.)
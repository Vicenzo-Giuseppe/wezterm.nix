# WezTerm Nix Configuration

## Build/Lint/Test Commands

```bash
# Format Nix files using alejandra
nix fmt

# Build the wezterm runner
nix build .#wezterm

# Test the build (always test after changes and auto close the call)
nix run .#wezterm --print-build-logs

```

## Code Style Guidelines

### Nix Code Style
- Use alejandra formatter (configured in flake.nix)
- Follow std library patterns and conventions
- Use `inherit` for clarity when accessing inputs
- Keep let bindings minimal and focused

### Project Structure
- This is a Nix flake that configures WezTerm with a custom Config
- Main configuration in `main/wezterm`
- Local Lua Config for wezterm in `main/wezterm/lua`
- Uses std framework for cell-based organization

### Key Patterns
- Use `pkgs.writeShellScriptBin` for executable scripts with flags for config
- Manual mesa wrapper
- Environment variables set with `export` in shell scripts for enviroment variable configuration
- Use `lib.getExe` for executable paths

### Systems Supported
- Currently only `x86_64-linux`

## WezTerm Configuration Details

### Config Architecture
- **Main config**: `main/wezterm/lua/wezterm.lua`
- **Color scheme**: Catppuccin theme from `colors/catppuccin.toml`
- **Key bindings**: Custom key mappings in `keys.lua`
- **Utilities**: Helper functions in `utils.lua`
- **Startup**: Workspace and window management in `on.lua`

### Important Features
- **Cross-platform**: Detects Windows vs Linux automatically
- **GPU Acceleration**: Uses manual mesa wrapper for graphics
- **Custom keybindings**: default LEADER key "[" based configuration
- **Workspace support**: Multiple workspaces with custom naming
- **Tab management**: Advanced tab navigation and management
- **Color scheme**: Catppuccin theme loaded from TOML file
- **TOML config**: Supports loading additional config simple variables from into lua from toml `config.toml`

### Key Bindings (LEADER = [)
- **keys lua configs are in**: `keys.lua`

### Testing Notes
- Always run `nix run .#wezterm` after making changes in config
- Ensure config path is correctly set in the wrapper script if its in /nix/store or need to be in a modifiable path like .local


```bash
# fixed Config in Nix Store (unchangable and output for looking for erros)
echo "Config file in Nix Store: $(readlink -f result)/bin/wezterm"
ls -la $(dirname $(readlink -f result)/bin/wezterm)/config/

# Config local in development (sempre atualizada)
echo "Config local: $HOME/wezterm.nix/"

```

### Erros Comuns que você verá (e não são críticos):
- `set_cursor: Cursor not found` - Erro de cursor Wayland, aparece apenas 1x por sessão devido à deduplicação
- `failed to get driver name for fd -1` - Warning EGL, não afeta funcionalidade  
- `ZINK: failed to choose pdev` - Renderer fallback, continua funcionando
- `Unable to resolve appearance using xdg-desktop-portal` - Apenas warning de tema

### Erros para Filtrar
- `set_cursor: Cursor not found` (Wayland)
- `failed to get driver name for fd -1` (EGL)
- `ZINK: failed to choose pdev` (Mesa)
- `Unable to resolve appearance using xdg-desktop-portal`

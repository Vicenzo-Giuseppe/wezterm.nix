{
  inputs,
  cell,
}: let
  inherit (inputs) nixpkgs;
  inherit (nixpkgs) lib;
  pkgs = nixpkgs;
  exec = lib.getExe;
  exec' = lib.getExe';
  wezterm-config = ./lua;
  
  # Config do xplr para o wezterm
  xplr = pkgs.writeShellScriptBin "xplr" ''
    export XPLR_CONFIG_HOME="${./xplr}"
    exec "${exec pkgs.xplr}" --config "${./xplr}/init.lua" "$@"
  '';
  
in
  pkgs.writeShellScriptBin "wezterm" ''
    # Mesa drivers setup para WSL - usar software rendering
    export LIBGL_ALWAYS_SOFTWARE="1"
    export MESA_GL_VERSION_OVERRIDE="3.3"
    export MESA_GLSL_VERSION_OVERRIDE="330"
    export EGL_PLATFORM="surfaceless"
    export MESA_LOADER_DRIVER_OVERRIDE="swrast"
    export DRI_PRIME="0"
    
    # Desabilita drivers problemáticos no WSL
    export MESA_NO_DRI="1"
    export LIBGL_DRI3_DISABLE="1"
    
    # Configurações WezTerm
    export WEZTERM_CONFIG_FILE="${wezterm-config}/wezterm.lua"
    export WEZTERM_CONFIG_DIR="${wezterm-config}"
    
    # Adiciona xplr configurado ao PATH
    export PATH="${exec xplr}:$PATH"
    export XPLR_CONFIG_HOME="${./xplr}"
    
    # Cria diretório de logs
    mkdir -p "$HOME/wezterm.nix/main/wezterm"
    
    # Executa wezterm com Mesa drivers
    ${exec pkgs.wezterm} "$@" 2>&1 | ${exec' pkgs.coreutils "tee"} "$HOME/wezterm.nix/main/wezterm/lua/logs.log"
    
    # Processa logs com CERO
    sleep 1
    ${exec pkgs.lua5_4} ${wezterm-config}/log.lua
  ''

{ config, pkgs, ... }:

let
  nvimConfigDir = "${config.home.homeDirectory}/.config/nvim";
  nvimGitRepo = "https://github.com/gibbyDev/nvim.git"; # Change this
  git = "${pkgs.git}/bin/git";
in
{
  home.activation.cloneNvimConfig = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -d "${nvimConfigDir}/.git" ]; then
      echo "Cloning Neovim config..."
      ${git} clone --depth=1 ${nvimGitRepo} ${nvimConfigDir}
    else
      echo "Neovim config already exists, pulling latest changes..."
      # colors-wal.vim is regenerated from the wallpaper (modules/misc/matugen). Drop the
      # local copy so it can't block the pull; the current colors are copied back below.
      ${git} -C ${nvimConfigDir} checkout -- colors-wal.vim 2>/dev/null || true
      ${git} -C ${nvimConfigDir} pull || echo "warning: could not update the Neovim config"
    fi
    if [ -f "${config.xdg.cacheHome}/matugen/colors-wal.vim" ]; then
      cp "${config.xdg.cacheHome}/matugen/colors-wal.vim" "${nvimConfigDir}/colors-wal.vim"
    fi
  '';

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    package = pkgs.neovim-unwrapped;
    withPython3 = true;
    withRuby = true;
    # init.lua comes from the cloned repo above; load HM settings via the wrapper instead
    sideloadInitLua = true;
    extraPackages = with pkgs; [
      wl-clipboard
      xclip
      xsel
    ];
  };
}

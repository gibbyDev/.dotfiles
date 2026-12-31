{ pkgs, lib, ... }:
{
  programs = {
    dircolors.enable = true;

    zsh = {
      enable = true;
      enableCompletion = true;
      syntaxHighlighting.enable = true;
      autosuggestion.enable = true;

      initContent = ''
        # if [[ -z "$TMUX" && -z "$INSIDE_EMACS" && -z "$VSCODE_RESOLVING_ENVIRONMENT" ]]; then
        #   exec ${pkgs.tmux}/bin/tmux new-session
        # fi
        #
        # Powerlevel10k
        source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
        [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
      '';

      # Defaults - hosts may override
      shellAliases =
        lib.mapAttrs (_: lib.mkDefault) {
          ls = "lsd --color=auto";
          ll = "lsd -aril --color=auto --tree";
          ".." = "cd ../";
          v = "nvim .";
          c = "clear";
          z = "zoxide";
          vl = "nvim +\"'0\"";
          op = "opencode .";
          ff = "fastfetch";
          gs = "git status";
          gc = "git commit -m";
          gp = "git push -u origin";
          tsm = "tmux-session-manager";
          vpn = "sudo openvpn --config";
          rgi = ''
            rg --color=always --line-number --no-heading --smart-case . |
              fzf --ansi --delimiter : \
                --preview "bat --style=full --color=always --highlight-line {2} {1}" \
                --preview-window "~4,+{2}+4/3,<80(up)" \
                --bind "enter:become(nvim +{2} {1})"
          '';
          ns = ''
            nix-search-tv print |
              fzf --ansi --delimiter '\t' \
                --preview "nix-search-tv info {1}" \
                --preview-window "right:60%:wrap" \
                --bind "enter:become(echo {1})"
          '';
          hmr = "sudo nixos-rebuild switch --flake .#$(hostname)";
          snr = "sudo nixos-rebuild switch --flake .";
          reload = "exec zsh";
        }
        // {
          ncg = "nix-collect-garbage --delete-old && sudo nix-collect-garbage -d && sudo /run/current-system/bin/switch-to-configuration boot";
        };
    };
  };

  home = {
    sessionVariables.SHELL = "${pkgs.zsh}/bin/zsh";
    file.".p10k.zsh".source = ../../.p10k.zsh;

    # Fonts for p10k icons
    packages = with pkgs; [
      nerd-fonts.fira-code
      nerd-fonts.hack
      nerd-fonts.jetbrains-mono
      zsh-powerlevel10k
    ];
  };

  fonts.fontconfig.enable = true;
}

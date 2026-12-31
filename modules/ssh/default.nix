# SSH client config plus `sshm`, an fzf + tmux server picker (see scripts/sshm.sh).
#
# Where things live (this repo is public, so anything identifying a server stays encrypted):
#   secrets/home/.ssh/keys/<name>          private keys      -> ~/.ssh/keys/<name>
#   secrets/home/.ssh/config.d/servers     Host blocks       -> ~/.ssh/config.d/servers
#   programs.sshm.hosts (below)            hosts that are fine to publish
#
# Add `#tags: work prod` inside a Host block to make it searchable by tag.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.sshm;

  hostBlock =
    name: h:
    lib.concatStringsSep "\n" (
      [ "Host ${name}" ]
      ++ lib.optional (h.tags != [ ]) "  #tags: ${lib.concatStringsSep " " h.tags}"
      ++ [ "  HostName ${h.hostname}" ]
      ++ lib.optional (h.user != null) "  User ${h.user}"
      ++ lib.optional (h.port != null) "  Port ${toString h.port}"
      ++ lib.optionals (h.identityFile != null) [
        "  IdentityFile ${h.identityFile}"
        "  IdentitiesOnly yes"
      ]
      ++ lib.optional (h.proxyJump != null) "  ProxyJump ${h.proxyJump}"
      ++ lib.mapAttrsToList (k: v: "  ${k} ${toString v}") h.extraOptions
    );

  sshm = pkgs.writeShellApplication {
    name = "sshm";
    runtimeInputs = with pkgs; [
      coreutils
      gawk
      gnugrep
      gnused
      util-linux # column
      fzf
      tmux
      openssh
      sops
      wl-clipboard
    ];
    text = builtins.readFile ../../scripts/sshm.sh;
  };
in
{
  options.programs.sshm.hosts = lib.mkOption {
    default = { };
    description = "Non-secret SSH hosts, written to ~/.ssh/config.d/10-nix-hosts.";
    example = lib.literalExpression ''
      {
        homelab = {
          hostname = "10.0.0.5";
          user = "root";
          identityFile = "~/.ssh/keys/homelab";
          tags = [ "homelab" "proxmox" ];
        };
      }
    '';
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          hostname = lib.mkOption {
            type = lib.types.str;
            description = "IP or domain.";
          };
          user = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
          };
          port = lib.mkOption {
            type = lib.types.nullOr lib.types.port;
            default = null;
          };
          identityFile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "e.g. ~/.ssh/keys/<name> for a key added with add-secret.";
          };
          proxyJump = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
          };
          tags = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
          };
          extraOptions = lib.mkOption {
            type = lib.types.attrsOf (lib.types.either lib.types.str lib.types.int);
            default = { };
            example = {
              LocalForward = "8080 localhost:80";
            };
          };
        };
      }
    );
  };

  config = {
    programs.sshm.hosts = {
      # example = { hostname = "203.0.113.10"; user = "admin"; identityFile = "~/.ssh/keys/example"; tags = [ "demo" ]; };
    };

    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      includes = [ "config.d/*" ];
      matchBlocks."*" = {
        addKeysToAgent = "yes";
        serverAliveInterval = 30;
        serverAliveCountMax = 3;
        # Reuse one connection per host, so extra tabs/splits to the same server open instantly.
        controlMaster = "auto";
        controlPath = "~/.ssh/cm-%C";
        controlPersist = "10m";
      };
    };

    home.file.".ssh/config.d/10-nix-hosts" = lib.mkIf (cfg.hosts != { }) {
      text = lib.concatStringsSep "\n\n" (lib.mapAttrsToList hostBlock cfg.hosts) + "\n";
    };

    home.packages = [ sshm ];

    # prefix + S: server picker in a popup
    programs.tmux.extraConfig = ''
      bind-key S display-popup -E -w 90% -h 70% -T " servers " sshm
    '';

    programs.zsh.shellAliases.s = lib.mkDefault "sshm";
  };
}

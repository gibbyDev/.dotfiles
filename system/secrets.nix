# Encrypted files in ../secrets, decrypted at boot by sops-nix (see ../secrets/README.md).
# Each feature switches on as soon as its file exists, so a fresh clone builds without any.
#
#   secrets/password-hash    login password (mkpasswd hash)
#   secrets/git-credentials  read-only git credential store
#   secrets/home/<path>      linked to ~/<path> (SSH key, gh login, ...)
#   secrets/vpn/<name>.ovpn  systemd service openvpn-<name>, plus optional <name>.auth
#   secrets/misc/<name>      /run/secrets/misc/<name>, readable by you (mail passwords, API tokens)
{ config, lib, ... }:
let
  inherit (config.my) username;
  dir = ../secrets;

  has = name: builtins.pathExists (dir + "/${name}");

  # Files below secrets/<sub>, relative to it
  filesIn =
    sub:
    let
      root = dir + "/${sub}";
    in
    lib.optionals (builtins.pathExists root) (
      map (f: lib.removePrefix "${toString root}/" (toString f)) (lib.filesystem.listFilesRecursive root)
    );

  homeFiles = filesIn "home";
  miscFiles = filesIn "misc";
  vpnNames = map (lib.removeSuffix ".ovpn") (lib.filter (lib.hasSuffix ".ovpn") (filesIn "vpn"));

  secret = name: attrs: {
    ${name} = {
      sopsFile = dir + "/${name}";
      format = "binary";
    }
    // attrs;
  };
  userSecret = name: secret name { owner = username; };
in
{
  sops = {
    # The one key you carry between machines; it decrypts everything else.
    age.keyFile = "/var/lib/sops-nix/key.txt";

    secrets = lib.mkMerge (
      lib.optional (has "password-hash") (secret "password-hash" { neededForUsers = true; })
      ++ lib.optional (has "git-credentials") (userSecret "git-credentials")
      ++ map (f: userSecret "home/${f}") homeFiles
      ++ map (f: userSecret "misc/${f}") miscFiles
      ++ map (n: secret "vpn/${n}.ovpn" { }) vpnNames
      ++ map (n: secret "vpn/${n}.auth" { }) (lib.filter (n: has "vpn/${n}.auth") vpnNames)
    );
  };

  # Never build with a plaintext secret: everything in the store is world-readable.
  assertions = map (name: {
    assertion = lib.hasInfix ''"sops"'' (builtins.readFile config.sops.secrets.${name}.sopsFile);
    message = "secrets/${name} is not encrypted. Re-add it with `add-secret` (see secrets/README.md).";
  }) (lib.attrNames config.sops.secrets);

  users = lib.mkIf (has "password-hash") {
    mutableUsers = false;
    users.${username}.hashedPasswordFile = config.sops.secrets.password-hash.path;
  };

  # Start with `sudo systemctl start openvpn-<name>`
  services.openvpn.servers = lib.genAttrs vpnNames (name: {
    autoStart = false;
    config = ''
      config ${config.sops.secrets."vpn/${name}.ovpn".path}
      ${lib.optionalString (has "vpn/${name}.auth") "auth-user-pass ${
        config.sops.secrets."vpn/${name}.auth".path
      }"}
    '';
  });
}

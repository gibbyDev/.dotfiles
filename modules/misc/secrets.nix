# Links the files decrypted from secrets/home into ~ (see system/secrets.nix). They are
# symlinks to /run/secrets, so the plaintext never enters the Nix store.
{
  config,
  lib,
  osConfig,
  ...
}:
let
  publicKeyFile = ../../secrets/id_ed25519.pub;
  homeSecrets = lib.filterAttrs (name: _: lib.hasPrefix "home/" name) osConfig.sops.secrets;
in
{
  home.file =
    lib.mapAttrs' (
      name: secret:
      lib.nameValuePair (lib.removePrefix "home/" name) {
        source = config.lib.file.mkOutOfStoreSymlink secret.path;
      }
    ) homeSecrets
    // lib.optionalAttrs (builtins.pathExists publicKeyFile) {
      ".ssh/id_ed25519.pub".source = publicKeyFile;
    };
}

{
  programs.ssh.extraConfig = ''
    Host forgejo
      HostName 192.168.1.140
      User git
      IdentityFile ~/.ssh/id_ed25519
      IdentitiesOnly yes
  '';
}

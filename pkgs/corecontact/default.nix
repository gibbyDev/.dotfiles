{ pkgs, stdenvNoCC, lib }:

stdenvNoCC.mkDerivation rec {
  pname = "corecontact";
  version = "x86";

  src = ./COREcontact-x86.exe;

  nativeBuildInputs = [ pkgs.makeWrapper ];

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 "$src" "$out/share/${pname}/COREcontact-x86.exe"

    makeWrapper ${pkgs.wineWowPackages.stable}/bin/wine "$out/bin/${pname}" \
      --run 'export WINEPREFIX="${XDG_DATA_HOME:-$HOME/.local/share}/${pname}-wineprefix"' \
      --run 'export WINEARCH="win32"' \
      --add-flags "$out/share/${pname}/COREcontact-x86.exe"

    runHook postInstall
  '';

  meta = with lib; {
    description = "COREcontact Windows client wrapped for Wine";
    platforms = platforms.linux;
    mainProgram = pname;
    license = licenses.unfree;
  };
}

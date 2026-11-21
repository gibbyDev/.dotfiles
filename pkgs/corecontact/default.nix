{
  pkgs,
  stdenvNoCC,
  lib,
}:

stdenvNoCC.mkDerivation rec {
  pname = "corecontact";
  version = "x86";

  src = ./COREcontact-x86.exe;

  nativeBuildInputs = [ pkgs.makeWrapper ];

  dontUnpack = true;

  installPhase = ''
        runHook preInstall

        install -Dm755 "$src" "$out/share/${pname}/COREcontact-x86.exe"

        makeWrapper ${pkgs.wineWow64Packages.stable}/bin/wine "$out/bin/${pname}-installer" \
          --run 'if [ -n "$XDG_DATA_HOME" ]; then export WINEPREFIX="$XDG_DATA_HOME/${pname}-wineprefix"; else export WINEPREFIX="$HOME/.local/share/${pname}-wineprefix"; fi' \
          --add-flags "$out/share/${pname}/COREcontact-x86.exe"

        cat > "$out/bin/${pname}" <<'EOF'
    #!/usr/bin/env bash
    set -eo pipefail

    if [ -n "$XDG_DATA_HOME" ]; then
      WINEPREFIX="$XDG_DATA_HOME/corecontact-wineprefix"
    else
      WINEPREFIX="$HOME/.local/share/corecontact-wineprefix"
    fi

    export WINEPREFIX

    wine_bin="${pkgs.wineWow64Packages.stable}/bin/wine"
    installed_exe=""

    for candidate in \
      "$WINEPREFIX/drive_c/Program Files/COREcontact/COREcontact.exe" \
      "$WINEPREFIX/drive_c/Program Files (x86)/COREcontact/COREcontact.exe" \
      "$WINEPREFIX/drive_c/COREcontact/COREcontact.exe"
    do
      if [ -f "$candidate" ]; then
        installed_exe="$candidate"
        break
      fi
    done

    if [ -z "$installed_exe" ]; then
      echo "COREcontact is not installed in this Wine prefix yet."
      echo "Launching installer once..."
      script_dir="$(dirname "$(readlink -f "$0")")"
      exec "$script_dir/corecontact-installer"
    fi

    if [ -n "$1" ]; then
      exec "$wine_bin" start "$1"
    fi

    exec "$wine_bin" "$installed_exe"
    EOF

        chmod +x "$out/bin/${pname}"

        mkdir -p "$out/share/applications"
        cat > "$out/share/applications/corecontact.desktop" <<EOF
    [Desktop Entry]
    Name=COREcontact
    Exec=corecontact %u
    Type=Application
    Terminal=false
    Categories=Network;
    MimeType=x-scheme-handler/ccp;
    EOF

        runHook postInstall
  '';

  meta = with lib; {
    description = "COREcontact Windows client wrapped for Wine";
    platforms = platforms.linux;
    mainProgram = pname;
    license = licenses.unfree;
  };
}

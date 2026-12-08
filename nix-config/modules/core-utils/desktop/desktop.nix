{ config, pkgs, ... }:

{
  imports = [
    ./browser.nix
    ./keyd.nix
    ./remote.nix
  ];

  # Plantilla para paquetes de programas del módulo desktop
  home.packages = with pkgs; [
    # Agrega tus programas de escritorio aquí (por ejemplo: firefox, discord, etc.)
    # Wrapped Losange to prevent AMD GPU crashes on Wayland
    (pkgs.symlinkJoin {
      name = "losange-wrapped";
      paths = [ pkgs.losange ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/losange \
          --set GDK_BACKEND x11 \
          --set GSK_RENDERER gl
      '';
    })


  ];
}

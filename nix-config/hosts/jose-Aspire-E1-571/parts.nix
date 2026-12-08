{ config, lib, pkgs, ... }:

{
  imports = [
    # ../../modules/core-utils/core-utils.nix
    # ../../modules/core-utils/desktop/spotify.nix
    # ../../modules/comunication/comunication.nix
    # ../../modules/gaming/gaming.nix
    # ../../modules/office/office.nix
    # ../../modules/programming/programming.nix
  ];

  # Activar modulos según las necesidades de este equipo
  # gaming.steam.mode = "wrapped-mesa";
}

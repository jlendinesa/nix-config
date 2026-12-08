{ config, pkgs, ... }:


{
  imports = [
    # ./antigravity.nix
  ];

  home.packages = with pkgs; [
    neovim
    antigravity-ide
    antigravity-hub
    antigravity-cli
    zed-editor
  ];

  # antigravity-ide ships its dark icon under hicolor/1024x1024 (not in hicolor/index.theme),
  # causing freedesktop dash-fallback to pick antigravity-hub's light icon (`antigravity`).
  # Exposing the dark icon under valid hicolor sizes fixes both apps having distinct icons.
  xdg.dataFile."icons/hicolor/512x512/apps/antigravity-ide.png".source =
    "${pkgs.antigravity-ide}/share/pixmaps/antigravity-ide.png";
  xdg.dataFile."icons/hicolor/512x512@2/apps/antigravity-ide.png".source =
    "${pkgs.antigravity-ide}/share/pixmaps/antigravity-ide.png";
}

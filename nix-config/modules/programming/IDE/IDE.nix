{ config, pkgs, ... }:


{
  imports = [
    # ./antigravity.nix
  ];

  home.packages = with pkgs; [
    neovim
    antigravity-ide
    zed-editor
  ];
}

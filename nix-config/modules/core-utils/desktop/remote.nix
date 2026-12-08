{ config, pkgs, ... }:

{
  # Herramientas de control, escritorio remoto y redes
  home.packages = with pkgs; [
    weylus
    tailscale
    trayscale
    proton-vpn
    moonlight-qt
  ];

  services.trayscale.enable = false;

  # Cliente y agente SSH gestionados declarativamente con Home Manager
  services.ssh-agent.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
        ServerAliveInterval = 60;
        ServerAliveCountMax = 3;
      };
      "rpi" = {
        HostName = "192.168.1.44";
        User = "jose";
        IdentityFile = "~/.ssh/id_ed25519";
      };
    };
  };
}

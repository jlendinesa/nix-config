{ config, pkgs, ... }:

{
  # Herramientas de control, escritorio remoto y redes
  home.packages = with pkgs; [
    weylus
    tailscale
    trayscale
  ];

  services.trayscale.enable = false;

  # Cliente y agente SSH gestionados declarativamente con Home Manager
  services.ssh-agent.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      AddKeysToAgent = "yes";
      ServerAliveInterval = 60;
      ServerAliveCountMax = 3;
    };
  };
}


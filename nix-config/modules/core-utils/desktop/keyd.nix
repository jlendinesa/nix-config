{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    keyd
  ];

  # Configuración base de keyd (se enlaza a /etc/keyd/default.conf en el sistema)
  xdg.configFile."keyd/default.conf".text = ''
    [ids]
    *

    [main]
    # Remapear la macro de Copilot a Control Derecho
    leftmeta+leftshift+f23 = rightcontrol
    # Remapear el Intro del teclado numérico al Intro normal
    kpenter = enter
    leftcontrol = leftcontrol
    rightcontrol = rightcontrol

    capslock = layer(letras_rotas)

    [Meta]
    t = C-A-t

    [letras_rotas]
    # g por f y viceversa
    f = g
    g = f

    # h por j y viceversa (por si quieres mantener la simetría)
    j = h
    h = j

    # Nuevas peticiones
    space = leftalt
    down = up

    # Soporte para mayúsculas dentro de la capa
    leftshift+f = G
    leftshift+g = F
  '';

  # Remapeo por aplicación (gestionado por keyd-application-mapper)
  # En Roblox (Sober): botones laterales del ratón -> 9 y 0
  xdg.configFile."keyd/app.conf".text = ''
    [org.vinegarhq.Sober]
    mouseback = 9
    mouseforward = 0

    [sober]
    mouseback = 9
    mouseforward = 0
  '';

  # Servicio de usuario para aplicar ~/.config/keyd/app.conf según la ventana activa
  systemd.user.services.keyd-application-mapper = {
    Unit = {
      Description = "keyd application-specific remapper (Sober/Roblox mouse buttons)";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.keyd}/bin/keyd-application-mapper";
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}

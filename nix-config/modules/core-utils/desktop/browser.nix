{ config, pkgs, lib, ... }:

let
  zenDesktop = "app.zen_browser.zen.desktop";
  flatpakBin = "${pkgs.flatpak}/bin/flatpak";

  zenBrowserBin = pkgs.writeShellScriptBin "zen-browser" ''
    exec ${flatpakBin} run app.zen_browser.zen "$@"
  '';

  zenBin = pkgs.writeShellScriptBin "zen" ''
    exec ${flatpakBin} run app.zen_browser.zen "$@"
  '';
in
{
  home.packages = [
    zenBrowserBin
    zenBin
  ];

  # Variable de entorno global para shells y herramientas CLI (gh, git, python, etc.)
  home.sessionVariables = {
    BROWSER = "zen-browser";
  };

  # Variable de entorno para la sesión gráfica (systemd / KDE Plasma / apps GUI)
  xdg.configFile."environment.d/20-browser.conf".text = ''
    BROWSER=zen-browser
  '';

  # Configurar Zen Browser como navegador predeterminado del sistema (XDG + KDE Plasma)
  # Se ejecuta en activación para mantener mimeapps.list y kdeglobals editables por el escritorio
  home.activation.setDefaultBrowser = lib.hm.dag.entryAfter [ "writeBoundary" "setupFlatpaks" ] ''
    export PATH="$PATH:/usr/local/bin:/usr/bin:/bin"
    export XDG_DATA_DIRS="/var/lib/flatpak/exports/share:${config.home.homeDirectory}/.local/share/flatpak/exports/share:${config.home.homeDirectory}/.local/share:''${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"

    echo " [Browser] Configurando Zen Browser (${zenDesktop}) como navegador predeterminado..."

    # KDE Plasma (kdeglobals)
    if [ -f "${config.home.homeDirectory}/.config/kdeglobals" ]; then
      if command -v kwriteconfig6 >/dev/null 2>&1; then
        $DRY_RUN_CMD kwriteconfig6 --file kdeglobals --group General --key BrowserApplication "${zenDesktop}" || true
      elif command -v kwriteconfig5 >/dev/null 2>&1; then
        $DRY_RUN_CMD kwriteconfig5 --file kdeglobals --group General --key BrowserApplication "${zenDesktop}" || true
      fi
    fi

    # Asociaciones XDG MIME (evita el bug de xdg-settings con Exec=flatpak)
    XDG_MIME="${pkgs.xdg-utils}/bin/xdg-mime"
    $DRY_RUN_CMD "$XDG_MIME" default "${zenDesktop}" \
      x-scheme-handler/http \
      x-scheme-handler/https \
      x-scheme-handler/about \
      x-scheme-handler/unknown \
      text/html \
      application/xhtml+xml \
      application/x-extension-htm \
      application/x-extension-html \
      application/x-extension-shtml \
      application/x-extension-xhtml \
      application/x-extension-xht 2>/dev/null || true

    # Actualizar entorno systemd de la sesión actual si está activo
    if command -v systemctl >/dev/null 2>&1; then
      $DRY_RUN_CMD systemctl --user set-environment BROWSER="zen-browser" 2>/dev/null || true
    fi

    # Refrescar caché de aplicaciones
    if command -v update-desktop-database >/dev/null 2>&1; then
      $DRY_RUN_CMD update-desktop-database "${config.home.homeDirectory}/.local/share/applications" 2>/dev/null || true
    fi
    if command -v kbuildsycoca6 >/dev/null 2>&1; then
      $DRY_RUN_CMD kbuildsycoca6 2>/dev/null || true
    fi
  '';
}

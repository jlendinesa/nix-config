{ config, lib, pkgs, ... }:

let
  cfg = config.antigravity-non-nixos;
in
{
  ## 1. Definición de la opción tipo Enum
  options = {
    antigravity-non-nixos.mode = lib.mkOption {
      type = lib.types.enum [ "wrapped" "fhs" "disabled" ];
      default = "disabled";
      description = ''
        Modo de instalación para Antigravity:
          - "wrapped": Versión con wrapper y rutas absolutas (ideal para entornos non-NixOS).
          - "fhs": Versión nativa directa para entornos NixOS (antigravity-fhs).
          - "disabled": No instalar el paquete.
      '';
    };
  };

  ## 2. Configuración condicional según el modo seleccionado
  config = lib.mkMerge [
    # Caso 'wrapped' (Tu script para non-NixOS)
    (lib.mkIf (cfg.mode == "wrapped") {
      home.packages = with pkgs; [
        (pkgs.runCommand "antigravity-wrapped" {
          nativeBuildInputs = [ makeWrapper ];
        } ''
          mkdir -p $out/bin
          
          # Envolvemos el binario
          makeWrapper ${pkgs.antigravity-ide}/bin/antigravity-ide $out/bin/antigravity-ide
             
          # Copiamos todo el contenido de share del paquete original
          if [ -d ${pkgs.antigravity-ide}/share ]; then
            cp -r ${pkgs.antigravity-ide}/share $out/
            chmod -R +w $out/share
          fi
          
          # Ajustamos el acceso directo para que use nuestro binario envuelto e iconos con ruta absoluta
          for f in $out/share/applications/*.desktop; do
            # Reemplazar Exec con la ruta de nuestro binario envuelto
            substituteInPlace "$f" \
              --replace-quiet "${pkgs.antigravity-ide}/bin/antigravity-ide" "$out/bin/antigravity-ide" \
              --replace-quiet "Exec=antigravity-ide" "Exec=$out/bin/antigravity-ide"
            
            # Buscar cada nombre de icono en el archivo .desktop y reemplazarlo por su ruta absoluta
            grep -E "^Icon=" "$f" | cut -d= -f2 | while read -r icon_name; do
              # Eliminar retornos de carro si los hubiera
              icon_name=$(echo "$icon_name" | tr -d '\r')
              if [ -n "$icon_name" ]; then
                # Buscar la ruta absoluta del archivo de icono en $out/share
                icon_file=$(find $out/share/ -name "$icon_name.*" | head -n 1)
                if [ -n "$icon_file" ]; then
                  substituteInPlace "$f" --replace-quiet "Icon=$icon_name" "Icon=$icon_file"
                fi
              fi
            done
          done
        '')
      ];
    })

    # Caso 'fhs' (Versión directa para NixOS)
    (lib.mkIf (cfg.mode == "fhs") {
      home.packages = [
        pkgs.antigravity-fhs
      ];
    })
  ];
}
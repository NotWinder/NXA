# niri window rules, split out of default.nix like hyprland's config/windowrule.nix.
{ lib
, osConfig
, ...
}:
let
  inherit (lib.modules) mkIf;
in
{
  config = mkIf osConfig.custom.usrEnv.programs.niri.enable {
    programs.niri.settings = {
      window-rules = [
        {
          matches = [
            {
              # Plain strings: niri-flake's KDL serializer escapes strings
              # verbatim, so the old KDL-style r#"..."# quoting produced a
              # literal pattern that never matched (code review P1.3).
              app-id = "^firefox$";
              title = "^Picture-in-Picture$";
            }
          ];
          open-floating = true;
        }
        {
          geometry-corner-radius =
            let
              radius = 13.0;
            in
            {
              top-left = radius;
              top-right = radius;
              bottom-left = radius;
              bottom-right = radius;
            };
          clip-to-geometry = true;
          draw-border-with-background = false;
        }
        {
          matches = [
            { app-id = ''^org\.keepassxc\.KeePassXC$''; }

            { app-id = ''^org\.gnome\.World\.Secrets$''; }
          ];
          block-out-from = "screen-capture";
        }
      ];
    };
  };
}

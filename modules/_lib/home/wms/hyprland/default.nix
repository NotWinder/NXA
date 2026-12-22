{ config
, pkgs
, lib
, osConfig
, ...
}:
let
  inherit (builtins) filter map toString;
  inherit (lib.filesystem) listFilesRecursive;
  inherit (lib.modules) mkIf;
  inherit (lib.strings) hasSuffix;
in
{
  imports = filter (hasSuffix ".nix") (
    map toString (filter (p: p != ./default.nix) (listFilesRecursive ./config))
  );
  config = mkIf osConfig.custom.usrEnv.programs.hyprland.enable {
    home.packages = with pkgs; [
      hyprpolkitagent
      grim
      slurp
      nwg-displays
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;
      configType = "hyprlang";
      systemd = {
        enable = false;
      };

      settings = {
        debug = {
          disable_logs = false;
        };
        source = [
          "~/.config/hypr/monitors.conf"
          "~/.config/hypr/workspaces.conf"
        ];
      };
    };

    # The source= entries above reference files that may be generated at
    # runtime (nwg-displays writes monitors.conf). Create them empty when
    # missing so Hyprland doesn't complain on fresh installs; never touch
    # existing files (code review P1.2).
    home.activation.hyprlandOptionalConfigFiles =
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        mkdir -p "${config.xdg.configHome}/hypr"
        [ -e "${config.xdg.configHome}/hypr/monitors.conf" ] || : > "${config.xdg.configHome}/hypr/monitors.conf"
        [ -e "${config.xdg.configHome}/hypr/workspaces.conf" ] || : > "${config.xdg.configHome}/hypr/workspaces.conf"
      '';
  };
}

{ config
, lib
, ...
}:
let
  inherit (config) custom;
  inherit (lib) mkIf;

  type = custom.device.type;
  acceptedTypes = [ "desktop" "laptop" ];
in
{
  config = mkIf (builtins.elem type acceptedTypes) {
    # enable flatpak, as well as xdgp to communicate with the host filesystems
    services.flatpak.enable = true;

    # Prepend (not replace) the flatpak export dir: nixpkgs defaults
    # XDG_DATA_DIRS to [ "/share" ], and overwriting it dropped the system
    # dirs, breaking icon/theme/desktop-entry lookup (code review P1.11).
    environment.sessionVariables.XDG_DATA_DIRS = [
      "/share"
      "/var/lib/flatpak/exports/share"
    ];
  };
}

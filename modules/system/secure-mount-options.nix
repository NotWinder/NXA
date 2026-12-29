{ config, lib, ... }:
let
  inherit (config.custom.system.boot) isUEFI;
in
{
  # Extends each declared filesystem, so that a host without a /boot mount
  # does not get a half-defined one.
  options.fileSystems = lib.mkOption {
    type = lib.types.attrsOf (lib.types.submodule ({ config, ... }: {
      config = lib.mkIf (isUEFI && config.mountPoint == "/boot") {
        options = [ "nodev" "nosuid" "noexec" ];
      };
    }));
  };
}

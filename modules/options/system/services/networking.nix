{ lib, ... }:
let
  inherit (lib) mkEnableOption;
in
{
  options.custom.system.services = {
    # networking
    networking = {
      wireguard.enable = mkEnableOption "Wireguard service";
    };
  };
}

{ lib, ... }:
let
  inherit (lib) mkEnableOption;
in
{
  options.custom.system.security = {
    tor.enable = mkEnableOption "Tor daemon";
  };
}

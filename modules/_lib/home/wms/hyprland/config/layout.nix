{ config, lib, osConfig, ... }:
let
  inherit (lib) mkIf;
in
{
  config = mkIf osConfig.custom.usrEnv.programs.hyprland.enable {
    wayland.windowManager.hyprland.settings = {
      dwindle = {
        pseudotile = false;
        preserve_split = "yes";
        special_scale_factor = 0.9; # restore old special workspace behaviour
      };
    };
  };
}

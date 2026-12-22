{ config, lib, osConfig, ... }:
let
  inherit (lib) mkIf;
in
{
  config = mkIf osConfig.custom.usrEnv.programs.hyprland.enable {
    wayland.windowManager.hyprland.settings = {
      input = {
        # self explanatory, I hope?
        follow_mouse = 1;
        # sensitivity of the mouse cursor
        sensitivity = 0.8;
        # imitate natural scroll
        touchpad.natural_scroll = "yes";
        # ez numlock enable
        numlock_by_default = true;
      };
    };
  };
}

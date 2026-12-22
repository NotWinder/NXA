{ config, lib, osConfig, ... }:
let
  inherit (lib) mkIf;
in
{
  config = mkIf osConfig.custom.usrEnv.programs.hyprland.enable {
    wayland.windowManager.hyprland.settings = {
      gestures = {
        # pixels (int); `true` was a type error that broke the compositor's
        # config parse (code review P1.2).
        workspace_swipe_distance = 300;
        workspace_swipe_forever = true;
      };
    };
  };
}

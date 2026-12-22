{ config, lib, osConfig, ... }:
let
  inherit (lib) mkIf;
in
{
  config = mkIf osConfig.custom.usrEnv.programs.hyprland.enable {
    wayland.windowManager.hyprland.extraConfig = ''
      # Shift modifier for the binds below. Hyprland has no built-in MODSHIFT
      # and $MOD lives in the settings-generated config, so define it here
      # (code review P1.2 — $MODSHIFT was used but never defined).
      $MODSHIFT = SUPER SHIFT

      # a submap for resizing windows
      bind = $MOD, S, submap, resize # enter resize window to resize the active window
      submap=resize
      binde=,right,resizeactive,10 0
      binde=,left,resizeactive,-10 0
      binde=,up,resizeactive,0 -10
      binde=,down,resizeactive,0 10
      bind=,escape,submap,reset
      submap=reset

      # workspace binds
      # binds * (asterisk) to special workspace
      bind = $MOD, KP_Multiply, togglespecialworkspace
      bind = $MODSHIFT, KP_Multiply, movetoworkspace, special

      # numbered workspace binds (switch/move/silent-move for 1-10) live in
      # config/binds.nix — the generated duplicate block was removed
      # (code review P1.2).
    '';
  };
}

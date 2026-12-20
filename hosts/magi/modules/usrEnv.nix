{
  config.custom = {
    # The working WM switch is custom.programs.<wm>.enable (the system-side
    # wayland stack + portals hang off it). custom.usrEnv.desktop alone does
    # nothing functional — wiring the two into one mechanism is a P4 refactor
    # (code review P1.1).
    programs.hyprland.enable = true;
    usrEnv.desktop = "Hyprland";
  };
}

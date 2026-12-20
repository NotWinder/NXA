{
  config = {
    custom = {
      programs = {
        hyprland.enable = true;
        niri.enable = true;
        dms.enable = true;
      };
      services.greetd = {
        enable = true;
        autoLogin = {
          enable = true;
          command = "niri-session";
        };
      };
    };
    custom.usrEnv.programs = {
      browsers = [ "librewolf" "zen-beta" ];
      default.browser = "zen-beta";
      cli.adb.enable = true;
      gui.obs.enable = true;
      # mangohud stays off for now: its config had no_display = true (the
      # overlay never rendered) and deserves a proper pass before re-enabling
      # (code review P1.5).
      gaming.mangohud.enable = false;
    };
  };
}

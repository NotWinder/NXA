{
  config = {
    custom = {
      programs = {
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
      usrEnv.programs.gaming.mangohud.enable = false; # see brau1589 (code review P1.5)
    };
  };
}

{
  config = {
    custom = {
      services.greetd = {
        enable = true;
        autoLogin = {
          enable = true;
          command = "niri-session";
        };
      };
      usrEnv.programs = {
        niri.enable = true;
        dms.enable = true;
        gaming.mangohud.enable = false; # see brau1589 (code review P1.5)
      };
    };
  };
}

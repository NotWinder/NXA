{ config, ... }:
{
  # despite being under logind, this has nothing to do with login
  # it's about power management
  services.logind = {
    settings.Login = {
      HandleLidSwitchExternalPower = "lock";
      HandleLidSwitch = "lock";
      # Desktops suspend-then-hibernate on the power button; headless hosts
      # (no video stack, e.g. servers) shut down instead — an accidental
      # power-button press must not suspend a server (code review P1.7).
      HandlePowerKey =
        if config.custom.system.video.enable then "suspend-then-hibernate" else "poweroff";
      HibernateDelaySec = 3600;
    };
  };
}

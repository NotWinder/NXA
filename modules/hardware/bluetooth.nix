{ config
, pkgs
, lib
, ...
}:
let
  inherit (lib) mkIf;

  sys = config.custom.system.bluetooth;
in
{
  config = mkIf sys.enable {
    # btusb is a kernel module, not a kernel parameter: the old
    # custom.system.boot.extraKernelParams entry was written to an option
    # nothing consumes (and "btusb" isn't valid param syntax anyway) — load
    # the module directly (code review P1.11).
    boot.kernelModules = [ "btusb" ];

    hardware.bluetooth = {
      enable = true;
      package = pkgs.bluez-experimental;
      powerOnBoot = true;
      disabledPlugins = [ "sap" ];
      settings = {
        General = {
          # "always" accepts re-pairing without user confirmation (MITM
          # vector); require confirmation instead.
          JustWorksRepairing = "confirm";
          MultiProfile = "multiple";
          Experimental = true;
          UserspaceHID = true;
        };
      };
    };

    ## https://nixos.wiki/wiki/Bluetooth
    #services.blueman.enable = true;
  };
}

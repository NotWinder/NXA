{ config, lib, ... }:
let
  inherit (config.custom) device;

  # wireshark (packet capture) on desktops/laptops only, not servers
  # (code review P1.7). Mirrors the acceptedTypes gate in flatpak.nix.
  acceptedTypes = [ "desktop" "laptop" ];
in
{
  programs = {
    # allow users to mount fuse filesystems with allow_other
    fuse.userAllowOther = true;

    # show network usage
    bandwhich.enable = true;

    # registry for linux, thanks to gnome
    dconf.enable = true;

    # network inspection utility
    wireshark.enable = builtins.elem device.type acceptedTypes;

    # gnome's keyring manager
    seahorse.enable = true;

    # networkmanager tray uility
    nm-applet.enable = true;
  };
}

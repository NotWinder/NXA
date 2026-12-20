{ config
, lib
, pkgs
, ...
}:
let
  inherit (lib) mkIf;
  inherit (config) custom;

  # GUI file manager: desktops/laptops only, not servers (code review P1.7).
  # Mirrors the acceptedTypes gate in flatpak.nix/java.nix.
  type = custom.device.type;
  acceptedTypes = [ "desktop" "laptop" ];
in
{
  config = mkIf (builtins.elem type acceptedTypes) {
    programs.thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-media-tags-plugin
      ];
    };

    environment = {
      systemPackages = with pkgs; [
        ffmpegthumbnailer
        libgsf
        tumbler
      ];
    };

    services.tumbler.enable = true;
  };
}

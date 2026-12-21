{
  imports = [
    ./systemd
    ./networking # wireguard
    ./login

    ./cron.nix
    ./dbus.nix
    ./earlyoom.nix
    ./getty.nix
    ./gnome.nix
    ./jellyfin.nix
    ./lidarr.nix
    ./location.nix
    ./misc.nix
    ./mpd.nix
    ./printing.nix
    ./prowlarr.nix
    ./radarr.nix
    ./runners.nix
    ./sing-box.nix
    ./slskd.nix
    ./sonarr.nix
    ./syncthing.nix
    ./systemd.nix
    ./thermald.nix
    ./upower.nix
    ./xserver.nix
    ./zram.nix
  ];
  systemd.network.wait-online.enable = false;
  systemd.services."systemd-tmpfiles-clean".serviceConfig.ExecStart = [ "" ];
  systemd.timers."systemd-tmpfiles-clean".enable = false;
  boot.initrd.systemd.network.wait-online.enable = false;

}

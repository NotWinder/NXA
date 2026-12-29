{ config
, lib
, pkgs
, ...
}: {
  config = {
    custom.system = {
      # The media stack above runs as oci-containers on Docker; docker is a
      # per-host opt-in now, not a graphical-role default (code review P2.3).
      virtualisation.docker.enable = true;

      # Scrub both btrfs filesystems: the system disk and the /data drive.
      fs.btrfs.scrub.fileSystems = [ "/" "/data" ];

      services = {
        jellyfin.enable = true;
        prowlarr.enable = true;
        sonarr.enable = true;
        # This host keeps its media library under /media (sonarr's root
        # folder is /media/shows) and qBittorrent saves downloads to
        # ~/Downloads; the containers need those paths at the same location
        # (see docs/media-containers.md). /media/shows is a bind mount from
        # /data/home/winder/shows on the second NVMe (see fs.nix), so the
        # library lives on the roomier drive while the container paths stay
        # unchanged.
        jellyfin.mounts = [ "/media" ];
        sonarr.mounts = [ "/media" "/home/winder/Downloads" ];
        networking.wireguard.enable = true;
      };

      networking.netbird.enable = true;

      # Newer amdgpu/NVIDIA-open fixes and NTSYNC for Proton; this host has
      # no ZFS, so it is not held back by out-of-tree ZFS support.
      boot.kernel = pkgs.linuxPackages_latest;
    };

    environment.systemPackages = [
      (pkgs.callPackage ../../../pkgs/prism-download-manager { })
    ];

    # Power profiles (performance / balanced / power-saver) via
    # power-profiles-daemon, mapped onto the ROG platform profiles
    # (quiet / balanced / performance). Replaces auto-cpufreq's governor
    # handling on this host.
    services.power-profiles-daemon.enable = true;
    services.auto-cpufreq.enable = false;

    # amd_pstate's EPP under power-saver roughly doubles app launch time
    # (measured: Zen 5.0s -> 2.4s, Ghostty 2.0s -> 0.8s going power-saver ->
    # performance). Switch to balanced on AC so plugged-in launches are fast
    # for free, and drop back to power-saver on battery.
    # Run as a unit ordered after the daemon (at boot the udev event fires
    # before it is up, so a direct powerprofilesctl call fails) and match only
    # Mains: the USB-C UCSI supply reports online=0 whenever no PD charger is
    # attached, which used to force power-saver while on the barrel adapter.
    systemd.services.ppd-ac-sync = {
      description = "Match power profile to AC state";
      wants = [ "power-profiles-daemon.service" ];
      after = [ "power-profiles-daemon.service" ];
      # graphical.target, not multi-user.target: ppd is ordered after
      # multi-user.target, so that would be an ordering cycle.
      wantedBy = [ "graphical.target" ];
      serviceConfig.Type = "oneshot";
      script = ''
        if grep -qx 1 /sys/class/power_supply/ADP0/online; then
          ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced
        else
          ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set power-saver
        fi
      '';
    };
    services.udev.extraRules = ''
      # The DualShock 4 touchpad trips a libinput tap assertion that aborts niri.
      ACTION=="add|change", KERNEL=="event*", ATTRS{name}=="*Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
      SUBSYSTEM=="power_supply", ATTR{type}=="Mains", RUN+="${config.systemd.package}/bin/systemctl start --no-block ppd-ac-sync.service"
    '';

    # PRIME offload stays (HDMI-A-1 is wired to the Renoir iGPU, so the
    # dGPU can sleep while docked). Games opt into the RTX 3050 Ti with
    # `nvidia-offload %command%` in their launch options. Dynamic Boost lifts
    # the dGPU from 60W to 75W under load (measured ~1720 -> ~1890 MHz).
    # nvidia-powerd works once the driver is up but can fail at boot ("Allocate
    # Root client failed 0x6a"), and the nixpkgs unit has no ordering, so retry.
    # The "DC power limits table is not supported" errors are the SBIOS
    # disabling Dynamic Boost on battery, which is expected.
    hardware.nvidia.dynamicBoost.enable = true;
    systemd.services.nvidia-powerd.serviceConfig = {
      Restart = "on-failure";
      RestartSec = 5;
    };

    networking = {
      # Deliberate: a coredns Docker container on this host listens on
      # 127.0.0.1:53 and decides the upstream resolver, which makes switching
      # upstreams quick. networkmanager.dns = "none" keeps NetworkManager
      # from overriding it (code review P1.9 — keep as-is).
      networkmanager.dns = "none";
      nameservers = [ "127.0.0.1" ];
    };

    systemd.timers."snapshot-home".enable = lib.mkForce false;
    systemd.services."snapshot-home".enable = lib.mkForce false;
  };
}

{ inputs, pkgs, ... }:
let
  diskDevice =
    if builtins.getEnv "DISKO_DEVICE" != ""
    then builtins.getEnv "DISKO_DEVICE"
    else "/dev/sda";
in
{
  imports = [ inputs.disko.nixosModules.disko ];
  config = {
    disko.devices = {
      disk = {
        main = {
          type = "disk";
          device = diskDevice;
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                priority = 1;
                name = "ESP";
                start = "1M";
                end = "1536M";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = [ "umask=0077" ];
                };
              };
              root = {
                size = "100%";
                content = {
                  type = "btrfs";
                  extraArgs = [ "-f" ];
                  subvolumes = {
                    "/root" = {
                      mountOptions = [ "compress=zstd" "noatime" ];
                      mountpoint = "/";
                    };
                    "/home" = {
                      mountOptions = [ "compress=zstd" "relatime" ];
                      mountpoint = "/home";
                    };
                    "/nix" = {
                      mountOptions = [ "compress=zstd" "noatime" ];
                      mountpoint = "/nix";
                    };
                    "/snapshots" = {
                      mountOptions = [ "compress=zstd" "noatime" ];
                      mountpoint = "/snapshots";
                    };
                    "/swap" = {
                      mountOptions = [ "noatime" ];
                      mountpoint = "/swap";
                    };
                  };
                };
              };
            };
          };
        };
      };
    };
    swapDevices = [
      {
        device = "/swap/swapfile";
        # No `size` on purpose: nixpkgs' size handling rm -f's and recreates
        # the swapfile whenever the existing size differs, which would clobber
        # a hand-sized swapfile (e.g. brau1589) on the next boot (code review
        # P1.11). The ExecStartPre below creates the file only when missing.
      }
    ];

    # Create /swap/swapfile on first boot only (fresh disko installs); never
    # touch an existing file. Piggybacks on nixpkgs' generated mkswap unit
    # (named mkswap-<deviceName>), which is already ordered before the
    # device's .swap unit. If nixpkgs changes that naming, eval fails loudly.
    systemd.services."mkswap-swap-swapfile".serviceConfig.ExecStartPre =
      pkgs.writeShellScript "swapfile-create-if-missing" ''
        dev=/swap/swapfile
        if [ -e "$dev" ]; then
          exit 0
        fi
        ${pkgs.coreutils}/bin/mkdir -p /swap
        if [ "$(${pkgs.coreutils}/bin/stat -f -c %T /swap)" = "btrfs" ]; then
          # btrfs mkswapfile lays out the file and sets NOCOW correctly
          ${pkgs.btrfs-progs}/bin/btrfs filesystem mkswapfile --size 8192M --uuid clear "$dev"
        else
          ${pkgs.util-linux}/bin/truncate -s 8192M "$dev"
          ${pkgs.e2fsprogs}/bin/chattr +C "$dev" 2>/dev/null || true
          ${pkgs.util-linux}/bin/mkswap "$dev"
        fi
      '';
  };
}

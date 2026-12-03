{ config
, pkgs
, lib
, ...
}:
let
  inherit (builtins) length attrNames;
  inherit (lib.modules) mkIf;
  inherit (lib.attrsets) filterAttrs;

  btrfsMounts = filterAttrs (_: mount: mount.fsType == "btrfs") config.fileSystems;
  hasHomeSubvolume = length (attrNames (filterAttrs (_: mount: mount.mountPoint == "/home") btrfsMounts)) > 0;
in
{
  config = mkIf (length (attrNames btrfsMounts) > 0) {
    systemd = {
      tmpfiles.settings."10-snapshots"."/var/lib/snapshots".d = {
        user = "root";
        group = "root";
      };

      timers."snapshot-home" = {
        enable = hasHomeSubvolume;
        description = "snapshot home subvolume";
        wantedBy = [ "multi-user.target" ];
        timerConfig = {
          OnCalendar = "weekly";
          Persistent = true;
        };
      };

      services."snapshot-home" = {
        enable = hasHomeSubvolume;
        path = [ pkgs.btrfs-progs pkgs.coreutils pkgs.findutils ];
        script = ''
          set -eu

          snapshot_dir=/var/lib/snapshots
          mkdir -p "$snapshot_dir"
          btrfs subvolume snapshot -r /home "$snapshot_dir/$(date +%s)"

          find "$snapshot_dir" -mindepth 1 -maxdepth 1 -type d -mtime +30 -print0 \
            | while IFS= read -r -d "" snapshot; do
                btrfs subvolume delete "$snapshot"
              done
        '';
        unitConfig = {
          RequiresMountsFor = [ "/home" "/var/lib/snapshots" ];
        };
        serviceConfig = {
          Type = "oneshot";
        };
      };
    };
  };
}

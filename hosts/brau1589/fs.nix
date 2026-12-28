{
  imports = [ ../../modules/system/disko-btrfs.nix ];

  config = {
    # Second internal NVMe (data drive). Mounted at /data so bulk media and
    # games don't have to live behind udiskie's /run/media/<user>/<uuid>
    # paths. nofail: a missing/failing drive must not block boot.
    fileSystems."/data" = {
      device = "/dev/disk/by-uuid/a9e1b785-5363-4bcf-9d6c-d47896a0f581";
      fsType = "btrfs";
      options = [ "subvolid=5" "noatime" "nofail" ];
    };

    # The jellyfin/sonarr containers expect the media library at
    # /media/shows (see docs/media-containers.md and modules/system.nix).
    # The data itself lives on /data; this bind mount keeps the container
    # paths stable while the library sits on the roomier drive.
    fileSystems."/media/shows" = {
      device = "/data/home/winder/shows";
      fsType = "none";
      options = [ "bind" "nofail" "x-systemd.requires-mounts-for=/data" ];
    };
  };
}

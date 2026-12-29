{ config
, lib
, ...
}:
let
  inherit (lib) mkIf;

  sys = config.custom.system;
  cfg = sys.services;
in
{
  config = mkIf cfg.sonarr.enable {
    networking.firewall.allowedTCPPorts = [ 8989 ];

    # The nixpkgs services.sonarr module used to create this user; keep it so
    # the existing data under /var/lib/sonarr keeps its named owner.
    users.users.sonarr = {
      isSystemUser = true;
      group = "sonarr";
      uid = config.ids.uids.sonarr;
      home = "/var/lib/sonarr";
    };
    users.groups.sonarr.gid = config.ids.gids.sonarr;
    users.users.sonarr.extraGroups = [ "media" ];

    # Sonarr runs as a Docker container instead of the nixpkgs service, so the
    # image is the update mechanism: floating tag + pull = "always" means
    # `systemctl restart docker-sonarr` pulls the current image and recreates
    # the container, no nixos-rebuild involved.
    #
    # The container runs as root: the media group's gid is assigned at
    # activation (not referenceable from Nix) and Docker resolves --group-add
    # names inside the image, so root is the only way to keep write access to
    # the library without host-side permission changes.
    virtualisation.oci-containers.containers.sonarr = {
      # Docker Hub rather than lscr.io (LinuxServer's own registry): lscr.io
      # blob downloads stall on this network (observed 2026-12-08 on
      # brau1589), while Docker Hub works, if slowly. LinuxServer publishes
      # the same images to both.
      #
      # The `develop` tag, not `latest`: LinuxServer's `latest` is still the
      # v4 line (4.0.20.x) while the database here was created by Sonarr v5
      # (nixpkgs packaged 5.0.0.2997); v5 ships under `develop` (5.0.0.x).
      # Running `latest` made v4 open the v5 database and fail with SQLite
      # schema errors (observed 2026-12-08 on brau1589).
      image = "linuxserver/sonarr:develop";
      pull = "always";
      environment = {
        PUID = "0";
        PGID = "0";
      };
      # Host networking: Sonarr talks to its download client (qBittorrent on
      # localhost:8080) and to Prowlarr over the host loopback, exactly like
      # the native service did, and binds its web port on the host directly.
      extraOptions = [ "--network=host" ];
      volumes = [
        # The nixpkgs service's data directory, mounted in place so the
        # existing config and database carry over.
        "/var/lib/sonarr/.config/NzbDrone:/config"
      ]
      # Library roots and download folders, at the same path as on the host.
      ++ map (m: "${m}:${m}") cfg.sonarr.mounts;
    };
  };
}

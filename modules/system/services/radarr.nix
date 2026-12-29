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
  config = mkIf cfg.radarr.enable {
    networking.firewall.allowedTCPPorts = [ 7878 ];

    # The nixpkgs services.radarr module used to create this user; keep it so
    # the existing data under /var/lib/radarr keeps its named owner.
    users.users.radarr = {
      isSystemUser = true;
      group = "radarr";
      uid = config.ids.uids.radarr;
      home = "/var/lib/radarr";
    };
    users.groups.radarr.gid = config.ids.gids.radarr;

    # Radarr runs as a Docker container instead of the nixpkgs service, so the
    # image is the update mechanism: floating tag + pull = "always" means
    # `systemctl restart docker-radarr` pulls the current image and recreates
    # the container, no nixos-rebuild involved. Runs as root and on host
    # networking for the same reasons as sonarr (see sonarr.nix).
    virtualisation.oci-containers.containers.radarr = {
      # Docker Hub rather than lscr.io; see the note in sonarr.nix.
      image = "linuxserver/radarr:latest";
      pull = "always";
      environment = {
        PUID = "0";
        PGID = "0";
      };
      extraOptions = [ "--network=host" ];
      volumes = [
        # The nixpkgs service's data directory, mounted in place so the
        # existing config and database carry over.
        "/var/lib/radarr/.config/Radarr:/config"
      ]
      # Library roots and download folders, at the same path as on the host.
      ++ map (m: "${m}:${m}") cfg.radarr.mounts;
    };
  };
}

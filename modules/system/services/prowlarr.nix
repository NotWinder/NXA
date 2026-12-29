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
  config = mkIf cfg.prowlarr.enable {
    networking.firewall.allowedTCPPorts = [ 9696 ];

    # Prowlarr runs as a Docker container instead of the nixpkgs service, so
    # the image is the update mechanism: floating tag + pull = "always" means
    # `systemctl restart docker-prowlarr` pulls the current image and recreates
    # the container, no nixos-rebuild involved. Runs as root and on host
    # networking for the same reasons as sonarr (see sonarr.nix); unlike the
    # other *arr services it only manages indexers, so it gets no library or
    # download mounts.
    virtualisation.oci-containers.containers.prowlarr = {
      # Docker Hub rather than lscr.io; see the note in sonarr.nix.
      image = "linuxserver/prowlarr:latest";
      pull = "always";
      environment = {
        PUID = "0";
        PGID = "0";
      };
      extraOptions = [ "--network=host" ];
      volumes = [
        # The nixpkgs service ran with DynamicUser=, so its real state lives
        # in /var/lib/private/prowlarr (/var/lib/prowlarr is only a symlink to
        # it while the service runs). Mount the real directory so the existing
        # indexers and config carry over.
        "/var/lib/private/prowlarr:/config"
      ];
    };
  };
}

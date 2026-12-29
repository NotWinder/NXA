{ config
, lib
, ...
}:
let
  inherit (lib) mkIf optionalAttrs;

  sys = config.custom.system;
  cfg = sys.services;
in
{
  config = mkIf cfg.jellyfin.enable {
    networking.firewall = {
      allowedTCPPorts = [ 8096 ];
      allowedUDPPorts = [ 7359 ]; # client discovery
    };

    # The nixpkgs services.jellyfin module used to create this user; keep it
    # so /var/lib/jellyfin keeps its named owner.
    users.users.jellyfin = {
      isSystemUser = true;
      group = "jellyfin";
    };
    users.groups.jellyfin = { };
    users.users.jellyfin.extraGroups = [ "media" ];

    # Jellyfin runs as a Docker container (official image) instead of the
    # nixpkgs service, so the image is the update mechanism: floating tag +
    # pull = "always" means `systemctl restart docker-jellyfin` pulls the
    # current image and recreates the container, no nixos-rebuild involved.
    virtualisation.oci-containers.containers.jellyfin = {
      image = "jellyfin/jellyfin:latest";
      pull = "always";
      # Host networking keeps two behaviors of the native service working:
      # the sing-box loopback proxy below, and DLNA/client discovery
      # broadcasts — neither reaches the host from a bridge network. The
      # container then listens on 8096 directly, like the native service did.
      extraOptions = [
        "--network=host"
        # Match the native unit's UMask = "0077".
        "--umask=0077"
      ];
      environment = optionalAttrs cfg.sing-box.enable {
        # Because most of the websites that jellyfin gets its metadata from
        # e.g tvdb and tmdb are blocked or not reachable in my country i use
        # a proxy to bypass that (sing-box) so this is only set when the proxy
        # service is on. With host networking 127.0.0.1 is the host's
        # loopback, same as the native service had.
        http_proxy = "socks5h://127.0.0.1:10808";
        https_proxy = "socks5h://127.0.0.1:10808";
      };
      volumes = [
        # The official image runs jellyfin with --datadir /config --cachedir
        # /cache; the native service used /var/lib/jellyfin (with config/ and
        # log/ inside it) and /var/cache/jellyfin, so these map 1:1.
        "/var/lib/jellyfin:/config"
        "/var/cache/jellyfin:/cache"
      ]
      # Media libraries, at the same path as on the host.
      ++ map (m: "${m}:${m}") cfg.jellyfin.mounts;
    };
  };
}

{
  config.custom.system = {
    services = {
      jellyfin.enable = true;
      lidarr.enable = true;
      prowlarr.enable = true;
      radarr.enable = true;
      sing-box.enable = true;
      sonarr.enable = true;
    };

    fs.zfs.enable = true;

    # The media stack (jellyfin/sonarr/radarr/prowlarr) runs as Docker
    # containers; see docs/media-containers.md.
    virtualisation.docker.enable = true;
  };
}

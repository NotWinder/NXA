{ lib
, pkgs
, ...
}:
let
  inherit (lib) mkEnableOption mkOption mkPackageOption types;
in
{
  imports = [
    ./networking.nix
  ];

  options.custom.system = {
    services = {
      sing-box = {
        enable = mkEnableOption "sing-box service";
        package = mkPackageOption pkgs "sing-box" { };

        user = mkOption {
          type = types.str;
          default = "sing-box";
          description = "User to run the sing-box service as.";
        };

        group = mkOption {
          type = types.str;
          default = "sing-box";
          description = "Group to run the sing-box service as.";
        };
      };

      # Media containers (modules/system/services/). The per-service
      # settings.host/port options were dead — the only value ever read was
      # searxng.settings.port, and searxng was removed in the 2026-12 review
      # (P3). The mounts options below ARE consumed by the container modules.
      jellyfin = {
        enable = mkEnableOption "Jellyfin media service";

        # Host paths bind-mounted into the container at the same path, so
        # paths configured inside the app (library roots, download folders)
        # keep working. Override per host when the library lives elsewhere.
        mounts = mkOption {
          type = types.listOf types.str;
          default = [ "/mnt/media" ];
          description = "Host paths mounted into the container at the same path";
        };
      };

      sonarr = {
        enable = mkEnableOption "Sonarr media service";

        # See the jellyfin.mounts explanation.
        mounts = mkOption {
          type = types.listOf types.str;
          default = [ "/mnt/media" ];
          description = "Host paths mounted into the container at the same path";
        };
      };

      radarr = {
        enable = mkEnableOption "Radarr media service";

        # See the jellyfin.mounts explanation.
        mounts = mkOption {
          type = types.listOf types.str;
          default = [ "/mnt/media" ];
          description = "Host paths mounted into the container at the same path";
        };
      };

      prowlarr.enable = mkEnableOption "Prowlarr media service";

      lidarr.enable = mkEnableOption "Lidarr media service";

      slskd.enable = mkEnableOption "Slskd media service";
    };
  };
}

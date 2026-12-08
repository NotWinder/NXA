# Media containers (jellyfin, sonarr, radarr, prowlarr)

These four services run as Docker containers deployed by NixOS
(`virtualisation.oci-containers` with the Docker backend), declared in
`modules/system/services/{jellyfin,sonarr,radarr,prowlarr}.nix` and enabled
per host with `custom.system.services.<name>.enable`. The Docker images are
the update mechanism — updating an app does not need a NixOS rebuild.

## Updating an app

The containers use floating `latest` tags with `pull = "always"`, so each
systemd unit pulls the current image every time it starts. To update:

```sh
systemctl restart docker-sonarr    # or docker-radarr / docker-prowlarr / docker-jellyfin
```

The oci-containers units remove and recreate their container on every start
(`docker run --rm`), so a restart is all it takes; reboots also pick up the
latest images.

## Data layout

Existing data is used in place — nothing was copied or migrated:

| service   | host path                                | container path |
|-----------|------------------------------------------|----------------|
| sonarr    | `/var/lib/sonarr/.config/NzbDrone`       | `/config`      |
| radarr    | `/var/lib/radarr/.config/Radarr`         | `/config`      |
| prowlarr  | `/var/lib/private/prowlarr`              | `/config`      |
| jellyfin  | `/var/lib/jellyfin`                      | `/config`      |
| jellyfin  | `/var/cache/jellyfin`                    | `/cache`       |

Notes:

- Prowlarr's nixpkgs service ran with `DynamicUser=`, whose real state
  directory lives under `/var/lib/private/` (`/var/lib/prowlarr` is only a
  symlink to it while the service runs) — the container mounts the real
  directory.
- The official Jellyfin image runs `jellyfin --datadir /config --cachedir
  /cache`; the native service used `/var/lib/jellyfin` (with `config/` and
  `log/` inside it) and `/var/cache/jellyfin`, so the mounts map 1:1.
- The media library and download folders are mounted at the same paths they
  have on the host, so library/root-folder/download paths configured in the
  apps keep working. Which paths get mounted is controlled per host by
  `custom.system.services.<name>.mounts` (default `[ "/mnt/media" ]`;
  brau1589 overrides it with `[ "/media" ]` plus
  `/home/winder/Downloads` for sonarr, where qBittorrent saves). Prowlarr
  gets no such mounts (it only manages indexers).

## Runtime details

- The containers run as **root** inside the container. The native services
  ran as dedicated users in the `media` group; the group's gid is assigned at
  activation and cannot be referenced from Nix, and Docker resolves
  `--group-add` names inside the image, so root was the pragmatic choice for
  keeping write access to `/mnt/media`. Files created in the library are now
  root-owned (they were owned by the service users before).
- The service users (`sonarr`, `radarr`, `jellyfin`) are still declared so
  existing files keep their named owners; they are otherwise unused.
- All four containers use **host networking**, exactly like the native
  services did: Sonarr reaches its download client (qBittorrent on
  `localhost:8080`) and Prowlarr over the host loopback, Jellyfin keeps the
  sing-box loopback proxy (`socks5h://127.0.0.1:10808`, only set when
  `custom.system.services.sing-box.enable`) and DLNA/client discovery
  broadcasts working, and every app binds its web port on the host directly
  (the repo-wide firewall is disabled).
- The old NixOS services are simply no longer enabled; on the next rebuild
  their units are stopped and disabled automatically.
- `lidarr` intentionally remains a native NixOS service.

## Images

- `linuxserver/sonarr:develop` (Docker Hub)
- `linuxserver/radarr:latest`, `linuxserver/prowlarr:latest` (Docker Hub)
- `jellyfin/jellyfin:latest` (official, Docker Hub)

Tag choice matters for the *arr images — the databases here were created by
the versions nixpkgs packaged (sonarr 5.0.0.2997, radarr 7.0.3.10918,
prowlarr 3.0.2.5780), and an image older than the database fails on its
schema (that is what happened when sonarr `latest` — still the v4 line at
LinuxServer — opened the v5 database on 2026-12-08):

- sonarr: v5 ships under the `develop` tag (5.0.0.x); `latest` is v4 → use
  `develop`.
- radarr: `latest` is 7.0.3.10918, equal to the packaged version → `latest`.
- prowlarr: `latest` (3.1.0.x) is newer than the packaged 3.0.2.x and
  migrates the database forward cleanly → `latest`.
- jellyfin: `latest` is 12.4, equal to the packaged version → `latest`.

Docker Hub is used instead of `lscr.io` (LinuxServer's own registry) because
lscr.io blob downloads stall on this network (observed 2026-12-08 on
brau1589); Docker Hub works, if slowly. LinuxServer publishes the same
images to both registries. Note the first pull after a switch can take a
while on a slow connection — later restarts only re-check the manifest and
download changed layers.

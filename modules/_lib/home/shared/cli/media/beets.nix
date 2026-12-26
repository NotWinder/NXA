{ config, lib, osConfig, ... }:
let
  inherit (lib.modules) mkIf;
  inherit (osConfig) custom;

  env = custom.usrEnv;
  prg = env.programs;

  beetsEnabled = prg.media.beets.enable;

  # MusicBrainz credentials are sops-managed (declared on the nixos side, see
  # modules/profiles/workstation.nix) and merged into the generated beets
  # config at activation time, so they never land in the nix store.
  musicbrainzUserPath = osConfig.sops.secrets.musicbrainz_user.path;
  musicbrainzPassPath = osConfig.sops.secrets.musicbrainz_pass.path;
in
{
  config = {
    assertions = mkIf beetsEnabled [
      {
        assertion =
          (osConfig.sops.secrets ? musicbrainz_user)
          && (osConfig.sops.secrets ? musicbrainz_pass);
        message = ''
          beets: sops secrets 'musicbrainz_user' and 'musicbrainz_pass' must be
          declared on the nixos side (see modules/profiles/workstation.nix).
        '';
      }
    ];

    programs.beets = mkIf beetsEnabled {
      enable = true;

      settings = {
        ui.color = true;
        directory = "${osConfig.services.mpd.settings.music_directory}/library";
        library = "${osConfig.services.mpd.settings.music_directory}/musiclibrary.db";

        clutter = [
          "Thumbs.DB"
          ".DS_Store"
          ".directory"
        ];

        plugins = [
          "duplicates"
          "edit"
          "fromfilename"
          "fuzzy"
          "info"
          "inline"
          "lyrics"
          "mbcollection"
          "mbsync"
          "mpdupdate"
          "replaygain"
          "unimported"
        ];

        import = {
          autotag = false;
          bell = true;
          copy = false;
          detail = true;
          log = "${osConfig.custom.system.homePath}/Media/Music/beets/importer.log";
          move = false;
          timid = true;
          write = false;
        };

        replace = {
          "\\ " = "-";
        };

        mpd = {
          host = "127.0.0.1";
          port = 6600;
        };

        lyrics = {
          auto = true;
        };

        replaygain.backend = "gstreamer";
        # musicbrainz.{user,pass} are appended at activation time (sops),
        # see home.activation.beetsMusicbrainzCredentials below.
      };
    };

    # The activation below replaces this symlink with a real file, which would
    # otherwise collide with the backup on the next switch.
    xdg.configFile = mkIf beetsEnabled { "beets/config.yaml".force = true; };

    home.activation.beetsMusicbrainzCredentials = mkIf beetsEnabled
      (lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        set -eu
        cfg="${config.xdg.configHome}/beets/config.yaml"
        target="$(readlink -f "$cfg")"
        tmp="$(mktemp)"
        cp "$target" "$tmp"
        # Escape backslashes and double quotes for a YAML double-quoted scalar.
        esc() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }
        {
          echo "musicbrainz:"
          printf '  user: "%s"\n' "$(esc "$(cat ${musicbrainzUserPath})")"
          printf '  pass: "%s"\n' "$(esc "$(cat ${musicbrainzPassPath})")"
        } >> "$tmp"
        rm -f "$cfg"
        mv "$tmp" "$cfg"
        chmod 600 "$cfg"
      '');
  };
}

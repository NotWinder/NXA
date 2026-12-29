{ config
, lib
, ...
}:
let
  inherit (lib) mkIf mkDefault;
in
{
  imports = [
    ./firejail.nix
    ./tor.nix
  ];

  config = {
    # Former workstation role (PLAN 2.2): tag + system security now ride on the
    # profile's enable flag, so the roles class only keeps graphical/headless/server.
    system.nixos.tags = mkIf config.custom.profiles.workstation.enable [ "workstation" ];

    custom.usrEnv = mkIf config.custom.profiles.workstation.enable {
      programs = {
        browsers = mkDefault [ "librewolf" ];
        terminals = mkDefault [ "alacritty" "ghostty" ];
        launchers = mkDefault [ "rofi" "tofi" ];

        default = {
          terminal = mkDefault "alacritty";
          browser = mkDefault "librewolf";
        };

        gui = {
          # Off until cache.nixos.org has it; it takes hours to compile.
          libreoffice.enable = false;
          obs.enable = mkDefault true;
          zathura.enable = true;
        };

        media = {
          beets.enable = mkDefault true;
          mpv.enable = mkDefault true;
          ncmpcpp.enable = mkDefault true;
        };
      };

      services.media.mpd.enable = mkDefault true;
    };

    # MusicBrainz credentials for beets, owned by the main user so the
    # home-manager activation can merge them into the beets config
    # (see modules/_lib/home/shared/cli/media/beets.nix).
    sops.secrets = mkIf config.custom.usrEnv.programs.media.beets.enable {
      musicbrainz_user = { owner = config.custom.system.mainUser; };
      musicbrainz_pass = { owner = config.custom.system.mainUser; };
    };
  };
}

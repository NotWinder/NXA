# anime-games-launcher (an-anime-team): universal anime games launcher
# driven by luau scripts, plus `anirun`, the bundled CLI for luau runtime
# evals. Host-specific opt-in — the shared `gaming` feature stays as-is.
# The launcher's `api.*` switches (sqlite/protobuf/torrent/portal/secrets)
# all default to true, so they are not restated here.
#
# Runtime deps of the game-integrations scripts (lua-proton/umu-launcher):
# python3 for the umu-run zipapp (provided by the workstation profile) and
# `steam-run` for the FHS env they wrap NixOS launches in. The latter is
# already in environment.systemPackages via programs.steam's `cfg.package.run`
# on this host (gaming feature), so it is deliberately not added again here.
{ inputs, ... }: {
  imports = [ inputs.anime-games-launcher.nixosModules.anime-games-launcher ];

  config.programs.anime-games-launcher = {
    enable = true;
    anirun.enable = true;
  };
}

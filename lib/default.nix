{ inputs, ... }:
let
  inherit (inputs.nixpkgs) lib;

  # Custom library extending nixpkgs.lib. Only helpers that are actually
  # consumed are exposed, at the top level — the old `extendedLib.*`
  # namespace had zero consumers outside this file (code review P3).
  nyxLib = self:
    let
      libArgs = { inherit inputs; lib = self; };

      builders = import ./builders.nix libArgs;
      hardware = import ./hardware.nix libArgs;
      systemd = import ./systemd.nix libArgs;
      themes = import ./themes.nix libArgs;
    in
    {
      inherit (builders) mkNixosSystem;
      inherit (hardware) isx86Linux;
      inherit (systemd) mkGraphicalService;
      inherit (themes) serializeTheme;

      xdgTemplate = ./xdg.nix;
    };

  extensions = lib.composeManyExtensions [
    (_: _: inputs.nixpkgs.lib)
    (_: _: inputs.flake-parts.lib)
  ];

  # Extend default library
  extendedLibrary = (lib.makeExtensible nyxLib).extend extensions;
in
{
  perSystem = {
    # Provide the extended library as the `lib` module argument for every
    # module in this flake (flake-parts would otherwise pass plain nixpkgs.lib).
    _module.args.lib = extendedLibrary;

    # The same extended library is also a flake output, for referencing it
    # from outside this flake.
    # (Ctrl+C and Ctrl+V is the developer way it seems.)
  };

  flake = {
    lib = extendedLibrary;
  };
}

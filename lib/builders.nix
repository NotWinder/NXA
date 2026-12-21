{ inputs
, lib
, ...
}:
let
  # inherit self from inputs
  inherit (inputs) self nixpkgs;
  inherit (lib.lists) singleton concatLists;
  inherit (lib.modules) mkDefault;
  inherit (lib.attrsets) recursiveUpdate;

  # global module path for nixos modules
  # while using nixosSystem, this will be set as a specialArgs internally
  modulesPath = "${nixpkgs}/nixos/modules";

  # mkNixosSystem is a convenient wrapper around lib.nixosSystem (which itself is a wrapper around lib.evalModules)
  # that allows us to abstract host creation and configuration with necessary modules and specialArgs pre-defined
  # or properly overridden compared to their nixpkgs default. This allows us to swiftly bootstrap a new system
  # when (not if) a new system is added to `hosts/default.nix` with minimum lines of code rewritten each time.
  # Ultimately this defines specialArgs we need and lazily merges any args and modules the host may choose
  # to pass to the builder.
  #
  # Note: we build on lib.nixosSystem rather than lib.evalModules directly —
  # nixosSystem is a shallow wrapper that passes the specialArgs/modules needed
  # to bootstrap a working NixOS system, and evaluating a system closure with
  # raw evalModules breaks e.g. documentation.nixos.enable (it evaluates the
  # module tree internally, where baseModules would be missing).
  mkNixosSystem =
    { withSystem
    , system
    , ...
    } @ args:
    withSystem system ({ inputs'
                       , self'
                       , ...
                       }:
    lib.nixosSystem {
      # specialArgs
      specialArgs = recursiveUpdate
        {
          inherit lib modulesPath;
          inherit inputs self inputs' self';
        }
        (args.specialArgs or { });

      # Modules
      modules = concatLists [
        (singleton {
          networking.hostName = args.hostname;

          nixpkgs = {
            hostPlatform = mkDefault args.system;
            flake.source = nixpkgs.outPath;
          };
        })

        # if host needs additional modules, append them
        (args.modules or [ ])
      ];
    });
in
{
  inherit mkNixosSystem;
}

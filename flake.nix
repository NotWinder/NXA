{
  description = "NXA (Nix Automata)";

  inputs = {
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    systems.url = "github:nix-systems/default";

    import-tree.url = "github:denful/import-tree";

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dms = {
      # personal fork, pinned so that `nix flake update` does not move it
      url = "github:duxlabs-dev/dux-shell/52f8e6d44ec9b71078787df55e31fa548709e003";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # hyprland keeps its own nixpkgs so that its binary cache matches;
    # hyprlock and hyprpaper follow it.
    hyprland.url = "github:hyprwm/Hyprland";
    hyprlock = {
      url = "github:hyprwm/hyprlock";
      inputs = {
        nixpkgs.follows = "hyprland/nixpkgs";
        systems.follows = "hyprland/systems";
      };
    };

    hyprpaper = {
      url = "github:hyprwm/hyprpaper";
      inputs = {
        nixpkgs.follows = "hyprland/nixpkgs";
        systems.follows = "hyprland/systems";
      };
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Deployment (modules/deploy.nix). Pinned to the minor version of the
    # `colmena` CLI in nixpkgs: the colmenaHive schema must match it.
    colmena = {
      url = "github:zhaofengli/colmena/v0.5.0";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        stable.follows = "nixpkgs";
      };
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Personal collection of packages and modules
    # that are too unstable or too personal for nixpkgs.
    nyxexprs = {
      url = "github:NotAShelf/nyxexprs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    claude-desktop-nix = {
      url = "github:tomsch/claude-desktop-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    winpaper = {
      url = "github:notwinder/winpaper";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    # Universal anime games launcher (luau-script driven) with its NixOS
    # module; opted into per-host (brau1589), not part of the shared
    # gaming feature.
    anime-games-launcher = {
      url = "github:an-anime-team/anime-games-launcher";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ { flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;

      imports = [
        # Auto-load the aspect files at the top of `modules/` into the
        # flake-parts module space (the `flake.modules.nixos.<name>` registry).
        # The legacy NixOS module trees are excluded here: they are consumed by
        # hosts via the registry's coarse aspects (base/system/hardware/nix/
        # virt/profiles wrap these trees). Role aspect files at the top level
        # of `modules/roles/` auto-load; `modules/_lib/` is skipped by
        # import-tree's `/_` convention.
        ((
          (inputs.import-tree).filter (path:
            builtins.match ".*/(options|system|hardware|nix|virt|profiles)/.*" path == null)
        )
          ./modules)
        # Declares options.flake.modules (the aspect registry). Lives in
        # modules/_lib so import-tree skips it; loaded here explicitly.
        ./modules/_lib/registry.nix
        ./hosts
        ./lib
      ];
    };
}

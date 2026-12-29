{ pkgs, lib, inputs', config, ... }: {
  # khal's sphinx man builder produces no output on current nixpkgs, which
  # fails the build ("failed to produce output path for output 'man'").
  nixpkgs.overlays = [
    (_: prev: {
      khal = prev.khal.overrideAttrs (o: {
        postFixup = (o.postFixup or "") + "mkdir -p $man";
      });

      # This end-to-end test exits with code 127 in the build sandbox.
      glab-tui = prev.glab-tui.overrideAttrs (o: {
        checkFlags = (o.checkFlags or [ ]) ++ [ "--skip=config::test_missing_config_presets" ];
      });

      # fastmcp: the storage snapshot test lacks the new `issuer` field, which
      # breaks mcp-nixos (NixOS/nixpkgs#607352). Drop once fixed upstream.
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (_: pyPrev: {
          fastmcp = pyPrev.fastmcp.overridePythonAttrs (o: {
            disabledTests = (o.disabledTests or [ ]) ++ [ "test_storage_data_structure" ];
            # timing-sensitive, fails on CI runners
            disabledTestPaths = (o.disabledTestPaths or [ ]) ++ [ "tests/server/middleware/test_ping.py" ];
          });
        })
      ];
    })
  ];

  environment.systemPackages = with pkgs; [
    ansible
    cachix
    colmena
    tmux
    vpnc
  ] ++ lib.optionals config.custom.profiles.workstation.enable [
    # AI tooling + MCP servers: workstations only. Headless/server hosts
    # (lorian) don't get them (code review P1.7).
    opencode
    opencode-desktop
    claude-code
    codex
    inputs'.claude-desktop-nix.packages.default

    # opencode MCP servers
    mcp-server-filesystem
    context7-mcp
    mcp-nixos
  ];
}

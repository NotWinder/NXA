{ pkgs, lib, inputs', config, ... }: {
  # khal's sphinx man builder produces no output on current nixpkgs, which
  # fails the build ("failed to produce output path for output 'man'").
  nixpkgs.overlays = [
    (_: prev: {
      khal = prev.khal.overrideAttrs (o: {
        postFixup = (o.postFixup or "") + "mkdir -p $man";
      });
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
    chatgpt
    graphify

    # opencode MCP servers
    mcp-server-filesystem
    context7-mcp
    mcp-nixos
  ];
}

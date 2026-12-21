{ lib, ... }:
let
  inherit (lib) mkEnableOption;
in
{
  options.custom.system.networking = {
    # NOTE: nftables.enable is deliberately kept even though nothing
    # implements it yet — the firewall re-enable investigation (code review
    # P2.2, deferred by the owner) is expected to consume it. The dead
    # optimizeTcp and tailscale.isClient/isServer options were removed in
    # the 2026-12 review (P3): nothing read them.
    nftables = {
      enable = mkEnableOption "the nftables firewall";
    };

    netbird = {
      enable = mkEnableOption "NetBird zero-config mesh VPN";
    };

    tailscale = {
      enable = mkEnableOption "Tailscale zero-config VPN";
    };
  };
}

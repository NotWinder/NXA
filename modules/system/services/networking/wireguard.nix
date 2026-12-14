{ config, lib, ... }:
with lib; let
  sys = config.custom.system;
  cfg = sys.services.networking.wireguard;
in
{
  config = mkIf cfg.enable {
    sops.secrets.wireguard_private_key = {
      mode = "0600";
      owner = "root";
    };

    networking.wireguard.interfaces.wg0 = {
      ips = [ "10.10.0.3/24" ];
      privateKeyFile = config.sops.secrets.wireguard_private_key.path;
      peers = [
        {
          publicKey = "uznv5QH9TdbEmD5/P4/bZQfpJfHyWzpiNqAiupPcy2o=";
          endpoint = "195.211.44.77:51821";
          # Break-glass to the NEW pve (tailnet retired ~2026-11-26; netbird is
          # the operational access path). Port 51821 because netbird's wt0 —
          # a kernel wireguard interface — owns 51820 on pve. 10.10.1.0/24 is
          # NOT routed here: it is the fleet LAN — reach it via netbird, or
          # ssh -J through this peer (10.10.0.1). The pve side keeps the peer
          # in /etc/wireguard/wg0.conf (mirrored in infra/nix, pve/etc/).
          allowedIPs = [ "10.10.0.0/24" ];
          persistentKeepalive = 25;
        }
      ];
    };
  };
}

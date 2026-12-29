{
  networking.firewall = {
    enable = true;

    # Ports that Docker publishes (80, 443, 8081) bypass this firewall.
    allowedTCPPorts = [
      53 # coredns
      8096 # jellyfin
      8989 # sonarr
      9696 # prowlarr
    ];
    allowedUDPPorts = [
      53 # coredns
      7359 # jellyfin discovery
    ];

    # containers reaching the host, and the sing-box tunnel
    trustedInterfaces = [ "docker0" "br-+" "sb-tun" ];
  };

  services.syncthing.openDefaultPorts = true;
}

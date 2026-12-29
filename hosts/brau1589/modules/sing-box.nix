# System-wide tunnel into the proxy that Happ provides on 127.0.0.1:10808.
# Off at boot; toggle it with `sb`.
{ config, lib, pkgs, ... }: {
  sops.secrets.sing_box_direct_domain = { };

  services.sing-box = {
    enable = true;
    settings = lib.importJSON ./sing-box.json;
  };

  systemd.services.sing-box.wantedBy = lib.mkForce [ ];

  # let the main user toggle this one unit without a password
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          action.lookup("unit") == "sing-box.service" &&
          ["start", "stop", "restart"].indexOf(action.lookup("verb")) >= 0 &&
          subject.user == "${config.custom.system.mainUser}") {
        return polkit.Result.YES;
      }
    });
  '';

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "sb" ''
      if systemctl is-active --quiet sing-box; then
        systemctl stop sing-box && echo "sing-box off"
      elif ${pkgs.iproute2}/bin/ss -Hltn 'sport = :10808' | grep -q .; then
        systemctl start sing-box && echo "sing-box on"
      else
        echo "Connect Happ first: nothing is listening on 10808" >&2
        exit 1
      fi
    '')
  ];
}

{ config
, lib
, ...
}:
let
  cfg = config.custom.system.services.sing-box;
in
{
  config = lib.mkIf cfg.enable {
    # Without `services.sing-box.settings` the upstream unit reads
    # /etc/sing-box, where a hand-placed config.json survives restarts.
    services.sing-box = {
      enable = true;
      inherit (cfg) package;
    };
  };
}

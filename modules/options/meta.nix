# cridit to raf (https://github.com/NotAShelf) (both comments and the code):
{ config
, lib
, ...
}:
let
  inherit (lib.options) mkOption;
  inherit (lib.types) str;
in
{
  # NOTE: config.meta lives outside the config.custom.* convention; moving it
  # under custom.meta is a P4 item (code review). The dead meta.system and
  # meta.nodeAddress options were removed in the 2026-12 review (P3).
  options.meta = {
    hostname = mkOption {
      type = str;
      default = config.networking.hostName;
      readOnly = true;
      description = ''
        The canonical hostname of the machine.

        Is usually used to identify, i.e., name machines internally.
      '';
    };
  };
}

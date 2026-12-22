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
  options.custom.meta = {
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

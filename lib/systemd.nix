{ lib, ... }:
let
  inherit (lib.attrsets) recursiveUpdate;

  # make a service that is a part of the graphical session target
  mkGraphicalService = recursiveUpdate {
    Unit.PartOf = [ "graphical-session.target" ];
    Unit.After = [ "graphical-session.target" ];
    Install.WantedBy = [ "graphical-session.target" ];
  };
in
{
  inherit mkGraphicalService;
}

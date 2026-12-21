{ lib, ... }:
let
  inherit (lib.strings) toLower replaceStrings;

  # serializeTheme "serializes" a theme name literal to fit uniform
  # theme "slug" format. This is used in my internal theming module to
  # identify themes by "Theme Name" and "theme-name" interchangeably.
  # "A String With Whitespaces" -> "a-string-with-whitespaces"
  serializeTheme = inputString: toLower (replaceStrings [ " " ] [ "-" ] inputString);
in
{
  inherit serializeTheme;
}

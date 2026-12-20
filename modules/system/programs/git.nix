{ pkgs, lib, config, ... }: {
  programs.git = {
    enable = true;
    package = pkgs.gitMinimal;
  };
  # Fixes dolphin not having mime types: point /etc directly at the menu file
  # shipped by plasma-workspace. The old runCommandLocal wrapper built a
  # derivation at eval time (the opposite of the IFD-avoidance it claimed);
  # a direct source reference needs no build at all (code review P1.11).
  environment.etc."/xdg/menus/applications.menu".source =
    "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";
}

{
  users.users.syncthing.extraGroups = [ "media" ];
  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
  };
}

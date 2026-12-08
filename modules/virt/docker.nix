{ lib
, config
, ...
}:
let
  inherit (lib) mkIf mkMerge;
  inherit (config) custom;

  virt = custom.system.virtualisation;
in
{
  config = mkMerge [
    {
      # Containers declared via virtualisation.oci-containers (the media stack
      # in modules/system/services/) run on the Docker engine; the nixpkgs
      # default would be Podman for stateVersion >= 22.05.
      virtualisation.oci-containers.backend = lib.mkDefault "docker";
    }
    (mkIf virt.docker.enable {
      virtualisation = {
        docker = {
          enable = true;
          storageDriver = virt.docker.storageDriver;
          extraOptions = "--data-root=${virt.docker.dataRoot}";
        };
      };
    })
  ];
}

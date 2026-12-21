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
    (mkIf virt.docker.enable {
      virtualisation = {
        # Containers declared via virtualisation.oci-containers (the media stack
        # in modules/system/services/) run on the Docker engine; the nixpkgs
        # default would be Podman for stateVersion >= 22.05. Scoped to
        # docker-enabled hosts (code review P2.3).
        oci-containers.backend = lib.mkDefault "docker";
        docker = {
          enable = true;
          storageDriver = virt.docker.storageDriver;
          extraOptions = "--data-root=${virt.docker.dataRoot}";
        };
      };
    })
  ];
}

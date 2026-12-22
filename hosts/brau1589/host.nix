{ ... }: {
  imports = [
    ./fs.nix
    ./modules
  ];

  config = {
    boot.binfmt.emulatedSystems = [ "i686-linux" ];
  };
}

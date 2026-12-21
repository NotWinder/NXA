{ lib, ... }: {
  flake.modules.nixos.graphical = {
    config = {
      system.nixos.tags = [ "graphical" ];

      custom.system = {
        video.enable = lib.mkDefault true;
        sound.enable = lib.mkDefault true;
        bluetooth.enable = lib.mkDefault true;

        # virtualisation.enable gates the k8s tooling
        # (modules/virt/kubernetese.nix). The container/VM engines are
        # per-host opt-ins now (code review P2.3): docker for the media
        # stack (cipher, brau1589), qemu for nobody (module stays opt-in).
        virtualisation.enable = lib.mkDefault true;

        # NOTE: Tor on desktops is the product of TWO independent gates —
        # this mkDefault AND the workstation profile being enabled
        # (modules/profiles/tor.nix). Flipping either one turns Tor off
        # (code review P2.5).
        security.tor.enable = lib.mkDefault true;
      };
    };
  };
}

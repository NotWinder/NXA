{ pkgs, lib, config, ... }: {
  config = {
    # Kubernetes tooling rides on the virtualisation flag (set by the
    # graphical role): desktops keep it, headless/server hosts don't
    # (code review P1.7). Also wires up the previously-dead
    # custom.system.virtualisation.enable option.
    environment.systemPackages = with pkgs;
      lib.optionals config.custom.system.virtualisation.enable [
        kubectl
        kind
        minikube
        kubernetes-helm
        kompose
      ];
  };
}

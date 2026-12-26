{ config, lib, pkgs, ... }:
let
  windscribe = pkgs.callPackage ../../../pkgs/windscribe { };
  # Wrapper sources must exist at build time, and /opt/windscribe does not.
  windscribeLauncher = pkgs.runCommandCC "windscribe-launcher" { } ''
    printf '%s\n' '#include <unistd.h>' \
      'int main(int c, char **v) { execv("/opt/windscribe/Windscribe", v); return 127; }' > main.c
    $CC -O2 main.c -o $out
  '';
  windscribeTools = pkgs.buildEnv {
    name = "windscribe-tools";
    pathsToLink = [ "/bin" ];
    ignoreCollisions = true;
    paths = with pkgs; [
      bash
      coreutils
      findutils
      gawk
      gnugrep
      gnused
      iproute2
      iputils
      iw
      kmod
      net-tools
      networkmanager
      nftables
      # systemd also ships a resolvconf, which needs systemd-resolved.
      (lib.hiPrio config.networking.resolvconf.package)
      procps
      psmisc
      sudo
      systemd
      util-linux
    ];
  };
in
{
  # off in the flake checks: CI cannot download the .deb (see modules/dev.nix)
  options.custom.windscribe.enable = lib.mkEnableOption "the Windscribe VPN client" // { default = true; };

  config = lib.mkIf config.custom.windscribe.enable {
    # keep the hand-downloaded .deb from being garbage collected
    system.extraDependencies = [ windscribe.src ];

    environment.systemPackages = [ windscribe ];

    environment.etc."windscribe/platform".text = "linux_deb_x64\n";

    environment.etc."windscribe/autostart/windscribe.desktop".source =
      "${windscribe}/etc/windscribe/autostart/windscribe.desktop";

    users.groups.windscribe = { };
    users.users.windscribe = {
      isSystemUser = true;
      group = "windscribe";
    };

    # The helper only accepts executables whose real path is /opt/windscribe,
    # so bind mount the package there (a symlink would resolve to the store).
    systemd.mounts = [{
      what = "${windscribe}/opt/windscribe";
      where = "/opt/windscribe";
      type = "none";
      options = "bind,ro";
      wantedBy = [ "local-fs.target" ];
    }];

    # The .deb makes the GUI setgid windscribe to reach the helper's socket.
    security.wrappers.windscribe = {
      source = "${windscribeLauncher}";
      owner = "root";
      group = "windscribe";
      setgid = true;
    };

    systemd.services.windscribe-helper = {
      description = "Windscribe helper service";
      before = [ "network-pre.target" ];
      wants = [ "network-pre.target" ];
      wantedBy = [ "multi-user.target" ];
      unitConfig.RequiresMountsFor = "/opt/windscribe";
      serviceConfig = {
        ExecStart = "/opt/windscribe/helper";
        # The helper resets PATH to the FHS directories, so provide the tools
        # there, visible to this service and its children only.
        BindReadOnlyPaths = map (dir: "${windscribeTools}/bin:${dir}")
          [ "/usr/bin" "/usr/sbin" "/bin" "/sbin" ];
      };
    };
  };
}

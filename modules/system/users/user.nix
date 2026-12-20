{ config
, lib
, ...
}:
let
  inherit (lib) optionals;
  inherit (config) custom;

  sys = custom.system;
  prg = custom.usrEnv.programs;
in
{
  users.groups.media = { };

  # sops-managed password hash for the main user (secrets/secrets.yaml).
  # With the default `users.mutableUsers = true` it is applied when the user
  # is first created; existing users keep whatever password they set. Rotate
  # by updating the secret and rebuilding. `neededForUsers` places it in the
  # initrd so fresh installs can create the user with a password.
  sops.secrets.main_user_password_hash = {
    neededForUsers = true;
  };

  users.users.${sys.mainUser} = {
    isNormalUser = true;

    # Home directory
    createHome = true;
    home = "${sys.homePath}";

    shell = sys.defaultUserShell;

    hashedPasswordFile = config.sops.secrets.main_user_password_hash.path;
    extraGroups =
      [
        "wheel"
        "systemd-journal"
        "audio"
        "video"
        "input"
        "plugdev"
        "lp"
        "tss"
        "power"
        "nix"
        "network"
        "networkmanager"
        "wireshark"
        "mysql"
        "docker"
        "podman"
        "git"
        "libvirtd"
        "media"
      ]
      ++ optionals prg.cli.adb.enable [
        "adbusers"
      ];
  };
}

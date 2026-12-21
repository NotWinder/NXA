{ config, ... }:
let
  sys = config.custom.system;
in
{
  services.openssh = {
    enable = true;
    openFirewall = true; # the ssh port(s) should be automatically passed to the firewall's allowedTCPports
    ports = [ 22 ]; # the port(s) openssh daemon should listen on

    # Hardening (code review P2.1): keys only. The password-hash secret
    # (modules/system/users/user.nix) exists solely for user creation on
    # fresh installs. Revisit AllowGroups = [ "wheel" ] if a non-wheel user
    # ever needs ssh.
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "prohibit-password";
    };
  };

  # Inbound key management: nothing used to populate authorized_keys (the ssh
  # feature only provisioned the *outbound* keypair), so key-only auth would
  # have locked everyone out. Public keys are not secret, so the managed key
  # is a plain string here (authorizedKeys.keyFiles would be read at eval
  # time and cannot point at runtime sops paths). Note: nix now owns
  # ~/.ssh/authorized_keys; keys added by hand on a host are replaced by this
  # on the next switch.
  users.users.${sys.mainUser}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExn1Qtb6000LgSif7xlqI+3BgmpU7xpNOPo7uO47rgS notwinder@gmail.com"
  ];
}

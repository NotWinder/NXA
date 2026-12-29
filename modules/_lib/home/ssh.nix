{ osConfig
, ...
}:
let
  sys = osConfig.custom.system;
in
{
  config = {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      # the server list is private: it lives in the ssh_hosts sops secret
      includes = [ osConfig.sops.secrets.ssh_hosts.path ];
      settings = {
        "github.com" = {
          hostname = "github.com";
          user = "git";
          identityFile = "${sys.homePath}/.ssh/id_ed25519";
          identitiesOnly = true;
        };
      };
    };
  };
}

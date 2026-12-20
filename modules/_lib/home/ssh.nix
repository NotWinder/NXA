{ config
, osConfig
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
      settings = {
        "github.com" = {
          hostname = "github.com";
          user = "git";
          identityFile = "${sys.homePath}/.ssh/id_ed25519";
          identitiesOnly = true;
        };

        # Managed hosts (nixos-anywhere fleet + LAN infrastructure).
        artifacts-01 = {
          hostname = "10.10.1.71";
          user = "artifacts";
        };
        builder = {
          hostname = "10.10.1.70";
          user = "builder";
        };
        clickhouse-01 = {
          hostname = "10.10.1.29";
          user = "clickhouse-admin";
        };
        cp-01 = {
          hostname = "10.10.1.100";
          user = "cp-01";
        };
        cp-02 = {
          hostname = "10.10.1.101";
          user = "cp-02";
        };
        cp-03 = {
          hostname = "10.10.1.102";
          user = "cp-03";
        };
        database-01 = {
          hostname = "10.10.1.31";
          user = "database";
        };
        dns01 = {
          hostname = "10.10.1.60";
          user = "dns";
        };
        dns02 = {
          hostname = "10.10.1.54";
          user = "dns";
        };
        edge-01 = {
          hostname = "10.10.1.58";
          user = "edge";
        };
        edge-02 = {
          hostname = "10.10.1.59";
          user = "edge";
        };
        gitlab-01 = {
          hostname = "10.10.1.106";
          user = "gitlab";
          port = 2222;
        };
        lb01 = {
          hostname = "10.10.1.111";
          user = "lb";
        };
        lb02 = {
          hostname = "10.10.1.112";
          user = "lb";
        };
        legacy-apps-01 = {
          hostname = "10.10.1.80";
          user = "legacy";
        };
        legacy-db-01 = {
          hostname = "10.10.1.81";
          user = "legacydb";
        };
        netbird = {
          hostname = "10.10.1.73";
          user = "netbird";
        };
        proxy = {
          hostname = "10.10.1.69";
          user = "proxy";
        };
        starbot-db-01 = {
          hostname = "10.10.1.42";
          user = "starbotdb";
        };
        vault-01 = {
          hostname = "10.10.1.72";
          user = "vault-admin";
        };
        worker-01 = {
          hostname = "10.10.1.103";
          user = "worker-01";
        };
        worker-02 = {
          hostname = "10.10.1.104";
          user = "worker-02";
        };
        worker-03 = {
          hostname = "10.10.1.105";
          user = "worker-03";
        };
        worker-04 = {
          hostname = "10.10.1.108";
          user = "worker-04";
        };
        worker-05 = {
          hostname = "10.10.1.109";
          user = "worker-05";
        };

        # Remaining company/legacy hosts (deduplicated and pruned 2026-12-21;
        # see docs/code-review-2026-12-21.md, P0.6).
        comp-germany = {
          hostname = "65.109.179.188";
          user = "root";
        };
        comp-hiddify = {
          hostname = "65.109.211.222";
          user = "root";
        };
        comp-mohammad = {
          hostname = "10.10.1.57";
          user = "mohammad";
          port = 2256;
        };
        comp-park = {
          hostname = "178.131.105.131";
          user = "park";
          port = 2248;
        };
        comp-pve = {
          hostname = "195.211.44.77";
          user = "root";
        };
        comp-scrapyd-cluster-108 = {
          hostname = "10.10.1.34";
          user = "root";
        };
        comp-scrapyd-cluster-109 = {
          hostname = "10.10.1.36";
          user = "root";
        };
        comp-waf-manage = {
          hostname = "10.10.1.8";
          user = "root";
          port = 2256;
        };
        comp-yektanet = {
          hostname = "10.10.1.40";
          user = "root";
        };
        comp-ganje-crawler = {
          hostname = "10.10.1.33";
          user = "root";
        };
      };
    };
  };
}

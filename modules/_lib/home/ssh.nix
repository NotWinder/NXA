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

        # Canonical aliases for the managed hosts in nixos-anywhere.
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
        worker-06 = {
          hostname = "10.10.2.106";
          user = "worker-06";
        };
        worker-07 = {
          hostname = "10.10.2.107";
          user = "worker-07";
        };

        comp-traefik1 = {
          hostname = "10.10.1.58";
          user = "traefik";
        };
        comp-traefik2 = {
          hostname = "10.10.1.59";
          user = "traefik";
        };
        comp-starhub-old = {
          hostname = "87.248.153.68";
          user = "root";
          port = 9011;
        };
        comp-pve = {
          hostname = "195.211.44.77";
          user = "root";
        };
        comp-ghahreman = {
          hostname = "78.157.40.195";
          user = "rasool";
          port = 2083;
        };
        comp-monitoring-elk1 = {
          hostname = "10.10.1.62";
          user = "elk";
        };
        comp-proxy = {
          hostname = "10.10.1.69";
          user = "portal";
        };
        comp-ci-shared-1 = {
          hostname = "10.10.1.220";
          user = "ci";
        };
        comp-ci-shared-2 = {
          hostname = "10.10.1.221";
          user = "ci";
        };
        comp-ci-build-1 = {
          hostname = "10.10.1.222";
          user = "ci";
        };
        comp-ci-deploy-1 = {
          hostname = "10.10.1.223";
          user = "ci";
        };
        comp-ai = {
          hostname = "10.10.1.35";
          user = "bert_service";
        };
        comp-avid = {
          hostname = "10.10.1.116";
          user = "avid";
        };
        comp-clickhouse = {
          hostname = "10.10.1.29";
          user = "clickhouse";
        };
        comp-n8n = {
          hostname = "10.10.1.55";
          user = "n8n";
        };
        comp-dns01 = {
          hostname = "10.10.1.60";
          user = "dns";
        };
        comp-dns02 = {
          hostname = "10.10.1.54";
          user = "dns";
        };
        comp-ganje = {
          hostname = "10.10.1.28";
          user = "ganje";
        };
        comp-ganje-crawler = {
          hostname = "10.10.1.33";
          user = "root";
        };
        comp-ganje-db = {
          hostname = "10.10.1.31";
          user = "root";
        };
        comp-germany = {
          hostname = "65.109.179.188";
          user = "root";
        };
        comp-hiddify = {
          hostname = "65.109.211.222";
          user = "root";
        };
        comp-tools = {
          hostname = "10.10.1.43";
          user = "root";
        };
        comp-nexus-01 = {
          hostname = "10.10.1.71";
          user = "root";
        };
        comp-vault-01 = {
          hostname = "10.10.1.72";
          user = "vault-admin";
          proxyJump = "comp-proxmox";
        };
        comp-mohammad = {
          hostname = "10.10.1.57";
          user = "mohammad";
          port = 2256;
        };
        comp-monitor = {
          hostname = "10.10.1.27";
          user = "monitor";
        };
        comp-nixos = {
          hostname = "10.10.1.44";
          user = "nixos";
        };
        comp-park = {
          hostname = "178.131.105.131";
          user = "park";
          port = 2248;
        };
        comp-proxmox = {
          hostname = "100.64.0.1"; # tailnet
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
        comp-starbot = {
          hostname = "10.10.1.39";
          user = "starbot";
        };
        comp-starhub = {
          hostname = "10.10.1.63";
          user = "starhub";
        };
        comp-starhub-prod = {
          hostname = "45.156.185.29";
          user = "root";
          port = 9011;
        };
        comp-starbot-db = {
          hostname = "10.10.1.42";
          user = "root";
        };
        comp-test = {
          hostname = "10.10.1.41";
          user = "test";
        };
        comp-waf = {
          hostname = "10.10.1.4";
          user = "waf";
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
        comp-zaris-manage = {
          hostname = "10.10.1.37";
          user = "zaris";
        };
        comp-jarvis = {
          hostname = "10.10.1.52";
          user = "root";
        };
        comp-tata = {
          hostname = "87.248.131.130";
          user = "root";
          port = 9011;
        };
        comp-rr-n8n-main-node = {
          hostname = "91.107.188.207";
          user = "root";
        };
        comp-rr-n8n-main-worker-1 = {
          hostname = "91.107.181.33";
          user = "root";
        };
        comp-rr-n8n-main-worker-2 = {
          hostname = "91.107.168.181";
          user = "root";
        };
        comp-k8s-cp-01 = {
          hostname = "10.10.1.100";
          user = "cp-01";
        };
        comp-k8s-cp-02 = {
          hostname = "10.10.1.101";
          user = "cp-02";
        };
        comp-k8s-cp-03 = {
          hostname = "10.10.1.102";
          user = "cp-03";
        };
        comp-k8s-worker-01 = {
          hostname = "10.10.1.103";
          user = "worker-01";
        };
        comp-k8s-worker-02 = {
          hostname = "10.10.1.104";
          user = "worker-02";
        };
        comp-k8s-worker-03 = {
          hostname = "10.10.1.105";
          user = "worker-03";
        };
        comp-digiarka = {
          hostname = "10.10.1.65";
          user = "digiarka";
        };
        comp-tax = {
          hostname = "10.10.1.66";
          user = "tax";
        };
        comp-monitoring-graphana = {
          hostname = "10.10.1.67";
          user = "graphana";
        };
      };
    };
  };
}

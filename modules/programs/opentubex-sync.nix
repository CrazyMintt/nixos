{ lib, config, ... }:

{
  virtualisation.oci-containers.backend = "podman";

  virtualisation.oci-containers.containers.opentubex-sync = {
    image = "ghcr.io/opentubex/sync-server:latest-sqlite";

    environmentFiles = [ "/etc/opentubex-sync.env" ];

    environment = {
      DATABASE_URL = "./data/db.sqlite";
      TRUST_FORWARDED_FOR = "true";
      TRUSTED_PROXY_HOPS = "1";
      ALLOW_REGISTRATION = "true";
    };

    volumes = [ "/mnt/hd1/opentubex-sync:/app/data" ];
    ports = [ "127.0.0.1:8080:8080" ];
  };

  systemd.tmpfiles.rules = [
    "d /mnt/hd1/opentubex-sync 0750 10001 10001 -"
  ];

  systemd.services."podman-opentubex-sync".unitConfig.RequiresMountsFor = "/mnt/hd1";

  systemd.services.tailscale-serve.script = lib.mkAfter ''
    ${config.services.tailscale.package}/bin/tailscale serve --bg --https=8444 http://127.0.0.1:8080
  '';
}

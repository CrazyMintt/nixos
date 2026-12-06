{ config, lib, pkgs, ... }:

let
  port = 7557;
  musicPort = 7558;
  adminHash = "$$6$$8KioXjZ4s5ZZ5DXm$$DxbbpQWVwP5OSV9s4xSAu79iD.Nnp8sgswNppLQ/8d35qhZtUN7PReCCvfbI84NEhNxtNghDFy8EMs1OvYZtr1";
in
{
  environment.systemPackages = [ pkgs.dufs ];

  users.groups.dufs = { };
  users.groups.music = { };
  users.users.dufs = {
    isSystemUser = true;
    group = "dufs";
    description = "dufs file server";
  };

  systemd.tmpfiles.rules = [
    "d /mnt/hd1/dufs 0750 dufs dufs - -"
    "d /mnt/hd1/music 2750 dufs music - -"
  ];

  systemd.services.dufs = {
    description = "Dufs file server";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    unitConfig.RequiresMountsFor = "/mnt/hd1";

    serviceConfig = {
      Type = "simple";
      User = "dufs";
      Group = "dufs";
      ExecStart = ''
        ${pkgs.dufs}/bin/dufs \
          --bind 127.0.0.1 \
          --port ${toString port} \
          --allow-upload \
          --allow-delete \
          --allow-search \
          --allow-archive \
          --auth admin:${adminHash}@/:rw \
          /mnt/hd1/dufs
      '';
      Restart = "on-failure";
      RestartSec = 5;

      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      ReadWritePaths = [ "/mnt/hd1/dufs" ];
    };
  };

  systemd.services.dufs-music = {
    description = "Dufs music file server";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    unitConfig.RequiresMountsFor = "/mnt/hd1";

    serviceConfig = {
      Type = "simple";
      User = "dufs";
      Group = "dufs";

      ExecStart = ''
        ${pkgs.dufs}/bin/dufs \
          --bind 127.0.0.1 \
          --port ${toString musicPort} \
          --allow-upload \
          --allow-delete \
          --allow-search \
          --allow-archive \
          --auth admin:${adminHash}@/:rw \
          /mnt/hd1/music
      '';

      Restart = "on-failure";
      RestartSec = 5;

      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;

      ReadWritePaths = [ "/mnt/hd1/music" ];
    };
  };

  systemd.services.tailscale-serve.script = lib.mkAfter ''
    ${config.services.tailscale.package}/bin/tailscale serve --bg --https=8445 http://127.0.0.1:${toString port}
    ${config.services.tailscale.package}/bin/tailscale serve --bg --https=8446 http://127.0.0.1:${toString musicPort}
  '';
}

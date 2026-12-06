{ config, lib, ... }:

{
  users.groups.music = { };

  services.navidrome = {
    enable = true;
    group = "music";

    settings = {
      Address = "127.0.0.1";
      Port = 4533;
      MusicFolder = "/mnt/hd1/music";
      DataFolder = "/mnt/hd1/navidrome";

      Scanner.Schedule = "@every 1h";
    };
  };

  systemd.services.navidrome.unitConfig.RequiresMountsFor = "/mnt/hd1";

  systemd.services.tailscale-serve.script = lib.mkAfter ''
    ${config.services.tailscale.package}/bin/tailscale serve --bg --https=8447 http://127.0.0.1:4533
  '';
}

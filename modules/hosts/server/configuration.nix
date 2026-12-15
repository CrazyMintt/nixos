{ config, lib, pkgs, ... }:

{
  imports = [
    ../../programs/opentubex-sync.nix
    ../../programs/dufs.nix
    ../../programs/navidrome.nix
  ];

  # --- Boot (legacy BIOS) ---
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi.canTouchEfiVariables = lib.mkForce false;
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/sda";

  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 22 ];
  nix.settings.trusted-users = [ "root" "bruno" ];
  
  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AllowUsers = [ "bruno" ];
    };
  };

  services.smartd = {
    enable = true;
    autodetect = true;
    notifications.wall.enable = true;
  };

  services.cron = {
    enable = true;
    systemCronJobs = [
      "0 3 * * *  root   /mnt/Sync.sh"
    ];
  };
  
  services.forgejo = {
    enable = true;
    lfs.enable = true;
    stateDir = "/mnt/hd1/forgejo";
    settings = {
      server = {
        HTTP_ADDR = "127.0.0.1";
        HTTP_PORT = 7555;
        DOMAIN = "server.tailf054ea.ts.net";
        ROOT_URL = "https://server.tailf054ea.ts.net:8443/";
      };
      service = {
        DISABLE_REGISTRATION = true;
        REQUIRE_SIGNIN_VIEW = true;
        DISABLE_USERS_PAGE = true;
      };
      session.COOKIE_SECURE = true;
    };
  };


  systemd.services.forgejo.unitConfig.RequiresMountsFor = "/mnt/hd1";
  
  systemd.services.tailscale-serve = {
    description = "Tailscale serve: HTTPS -> Forgejo";
    after = [ "tailscaled.service" "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      until ${config.services.tailscale.package}/bin/tailscale status >/dev/null 2>&1; do
        sleep 2
      done
      ${config.services.tailscale.package}/bin/tailscale serve --bg --https=8443 http://127.0.0.1:7555
    '';
  };

  users.users.bruno.extraGroups = [ "wheel" ];
  users.users.bruno.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHZsgeQI65IWupcDbqO5Z7RPT+fttg6jHxfxCgb+EZuK brunoopuszkamachado@gmail.com"
  ];

  users.users.bruno.packages = with pkgs; [
    rsync
  ];
}

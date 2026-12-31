{ pkgs, inputs,... }:

let
  spicetify = inputs.spicetify-nix.lib.mkSpicetify pkgs {
  };
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.system};
  opentubex = inputs.opentubex.packages.${pkgs.stdenv.hostPlatform.system}.opentubex;
  nori = inputs.nori.packages.${pkgs.stdenv.hostPlatform.system}.nori;
in

{
  imports = [
    inputs.zen-browser.homeModules.twilight
    inputs.spicetify-nix.homeManagerModules.spicetify
    ./develop.nix
    ./programs/keepassxc.nix
    ./programs/zen-browser.nix
  ];

  programs.spicetify = {
    enable = true;
    enabledExtensions = with spicePkgs.extensions; [
    adblockify
    hidePodcasts
    ];
  };

  home.packages = with pkgs; [
    # --- Etc ---
    gh
    gnome-obfuscate
    libreoffice
    networkmanagerapplet

    # --- Media ---
    opentubex
    nori

    # --- Notes ---
    obsidian

    # --- Theme ---
    bibata-cursors
    hyprshot

    # --- File Picker ---
    nautilus
  ];
}

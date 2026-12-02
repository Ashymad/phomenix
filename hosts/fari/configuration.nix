{ inputs, config, lib, pkgs, ... }:
let
  agenix = inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "hplip"
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "fari"; # Define your hostname.

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Warsaw";

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  programs.nm-applet.enable = true;

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "/home/shyman/.local/bin/greetd-greet";
        user = "shyman";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    mako
    wl-clipboard
    tofi
    mlterm
    j4-dmenu-desktop
    i3status-rust
    awww
    grim
    slurp
    wlsunset
    gcc
    fbterm
    fbv
    tuigreet
    jq
    moonlight-qt
    (pass.withExtensions (exts: [ exts.pass-tomb ]))
    agenix.default
  ];

  services.pcscd.enable = true;
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    enableSSHSupport = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  services.hardware.bolt.enable = true;

  fonts.packages = with pkgs; [
    font-awesome
    dejavu_fonts
    powerline-symbols
    tamsyn
    maple-mono.NF
  ];

  services.libinput.enable = true;

  services.printing.enable = true;
  services.printing.drivers = [ pkgs.hplipWithPlugin ];

  system.stateVersion = "26.05"; # Did you read the comment?
}


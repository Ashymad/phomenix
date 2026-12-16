{ config, lib, pkgs, ... }:
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelParams = [ "video=HDMI-A-1:1920x1080@60" ];
  boot.initrd.availableKernelModules = [ "i915" ];

  networking.hostName = "shiny";

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Warsaw";

  services.logind.settings.Login.HandleLidSwitch = "ignore";
  services.openssh.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  users.users.tv = {
    isNormalUser = true;
    extraGroups = [ "video" "audio" ];
  };

  environment.systemPackages = with pkgs; [
    kdePackages.plasma-bigscreen
    jellyfin-desktop
    moonlight-qt
    feishin
  ];

  services.desktopManager.plasma6.enable = true;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    konsole
    elisa
    dolphin
    discover
    gwenview
    ark
    akonadi
    kate
    kmail
    kontact
    ktnef
    kwalletmanager
    merkuro
    okular
    qrca
    spectacle
  ];

  services.displayManager = {
    plasma-login-manager.enable = true;
    autoLogin.enable = true;
    autoLogin.user = "tv";
    sessionPackages = [ pkgs.kdePackages.plasma-bigscreen ];
    defaultSession = "plasma-bigscreen-wayland";
  };

  programs.kdeconnect.enable = true;
  programs.firefox.enable = true;

  system.stateVersion = "26.05"; # Did you read the comment?
}


{ inputs, config, lib, pkgs, ... }:
let
  inherit (inputs) nixpkgs;
in
{
  nixpkgs.config.allowUnfreePredicate = pkgs:
    builtins.elem (lib.getName pkgs) [
      "steamdeck-hw-theme"
      "steam-jupiter-unwrapped"
      "steam"
    ]; 

  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./fan2go-configuration.nix
    ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    kernelPackages = pkgs.linuxPackages_cachyos;
    binfmt.emulatedSystems = [ "aarch64-linux" ];
    kernelModules = [ "nct6775" ];
  };

  time.timeZone = "Europe/Warsaw";

  networking = {
    hostName = "fourager";

    networkmanager = {
      enable = true;
      ensureProfiles.profiles = {
        ethernet = {
          connection = {
            id = "ethernet";
            type = "ethernet";
            interface-name = "enp5s0";
          };
          ipv4 = {
            address1 = "192.168.1.4/24";
            gateway = "192.168.1.1";
            dns = "192.168.1.3";
            method = "manual";
          };
        };
      };
    };
  };

  services = {
    pipewire = {
      enable = true;
      pulse.enable = true;
    };

    openssh = {
      enable = true;
    };

    sunshine = {
      enable = true;
      autoStart = true;  # optional: starts Sunshine automatically on login
      capSysAdmin = true;
      openFirewall = true;
    };

  };

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    amdgpu.initrd.enable = true;
  };

  users.users.player = {
    isNormalUser = true;
    extraGroups = [ "uinput" ]; # Enable ‘sudo’ for the user.
  };

  jovian = {
    hardware.has.amd.gpu = true;
    steam = {
      desktopSession = "gamescope-wayland";
      enable = true;
      autoStart = true;
      user = "player";
    };
  };

  systemd.sleep.settings.Sleep = {
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspend = "no";
    AllowSuspendThenHibernate = "no";
  };


  programs.steam.enable = true;

  system.stateVersion = "25.11"; # Did you read the comment?
}

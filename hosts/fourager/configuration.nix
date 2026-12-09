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
      "hplip"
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

  programs.nm-applet.enable = true;

  programs.sway.enable = true;

  environment.systemPackages = with pkgs; [
    pulseaudio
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
    jq
    (pass.withExtensions (exts: [ exts.pass-tomb ]))
  ];

  services.pcscd.enable = true;
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    enableSSHSupport = true;
  };

  fonts.packages = with pkgs; [
    font-awesome
    dejavu_fonts
    powerline-symbols
    tamsyn
    maple-mono.NF
  ];

  services.libinput.enable = true;

  services = {
    pipewire = {
      enable = true;
      pulse.enable = true;
      extraConfig.pipewire-pulse."92-remote-sink" = {
        "pulse.cmd" = [
          {
            cmd = "load-module";
            args = "module-tunnel-sink server=tcp:192.168.1.5";
            flags = [ ];
          }
        ];
      };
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
    extraGroups = [ "uinput" "video" ];
  };

  nixpkgs.overlays = lib.mkAfter [
    (final: prev: {
      jovianPackages = prev.jovianPackages.overrideScope (
        _: p: {
          steam = p.steam.override {
            extraPkgs = _: [
              (final.writeShellScriptBin "steamos-session-select" ''
                  exec ${lib.getExe' final.systemd "systemctl"} --user stop gamescope-session.target
                '')
            ];
          };
        }
      );
    })
  ];

  jovian = {
    hardware.has.amd.gpu = true;
    steam = {
      enable = true;
    };
  };

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
        user = "greeter";
      };
      initial_session = {
        user = "player";
        command = "start-gamescope-session";
      };
    };
  };

  services.printing.enable = true;
  services.printing.drivers = [ pkgs.hplipWithPlugin ];

  system.stateVersion = "25.11"; # Did you read the comment?
}

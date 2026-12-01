{ inputs, config, lib, pkgs, ... }:
let
  dotfiles = inputs.dotfiles.packages.${pkgs.stdenv.hostPlatform.system};
  dotfile = name: {
    source = dotfiles."${name}";
    target = "${name}/..";
    recursive = true;
  };
in
{
  home-manager.users.shyman = { ... }:
    let
      pkgs = import inputs.nixpkgs {
        system   = "x86_64-linux";
        overlays = [ inputs.firefox-addons.overlays.default ];
        config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
          "firefox-addon-tree-style-tab"
        ];
      };
    in
      {
        programs.firefox = {
          enable = true;
          profiles.default = {
            id = 0;
            name = "default";
            extensions.packages = with pkgs.firefox-addons; [
              tree-style-tab
              ublock-origin
              sponsorblock
              startpage-private-search
              startpage-tweaks
            ];
            userChrome = ''
            #main-window[tabsintitlebar="true"]:not([extradragspace="true"]) #TabsToolbar > .toolbar-items {
                opacity: 0;
                pointer-events: none;
            }

            #main-window:not([tabsintitlebar="true"]) #TabsToolbar {
                visibility: collapse !important;
            }

            #sidebar-panel-header {
                display: none;
            }
            '';
            settings = {
              "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
            };
          };
        };

        home.file = {
          sway = dotfile "sway";
          mlterm = dotfile "mlterm";
          i3status-rust = dotfile "i3status-rust";
          tofi = dotfile "tofi";
        };

      };
}

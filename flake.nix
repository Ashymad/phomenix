{
  description = "NixOS HomeLab";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    chaotic = {
      url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
      inputs.home-manager.follows = "home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    firefox-addons = {
      url = "github:petrkozorezov/firefox-addons-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ssh-keys = {
      url = "sourcehut:~ashymad/keys";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dotfiles = {
      url = "sourcehut:~ashymad/dotfiles";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs = inputs@{ nixpkgs, chaotic, home-manager, firefox-addons, agenix, ssh-keys, dotfiles, ... }:
    let
      inherit (chaotic.vendored) jovian;
    in
    {
      nixosConfigurations = {
        pi3b = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          specialArgs = {
            inherit inputs;
          };
          modules = [
            ./hosts/common.nix
            ./hosts/pi3b/configuration.nix
            home-manager.nixosModules.home-manager
            ./users/shyman/base.nix
          ];
        };
        viktor145 = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs;
          };
          modules = [
            (import ./overlays/lix.nix)
            ./hosts/common.nix
            ./hosts/viktor145/configuration.nix
            home-manager.nixosModules.home-manager
            ./users/shyman/base.nix
          ];
        };
        fourager = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs;
          };
          modules = [
            (import ./overlays/lix.nix)
            ./hosts/common.nix
            ./hosts/fourager/configuration.nix
            jovian.nixosModules.default
            chaotic.nixosModules.default
            home-manager.nixosModules.home-manager
            ./users/shyman/base.nix
            ./users/shyman/graphical.nix
          ];
        };
        shiny = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs;
          };
          modules = [
            (import ./overlays/lix.nix)
            ./hosts/common.nix
            ./hosts/shiny/configuration.nix
            home-manager.nixosModules.home-manager
            ./users/shyman/base.nix
          ];
        };
        fari = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs;
          };
          modules = [
            (import ./overlays/lix.nix)
            ./hosts/common.nix
            ./hosts/fari/configuration.nix
            home-manager.nixosModules.home-manager
            agenix.nixosModules.default
            ./users/shyman/base.nix
            ./users/shyman/graphical.nix
          ];
        };
      };
    };
}

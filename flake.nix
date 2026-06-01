{
  description = "Ventures flake";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    stylix.url = "github:danth/stylix";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri.url = "github:sodiboo/niri-flake";
    niri.inputs.nixpkgs.follows = "nixpkgs";
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell/v5";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      spicetify-nix,
      stylix,
      niri,
      ...
    }@inputs:
    let
      userName = "koris";
      homeDirectory = "/home/${userName}";
      userDescription = "";
      system = "x86_64-linux";
      timeZone = "US/Pacific";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {

      # Desktop
      nixosConfigurations.ashtwin = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit
            inputs
            userName
            homeDirectory
            userDescription
            system
            timeZone
            ;
            hostName = "ashtwin";

        };
        modules = [
          inputs.home-manager.nixosModules.default
          stylix.nixosModules.stylix
          ./modules/ashtwin.nix # Hardware configuration
          ./modules/configuration.nix
          ./modules/noctalia.nix
          ./modules/networking.nix
          ./modules/boot.nix
          ./modules/system-packages.nix
          ./modules/services.nix
          ./modules/security.nix
          ./modules/style.nix
          ./modules/default-applications.nix
          ./modules/user.nix
          ./modules/hardware.nix
          ./modules/fonts.nix
          ./modules/nix-config.nix
          ./modules/vm-guest-services.nix
          # ./modules/local-hardware-clock.nix

          # Drivers
          ./modules/nvidia-drivers.nix
          # .modules/nvidia-prime-drivers.nix # uncomment for laptop
          #./modules/intel-drivers.nix
          #./modules/amd-drivers.nix
        ];
      };

      # Laptop
      nixosConfigurations.brittlehollow = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit
            inputs
            userName
            homeDirectory
            userDescription
            system
            timeZone
            ;
            hostName = "brittlehollow";
        };
        modules = [
          inputs.home-manager.nixosModules.default
          stylix.nixosModules.stylix
          ./modules/brittlehollow.nix # Hardware configuration
          ./modules/configuration.nix
          ./modules/noctalia.nix
          ./modules/networking.nix
          ./modules/boot.nix
          ./modules/system-packages.nix
          ./modules/services.nix
          ./modules/security.nix
          ./modules/style.nix
          ./modules/default-applications.nix
          ./modules/user.nix
          ./modules/hardware.nix
          ./modules/fonts.nix
          ./modules/nix-config.nix
          ./modules/vm-guest-services.nix
          # ./modules/local-hardware-clock.nix

          ./modules/intel-drivers.nix
        ];
      };
    };
}

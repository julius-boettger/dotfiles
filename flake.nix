# entry point of my nixos configuration
{
  inputs = {                 
    ### main package and option sources (also see stateVersion below in this file)
    #                                     update channel version here vvvvv 
    nixpkgs.url =                         "github:nixos/nixpkgs/nixos-26.11";
    home-manager = { url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs"; };
    # for occasional unstable packages
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    # nixpkgs for raspberry pi (just follow the given one or get problems)
    nixpkgs-pi.follows = "nixos-raspberrypi/nixpkgs";

    ### other
    # hyprland plugin for better multi-monitor workspaces
    # (own fork to fix bug)
    hyprsplit.url ="github:julius-boettger/hyprsplit";
    # secret management with sops
    sops-nix = { url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs"; };
    # declarative discord config
    nixcord = { url = "github:kaylorben/nixcord";
      inputs.nixpkgs.follows = "nixpkgs"; };
    # zen browser
    zen-browser = { url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs"; };
    zenix = { url = "github:anders130/zenix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.zen-browser.follows = "zen-browser";
      inputs.home-manager.follows = "home-manager"; };
    # host minecraft server
    nix-minecraft.url = "github:Infinidoge/nix-minecraft";
    # declarative easyroam (eduroam) wifi configuration
    nix-easyroam.url = "github:0x5a4/nix-easyroam";
    # nixos on raspberry pi (5) (main branch is not on 26.11 yet)
    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/develop";
    # declarative flatpaks
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    ### other nix-community stuff
    # declarative disk management
    disko = { url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs"; };
    # nix-index/locate + database
    nix-index-database = { url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs-unstable"; };
    # nix user repository (more packages)
    nur = { url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs"; };
    # wsl utils
    nixos-wsl = { url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs"; };
    # for more vscode extensions
    nix-vscode-extensions = { url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs-unstable"; };
    # to connect vscode on windows with nixos wsl
    vscode-server.url = "github:nix-community/nixos-vscode-server";

    ### self-written stuff to self-host
    # control govee rgb lamp
    lamp-server.url = "github:julius-boettger/lamp-server-rust";
    # control smart plug for reptile terrarium lamp
    terralux-backend.url = "github:julius-boettger/terralux-backend";
    # add new song releases to tidal playlist
    tidal-release-playlist.url = "github:julius-boettger/tidal-release-playlist";
    # host own website
    website = { url = "github:julius-boettger/website";
      inputs.nixpkgs.follows = "nixpkgs"; };
  };

  # take inputs as arguments
  outputs = inputs@{ self, ... }: {
    nixosConfigurations =
      # build a nixos configuration for each directory (device) in ./devices
      builtins.readDir ./devices
      |> builtins.attrNames # just the directory (device) names
      # map them to sets with name and value fields to later call builtins.listToAttrs
      |> map (name: {
        # name of the nixos configuration is device name
        inherit name;
        # actual configuration
        value =
        let
          # determine system arch from hardware config
          system =
            let path = ./devices/${name}/hardware-configuration.nix; in
            if !builtins.pathExists path then
              # if there is no hardware config, require a platform.nix with the hostPlatform string
              import ./devices/${name}/platform.nix
            else
              builtins.readFile path
              |> builtins.match ''^.*hostPlatform.*=.*"(.*)".*;.*$''
              |> builtins.head;

          # config to use for all nixpkgs
          pkgs-config = {
            inherit system;
            config.allowUnfree = true;
          };

          default-nixpkgs = if name == "raspberry-pi" then
            inputs.nixpkgs-pi
          else
            inputs.nixpkgs;

          pkgs          = import default-nixpkgs          pkgs-config;
          pkgs-unstable = import  inputs.nixpkgs-unstable pkgs-config;
          pkgs-local    = import ./packages { inherit pkgs; };

          # add some helper functions to lib
          lib = default-nixpkgs.lib.extend (final: prev: inputs.home-manager.lib // {
            getNixpkgs  = input: import inputs.${input} pkgs-config;
            getPkgs     = input: inputs.${input}.packages.${system};
            writeScript     = pkgs.writeShellScriptBin;
            writeScriptFile = name: path: pkgs.writeShellScriptBin name (builtins.readFile(path));
            importIfExists  = path: if builtins.pathExists path then import path else {};
            mkModule = name: currentConfig: newConfig: {
              # apply newConfig if module is enabled in currentConfig
              options.local.${name}.enable = lib.mkEnableOption "whether to enable ${name}";
              config = lib.mkIf currentConfig.local.${name}.enable newConfig;
            };
          });

          # attributes of this set can be taken as function arguments in modules like modules/base/default.nix
          specialArgs = {
            inherit inputs lib;
            # required by nixos-raspberrypi if using normal lib.nixosSystem
            inherit (inputs) nixos-raspberrypi;
          };
        in
        lib.nixosSystem {
          # make specialArgs available for nixos system
          inherit system specialArgs;
          # include nix config
          modules = [
            # module definitions with some default config
            ./modules

            # for specific device
            ./devices/${name} 
            (lib.importIfExists ./devices/${name}/hardware-configuration.nix)
            (lib.importIfExists ./devices/${name}/disk-config.nix)

            # make some options available
            inputs.disko.nixosModules.disko # disk management
            inputs.nur.modules.nixos.default # NUR package overlay
            inputs.nix-flatpak.nixosModules.nix-flatpak
            inputs.nix-easyroam.nixosModules.nix-easyroam
            inputs.home-manager.nixosModules.home-manager

            # install nix-locate (to locate which nixpkg contains a given file)
            # and use it as command-not-found script
            inputs.nix-index-database.nixosModules.default

            # inline-module with options/config that need to be here
            ({ config, ... }: {
              # expose some constants as readonly options to config
              options = with lib; {
                name = mkOption {
                  type = types.str;
                  default = name;
                  description = "the name of the nixos configuration / device";
                  readOnly = true;
                };

                stateVersion = mkOption {
                  type = types.str;
                  default = "26.11"; # also see channel version at the top of this file!
                  description = "nixos and home-manager state version";
                  readOnly = true;
                };
              };

              config = {
                # make specialArgs available for home manager
                # and expose system-level config as sysconfig
                home-manager.extraSpecialArgs = specialArgs // { sysconfig = config; };

                # package overlays for stable nixpkgs
                nixpkgs.overlays = [
                  (final: prev: {
                    /*pkgs.*/unstable = pkgs-unstable;
                    /*pkgs.*/local    = pkgs-local;
                  })

                  # for specific device
                  (if builtins.pathExists ./devices/${name}/overlays.nix
                    then import ./devices/${name}/overlays.nix specialArgs
                    else _: _: {})

                  # from inputs
                  inputs.zenix.overlays.default
                  inputs.nix-minecraft.overlays.default
                  inputs.nix-vscode-extensions.overlays.default
                ];
              };
            })
          ];
        };
      })
      # finally transform this list of configurations like
      # [ { name = "desktop"; value = <CONFIGURATION>; } ... ]
      # to the expected set like
      # { "desktop" = <CONFIGURATION>; ... }
      |> builtins.listToAttrs;
  };
}

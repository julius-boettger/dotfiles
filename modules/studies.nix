# whatever I currently need for my studies
args@{ config, lib, pkgs, ... }:
lib.mkModule "studies" config {
  #local.devtools.docker.enable = true;

  environment.systemPackages = with pkgs; [
    #anki
    #zotero
    #pympress
  ];

  # currently needed by zotero
  #nixpkgs.config.permittedInsecurePackages = [ "firefox-esr-140-bin-unwrapped-140.17.0esr" ];

  # for viper (install manually)
  home-manager.users.${config.username} = { config, sysconfig, ... }: {
    programs.vscodium.mutableExtensionsDir = lib.mkForce true;
  };
}

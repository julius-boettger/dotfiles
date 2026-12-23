# discord
args@{ config, lib, pkgs, inputs, ... }:
lib.mkModule "discord" config {
  # nixcord for declarative config
  home-manager.sharedModules = [ inputs.nixcord.homeModules.nixcord ];
  home-manager.users.${config.username} = { config, sysconfig, ... }: {
    programs.nixcord = {
      enable = true;

      # wayland optimized discord client
      vesktop = {
        enable = true;
        package = pkgs.vesktop;
        # use vencord bundled with vesktop
        useSystemVencord = false;
      };

      config.plugins = {
        fakeNitro.enable = true;
        crashHandler.enable = true;
        volumeBooster.enable = true;
        # menu to change screenshare settings while sharing
        webScreenShare.enable = true;
        # fixes e.g. increasing cpu usage
        webScreenShareFixes.enable = true;
      };
    };
  };
}
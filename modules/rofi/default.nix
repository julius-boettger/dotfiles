# application launcher
args@{ config, lib, pkgs, ... }:
lib.mkModule "rofi" config {
  # emoji picker for rofi
  environment.systemPackages = [ pkgs.rofimoji ];

  home-manager.users.${config.username} = { config, sysconfig, ... }: {
    programs.rofi = {
      enable = true;
      theme = "transparent"; # own theme
      settings.terminal = "${pkgs.alacritty}/bin/alacritty";
    };

    # write rofimoji config file
    xdg.configFile."rofimoji.rc".text = ''
      action = copy
      skin-tone = neutral
    '';

    # symlink themes to ~
    home.file.".local/share/rofi/themes".source =
      config.lib.file.mkOutOfStoreSymlink "/etc/dotfiles/modules/rofi";
  };
}
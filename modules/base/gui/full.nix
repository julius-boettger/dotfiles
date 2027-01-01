# more gui config i don't want on every device
args@{ config, lib, pkgs, ... }:
{
  options.local.base.gui.full.enable = lib.mkEnableOption "whether to enable full gui config";

  config = lib.mkIf config.local.base.gui.full.enable {

    local = {
      base.gui.enable = true;
      steam.enable = true;
      studies.enable = true;
    };

    # to authenticate with german eID
    programs.ausweisapp = {
      enable = true;
      openFirewall = true;
    };

    services.flatpak = {
      enable = true;
      update.onActivation = true;
      packages = [
        "com.gooseberrydevelopment.pinepods" # self-hosted podcasts
      ];
    };

    environment.systemPackages = with pkgs; [
      ### gui
      gimp-with-plugins # image editor
      darktable # photo editor and raw developer
      inkscape-with-extensions # vector graphic editor
      veracrypt # disk encryption
      freefilesync # file backup
      localsend # send files over local network
      #gparted # partition manager, use with sudo -E gparted
      #(prismlauncher.override { jdks = [ jdk ]; }) # minecraft
      #foliate # ebook reader
      #bottles # run windows software easily
      #usbimager # create bootable usb stick
      #obs-studio # video recording
      #font-manager # font manager
      #pitivi # video editor
      #tenacity # audio recorder and editor

      # office suites
      #libreoffice
      #collabora-desktop
      onlyoffice-desktopeditors

      ### cli
      dunst # for better notify-send with dunstify
      gphoto2fs # mount camera
      cbonsai # ascii art bonsai
      asciiquarium-transparent # ascii art aquarium
    ];
  };
}
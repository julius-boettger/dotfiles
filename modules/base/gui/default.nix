# basic gui config (without unrelated programs)
args@{ config, lib, pkgs, ... }:
{
  options.local.base.gui.enable = lib.mkEnableOption "whether to enable basic gui config";

  config = lib.mkIf config.local.base.gui.enable {

    # latest kernel
    boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;

    # hardware accelerated graphics drivers
    hardware.graphics = {
      enable      = true;
      enable32Bit = true;
    };

    # sound with pipewire
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      pulse.enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
    };

    ##########################################
    ##########################################
    ################ PACKAGES ################
    ##########################################
    ##########################################

    fonts.packages = with pkgs; [
      noto-fonts # ~200 standard modern fonts for all kinds of languages
      noto-fonts-cjk-sans # for asian characters
      nerd-fonts.jetbrains-mono # good for code
    ];

    environment.systemPackages = with pkgs; [
      ### gui
      resources # system monitor (best overall)
      vlc # video player
      qimgv # image viewer
      audacious # audio player
      snapshot # camera
      signal-desktop # messenger
      networkmanagerapplet # tray icon for networking connection
      xarchiver # archive manager
      baobab # disk usage analyzer
      gnome-disk-utility
      unstable.obsidian # PROPRIETARY notes (unstable for startup error fix)
      spotify # PROPRIETARY
      gnome-themes-extra # just having this installed avoids warnings in some apps
      adwaita-icon-theme # just having this installed fixes issues in some apps
      # icon theme
      ((papirus-icon-theme.override { /*folder-*/color = "black"; }).overrideAttrs { dontFixup = true; })

      ### cli
      alsa-utils # control volume
      lm_sensors # system temperature sensor info
      lxmenu-data # required to discover applications
      lxsession # just needed for lxpolkit (an authentication agent)

      ### only used on xorg
      lxappearance # manage gtk theming stuff if homemanager fails
      unclutter-xfixes # hide mouse on inactivity
      pick-colour-picker

      ### only used on wayland
      awww # wallpaper switching with animations
      nwg-look # manage gtk theming stuff if homemanager fails
      hyprpicker # color picker
      wev ydotool # find out / send keycodes
      wl-clipboard # interact with clipboard 
    ];

    ###########################################
    ###########################################
    ########### PROGRAMS / SERVICES ###########
    ###########################################
    ###########################################

    local = {
      vscodium.enable = true;
      alacritty.enable = true;
      hyprland.enable = true;
      awesome.enable = true;
      copyq.enable = true;
      eww.enable = true;
      rofi.enable = true;
      sddm.enable = true;
      swaync.enable = true;
      zen-browser.enable = true;
      gitnuro.enable = true;
      nautilus.enable = true;
      bluetooth.enable = true;
      discord.enable = true;
      distributed-builds.enable = true;
    };

    # configure various app settings
    programs.dconf.enable = true;

    # what to do when pressing power button
    services.logind.settings.Login = {
      HandlePowerKeyLongPress = "poweroff";
      # do nothing :) suspend manually if you want
      HandlePowerKey = "ignore";
    };

    # qt theming (based on gtk theming)
    qt = {
      enable = true;
      style = "adwaita-dark";
      platformTheme = "gnome";
    };

    # use keyd to emulate ctrl+alt being equal to altgr,
    # like it is using a german keyboard layout on windows
    services.keyd.enable = true;
    services.keyd.keyboards.default = {
        ids = [ "*" ];
        settings."control+alt" = {
          "7" = "G-7"; # C-A-7 => {
          "8" = "G-8"; # C-A-8 => [
          "9" = "G-9"; # C-A-9 => ]
          "0" = "G-0"; # C-A-0 => }
          "-" = "G--"; # C-A-ß => \
          "]" = "G-]"; # C-A-+ => ~
        };
    };

    ############################################
    ############################################
    ############### HOME-MANAGER ###############
    ############################################
    ############################################
    home-manager.users.${config.username} = { config, sysconfig, ... }: {
      ### theming
      gtk.enable = true;
      # gtk dark mode
      dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
      # gtk theme
      gtk.theme.name = "Adwaita-dark";
      # icon theme
      gtk.iconTheme.name = "Papirus-Dark";
      # font config
      gtk.font.name = "Noto Sans";
      gtk.font.size = 10;
      # cursor theme
      home.pointerCursor = {
        enable = true;
        gtk.enable = true;
        x11.enable = true;
        package = pkgs.capitaine-cursors;
        name = "capitaine-cursors";
        size = 32;
      };
      gtk.cursorTheme = {
        name = "capitaine-cursors";
        size = 32;
      };

      # automatically mount usb sticks with notification and tray icon
      services.udiskie = {
        enable = true;
        automount = true;
        tray = "never"; # necessary when not having a tray
        notify = true;
      };

      # osd for volume/brightness changes
      services.swayosd = {
        enable = true;
        topMargin = 0.9;
      };

      # flameshot (screenshot tool)
      services.flameshot = {
        enable = true;
        # wayland support
        package = pkgs.flameshot.override { enableWlrSupport = true; };
        settings.General = {
                    uiColor = "#5AD4E6";
            contrastUiColor = "#FC618D";
            contrastOpacity = 64;
            showHelp = false;
            startupLaunch = false;
            disabledTrayIcon = true;
            showDesktopNotification = false;
            # wayland
            useGrimAdapter = true;
            disabledGrimWarning = true;
        };
      };
    };
  };
}
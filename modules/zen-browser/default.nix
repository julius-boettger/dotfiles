# internet browser
args@{ config, lib, pkgs, inputs, ... }:
let
  extensions = pkgs.nur.repos.rycee.firefox-addons;
in
lib.mkModule "zen-browser" config {
  home-manager.users.${config.username} = { config, sysconfig, ... }: {
    imports = [ inputs.zenix.homeModules.default ];

    programs.zenix = {
      enable = true;

      chrome.hideTitlebarButtons = true;

      profiles.default = {
        isDefault = true;

        userChrome.source = config.lib.file.mkOutOfStoreSymlink
          "/etc/dotfiles/modules/zen-browser/userChrome.css";

        # search in https://github.com/nix-community/nur-combined/blob/main/repos/rycee/pkgs/firefox-addons/addons.json
        extensions.packages = with extensions; [
          bitwarden
          languagetool
          tampermonkey
          sponsorblock
          historyblock # add search engine url!
          ublock-origin
          decentraleyes
          privacy-badger
          consent-o-matic
          zotero-connector
          return-youtube-dislikes
          # YouTube Custom Loop
          # Hide Youtube-Shorts
        ];

        extraConfig = ''
          user_pref("privacy.history.custom", true);
          user_pref("layout.spellcheckDefault", 0);
          user_pref("zen.tab-unloader.enabled", false);
          user_pref("zen.view.sidebar-expanded", false);
          user_pref("zen.view.use-single-toolbar", false);
          user_pref("zen.glance.activation-method", "shift");
          user_pref("signon.rememberSignons", false); // ask to save passwords
          user_pref("extensions.formautofill.addresses.enabled", false);
          user_pref("extensions.formautofill.creditCards.enabled", false);
          user_pref("browser.startup.page", 1); // open previous tabs
          user_pref("browser.formfill.enable", false);
          user_pref("browser.search.suggest.enabled", true);
          user_pref("browser.urlbar.suggest.recentsearches", false);
          user_pref("browser.urlbar.showSearchSuggestionsFirst", false);
          user_pref("browser.newtabpage.activity-stream.showWeather", false);
          user_pref("browser.download.always_ask_before_handling_new_types", false);
        '';
      };

      chrome.variables = {
        colors = {
          primary = "#F7F1FF"; # for small ui elements
          text = "#F7F1FF";
          secondary = "#FD9353";
          maroon = "#FC618D";
          highlight = "#5AD4E6";
          base = "#262527";
          mantle = "#201F21";
          crust = "#1F1E20";
        };
        glass = {
          # careful with making this too transparent, this is also
          # used for the right click menu and dropdown backgrounds 
          background = "rgba(38, 37, 39, 0.666)";
          blurRadius = "25px";
        };
      };
    };
  };
}
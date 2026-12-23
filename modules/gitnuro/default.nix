# git gui
args@{ config, lib, pkgs, ... }:
lib.mkModule "gitnuro" config {
  environment.systemPackages = [
    (pkgs.gitnuro.overrideAttrs (attrs: rec {
      version = "2.3.0";
      src = pkgs.fetchurl {
        url = "https://github.com/JetpackDuba/Gitnuro/releases/download/${version}/Gitnuro-linux-x86_64-2.3-2.3.0.jar";
        hash = "sha256-SKGe4f7QRzPIt5awUvp3S/wkX1vsX3OE68DlTtWkqq0=";
      };
    }))
  ];
}
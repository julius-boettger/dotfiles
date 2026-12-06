# git gui
args@{ config, lib, pkgs, ... }:
lib.mkModule "gitnuro" config {
  environment.systemPackages = [
    (pkgs.gitnuro.overrideAttrs (attrs: rec {
      version = "2.2.0";
      src = pkgs.fetchurl {
        url = "https://github.com/JetpackDuba/Gitnuro/releases/download/${version}/Gitnuro-linux-x86_64-2.2-2.2.0.jar";
        hash = "sha256-tAwOJeOLlEMwjs9tMywyjIaCRulJR2nrDZAiYNLrEz8=";
      };
    }))
  ];
}
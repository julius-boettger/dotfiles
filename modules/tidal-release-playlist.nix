# automatically add newly released songs of followed artists on TIDAL to a playlist
args@{ config, lib, ... }:
let
  pkg = (lib.getPkgs "tidal-release-playlist").tidal-release-playlist;
in 
lib.mkModule "tidal-release-playlist" config {

  environment.systemPackages = [ pkg ];

  systemd.services.tidal-release-playlist = {
    description = "automatically add newly released songs of followed artists on TIDAL to a playlist";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    onFailure = [ "notify-failure@%n.service" ]; # send ntfy push notification
    serviceConfig = {
      Type = "oneshot";
      User = config.username;
      ExecStart = "${pkg}/bin/tidal-release-playlist";
    };
    environment.TIDAL_RELEASE_PLAYLIST_NAME = "new releases";
  };
  systemd.timers.tidal-release-playlist = {
    description = "Run tidal-release-playlist daily";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 23:00";
      Persistent = true; # catch up if host was off
    };
  };
}

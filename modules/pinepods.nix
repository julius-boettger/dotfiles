# podcast server
args@{ config, lib, ... }:
let
  tag = "0.9.3"; # https://hub.docker.com/r/madeofpendletonwool/pinepods/tags
  uid = "1000"; # check with `id -u`
  gid = "100";  # check with `id -g`
  domain = "pods.juliusboettger.com";
  base = "/home/${config.username}/pinepods";
  dirs = [ "data" "downloads" "backups" "local-media" ];
  cfg = config.local.pinepods;
in
{
  options.local.pinepods = {
    enable = lib.mkEnableOption "whether to enable pinepods";
    port = lib.mkOption { type = lib.types.port; };
  };

  config = lib.mkIf cfg.enable {
    local.website.extraConfig = ''
      ${domain} {
        reverse_proxy :${toString cfg.port}
      }
    '';

    virtualisation.oci-containers = {
      backend = "docker"; # because podman didn't want to build
      containers.pinepods = {
        image = "docker.io/madeofpendletonwool/pinepods:${tag}";
        ports = [ "${toString cfg.port}:8040" ]; # latter has to be 8040 (internal)
        volumes = map (dir: "${base}/${dir}:/opt/pinepods/${dir}") dirs;
        environment = {
          HOSTNAME = "https://${domain}";
          TZ = "Europe/Berlin"; # just for the container
          # necessary to not run as root
          PUID = uid;
          PGID = gid;
        };
      };
    };
  
    # make sure mount directories exist, podman doesn't
    systemd.tmpfiles.rules = [ "d ${base} 0755 ${uid} ${gid} -" ]
      ++ map (dir: "d ${base}/${dir} 0755 ${uid} ${gid} -") dirs;
  };
}

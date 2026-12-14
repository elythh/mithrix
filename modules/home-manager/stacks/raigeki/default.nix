{
  config,
  lib,
  ...
}: let
  name = "raigeki";
  cfg = config.meadow.stacks.${name};
  storage = "${config.meadow.stacks.storageBaseDir}/${name}";
in {
  options.meadow.stacks.${name} = {
    enable = lib.mkEnableOption name;
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = builtins.hasAttr "tunetrail/admin-password" config.sops.secrets;
        message = "meadow.stacks.raigeki requires the sops secret tunetrail/admin-password.";
      }
    ];

    sops.templates."raigeki/env" = {
      content =
        "RAIGEKI_DEFAULT_PASSWORD=${config.sops.placeholder."tunetrail/admin-password"}\n"
        + lib.optionalString (builtins.hasAttr "maloja/lastfm-api-key" config.sops.secrets)
        "RAIGEKI_LASTFM_API_KEY=${config.sops.placeholder."maloja/lastfm-api-key"}\n";
    };

    services.podman.containers.${name} = {
      image = "localhost/raigeki:latest";
      autoUpdate = null;
      volumes = [
        "${storage}/data:/var/db/raigeki"
      ];
      environmentFile = [config.sops.templates."raigeki/env".path];
      environment = {
        RAIGEKI_DB_DIR = "/var/db/raigeki";
        RAIGEKI_BIND_ADDR = "0.0.0.0";
        RAIGEKI_LISTEN_PORT = "4110";
        RAIGEKI_DEFAULT_USERNAME = "admin";
        RAIGEKI_LOG_LEVEL = "info";
        RAIGEKI_FORCE_TZ = config.meadow.stacks.defaultTz;
        # Avoid per-item MusicBrainz lookups that make large imports take hours.
        RAIGEKI_DISABLE_MUSICBRAINZ = "true";
      };
      port = 4110;
      stack = name;
      traefik = {
        name = "music";
        middlewares = ["public"];
      };
      homepage = {
        category = "Media";
        name = "Raigeki";
        settings = {
          description = "ListenBrainz-compatible scrobbler";
          icon = "lastfm";
        };
      };
    };
  };
}

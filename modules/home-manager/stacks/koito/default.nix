{
  config,
  lib,
  ...
}: let
  name = "koito";
  cfg = config.meadow.stacks.${name};
  storage = "${config.meadow.stacks.storageBaseDir}/${name}";
in {
  options.meadow.stacks.${name} = {
    enable = lib.mkEnableOption name;

    multiScrobbler = {
      enable = lib.mkEnableOption "foxxmd/multi-scrobbler bridge from Last.fm to Koito";
      envSecret = lib.mkOption {
        type = lib.types.str;
        default = "multi-scrobbler/env";
        description = "SOPS secret key containing Multi-Scrobbler environment variables.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = (!cfg.multiScrobbler.enable) || builtins.hasAttr cfg.multiScrobbler.envSecret config.sops.secrets;
        message = "meadow.stacks.koito.multiScrobbler.envSecret must exist in sops.secrets.";
      }
    ];

    sops.templates."koito/tunetrail-env" = {
      content = "TUNETRAIL_DEFAULT_PASSWORD=${config.sops.placeholder."tunetrail/admin-password"}";
    };

    services.podman.containers = {
      ${name} = {
        image = "ghcr.io/ebrgr/tunetrail:0.123";
        volumes = [
          "${storage}/koito/data:/etc/tunetrail"
        ];
        environmentFile = [
          config.sops.secrets."koito/env".path
          config.sops.templates."koito/tunetrail-env".path
        ];
        environment =
          {
            TUNETRAIL_DEFAULT_USERNAME = "admin";
            TUNETRAIL_SKIP_IMPORT = "true";
            # Disable metadata enrichment/backfill: on a large migrated library it
            # hammers MusicBrainz and makes the profile page time out.
            TUNETRAIL_ENRICHMENT_ENABLED = "false";
            TZ = config.meadow.stacks.defaultTz;

            # Ensure the canonical endpoint is used even if a stale value exists in env file.
            KOITO_MUSICBRAINZ_URL = "https://musicbrainz.org";
            KOITO_FETCH_IMAGES_DURING_IMPORT = "true";

            KOITO_LOG_LEVEL = "debug";
          }
          // lib.optionalAttrs (builtins.hasAttr "lastfm/api_key" config.sops.secrets) {
            KOITO_LASTFM_API_KEY_FILE = config.sops.secrets."lastfm/api_key".path;
          };
        traefik = {
          name = name;
          middlewares = ["public"];
        };
        port = 4110;
        stack = name;
        homepage = {
          category = "Media";
          name = "TuneTrail";
          settings = {
            description = "Self-hosted listening history / scrobbles";
            icon = "navidrome";
          };
        };
      };
      multi-scrobbler = lib.mkIf cfg.multiScrobbler.enable {
        image = "docker.io/foxxmd/multi-scrobbler:latest";
        stack = name;
        dependsOn = [name];
        # The image runs as uid 65532, but /config is owned by an older container
        # uid. Run as root (mapped into the rootless podman userns) so it can
        # always write to the bind mount.
        user = "0:0";
        volumes = [
          "${storage}/multi-scrobbler/config:/config"
        ];
        port = 9078;
        traefik.name = "scrobbler";
        environmentFile = [config.sops.secrets.${cfg.multiScrobbler.envSecret}.path];
        environment = {
          TZ = config.meadow.stacks.defaultTz;
          BASE_URL = "https://scrobbler.${config.meadow.stacks.traefik.domain}";
          SOURCE_LASTFM_REDIRECT_URI = "https://scrobbler.${config.meadow.stacks.traefik.domain}/lastfm/callback";
        };
        homepage = {
          category = "Media";
          name = "Multi-Scrobbler";
          settings = {
            description = "Bridge scrobbles from Last.fm to Koito";
            icon = "lastfm";
          };
        };
      };
    };
  };
}

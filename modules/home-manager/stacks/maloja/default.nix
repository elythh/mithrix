{
  config,
  lib,
  ...
}: let
  name = "maloja";
  cfg = config.meadow.stacks.${name};
  storage = "${config.meadow.stacks.storageBaseDir}/${name}";
in {
  options.meadow.stacks.${name} = {
    enable = lib.mkEnableOption name;
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = builtins.hasAttr "maloja/admin-password" config.sops.secrets;
        message = "meadow.stacks.maloja requires the sops secret maloja/admin-password.";
      }
    ];

    sops.templates."maloja/env" = {
      content =
        "MALOJA_FORCE_PASSWORD=${config.sops.placeholder."maloja/admin-password"}\n"
        + lib.optionalString (builtins.hasAttr "maloja/lastfm-api-key" config.sops.secrets)
        "MALOJA_LASTFM_API_KEY=${config.sops.placeholder."maloja/lastfm-api-key"}\n";
    };

    services.podman.containers.${name} = {
      image = "docker.io/krateng/maloja:3.2.11";
      volumes = [
        "${storage}/data:/mljdata"
      ];
      environmentFile = [config.sops.templates."maloja/env".path];
      environment = {
        MALOJA_DATA_DIRECTORY = "/mljdata";
        MALOJA_SKIP_SETUP = "yes";
        MALOJA_HOST = "0.0.0.0";
        MALOJA_PORT = "42010";
        TZ = config.meadow.stacks.defaultTz;
      };
      port = 42010;
      stack = name;
      traefik = {
        name = name;
        middlewares = ["public"];
      };
      homepage = {
        category = "Media";
        name = "Maloja";
        settings = {
          description = "Self-hosted listening history / scrobbles";
          icon = "lastfm";
        };
      };
    };
  };
}

{
  config,
  lib,
  ...
}: let
  name = "trek";
  cfg = config.meadow.stacks.${name};
  storage = "${config.meadow.stacks.storageBaseDir}/${name}";
  domain = config.meadow.stacks.traefik.domain;
in {
  options.meadow.stacks.${name} = {
    enable = lib.mkEnableOption name;
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion =
          builtins.hasAttr "trek/encryption-key" config.sops.secrets
          && builtins.hasAttr "trek/admin-password" config.sops.secrets
          && builtins.hasAttr "trek/oidc-client-id" config.sops.secrets
          && builtins.hasAttr "trek/oidc-client-secret" config.sops.secrets;
        message = "meadow.stacks.trek requires the sops secrets trek/encryption-key, trek/admin-password, trek/oidc-client-id and trek/oidc-client-secret.";
      }
    ];

    sops.templates."trek/env" = {
      content =
        "ENCRYPTION_KEY=${config.sops.placeholder."trek/encryption-key"}\n"
        + "ADMIN_PASSWORD=${config.sops.placeholder."trek/admin-password"}\n"
        + "OIDC_CLIENT_ID=${config.sops.placeholder."trek/oidc-client-id"}\n"
        + "OIDC_CLIENT_SECRET=${config.sops.placeholder."trek/oidc-client-secret"}\n";
    };

    services.podman.containers.${name} = {
      image = "docker.io/mauriceboe/trek:5.3.0";
      volumes = [
        "${storage}/data:/app/data"
        "${storage}/uploads:/app/uploads"
      ];
      environmentFile = [config.sops.templates."trek/env".path];
      environment = {
        NODE_ENV = "production";
        PORT = "3000";
        TZ = config.meadow.stacks.defaultTz;
        LOG_LEVEL = "info";
        ADMIN_EMAIL = "admin@${domain}";
        APP_URL = "https://trek.${domain}";
        ALLOWED_ORIGINS = "https://trek.${domain}";
        FORCE_HTTPS = "true";
        TRUST_PROXY = "1";
        OIDC_ISSUER = "https://auth.${domain}";
        OIDC_DISPLAY_NAME = "PocketID";
        OIDC_SCOPE = "openid profile email";
      };
      port = 3000;
      stack = name;
      traefik = {
        name = name;
        middlewares = ["public"];
      };
      homepage = {
        category = "Productivity";
        name = "TREK";
        settings = {
          description = "Self-hosted travel planner";
          icon = "map";
        };
      };
    };
  };
}

{
  lib,
  config,
  ...
}: {
  imports = [
    #{meadow.stacks.enable = lib.mkForce false;}
    {
      meadow = lib.meadow.enableModules [
        "core"
        "git"
        "shells"
	      "sops"
      ];
    }
  ];

  home.stateVersion = "24.11";
  # sops.secrets."ssh_authorized_keys".path = "${config.home.homeDirectory}/.ssh/authorized_keys";


  meadow = {
    facts.ip4Address = "192.168.1.111";
    core.configLocation = "~/nix-config#homeserver";

    podman.enable = true;
    stacks = {
      enable = true;
      # actual.enable = true;
      # paperless.enable = true;
      immich.enable = true;
      homepage.enable = true;
      beszel.enable = true;
      # wg-easy.enable = true;
      dozzle.enable = true;
      audiobookshelf.enable = true;
      # streaming.enable = true;
      aiostreams.enable = true;
      aiometadata.enable = true;
      aiomanager.enable = true;
      # free-game.enable = true;
      monitoring.enable = true;
      # minecraft.enable = true;
      #       palworld.enable = true;
      # valheim.enable = true;
      # valheim-admin.enable = true;
      # mc-hardcore.enable = true;
      # copyparty.enable = true;
      silverbullet.enable = true;
      # golink.enable = true;
      glance.enable = true;
      changedetection.enable = true;
      pocketid.enable = true;
      grimmory.enable = true;
      # bookorbit.enable = true;
      # lidify.enable = true;
      koito = {
        enable = true;
        multiScrobbler = {
          enable = true;
        };
      };
      maloja.enable = true;
      raigeki.enable = true;
      trek.enable = true;
      dockdns.enable = true;
      #       twitch.enable = false;
      dice.enable = true;
      # softserve = {
      #   enable = true;
      #   displayName = "Elyth's Git";
      #   sshPublicUrl = "ssh://git.elyth.xyz";
      #   initialAdminPublicKeyFile = "${config.home.homeDirectory}/.ssh/id_default.pub";
      # };
      traefik = {
          enable = true;
          domain = "elyth.xyz";
      };
    };
  };
}

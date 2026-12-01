{
  flake.hosts."box-0".home =
    {
      inputs,
      config,
      pkgs,
      lib,
      ...
    }:
    {
      imports = [ inputs.hermes-agent.homeManagerModules.default ];

      programs.hermes-agent.enable = true;

      systemd.user.services.hermes-agent.Service = {
        Environment = [ "LD_LIBRARY_PATH=${lib.makeLibraryPath [ pkgs.libopus ]}" ];
        NoNewPrivileges = lib.mkForce false;
        PrivateTmp = lib.mkForce false;
      };

      services.hermes-agent = {
        environmentFiles = [ "${config.services.hermes-agent.hermesHome}/secrets.env" ];
        extraPackages = [ pkgs.binutils-unwrapped ];
        backend.mode = "dashboard";
        gateway.enable = true;
        enable = true;

        environment = {
          MATRIX_HOMESERVER = "https://matrix.org";
          MATRIX_MAX_MEDIA_BYTES = "1073741824";
          MATRIX_DEVICE_ID = "box-0";
          MATRIX_ENCRYPTION = "true";
        };

        settings = {
          compression = {
            idle_compact_after_seconds = 1500;
            threshold_tokens = 250000;
          };

          delegation.model = "claude-sonnet-5-5";
          approvals.mode = "off";

          auxiliary =
            lib.mapAttrs
              (_: model: {
                inherit model;
                provider = "main";
              })
              {
                memory_query_rewrite = "claude-haiku-5-5";
                title_generation = "claude-haiku-5-5";
                compression = "claude-sonnet-5-5";
                group_router = "claude-haiku-5-5";
                voice_chat = "claude-haiku-5-5";
                goal_judge = "claude-haiku-5-5";
                curator = "claude-sonnet-5-5";
                approval = "claude-haiku-5-5";
                vision = "claude-sonnet-5-5";
                monitor = "claude-haiku-5-5";
                mcp = "claude-haiku-5-5";
              };

          model = {
            base_url = "http://127.0.0.1:8317/v1";
            key_env = "CLIPROXY_API_KEY";
            default = "claude-opus-5-5";
            provider = "custom";
          };
        };
      };
    };
}

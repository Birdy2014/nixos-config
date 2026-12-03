{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:

{
  options.my.llama-cpp.modelsPreset = lib.mkOption {
    type = lib.types.attrsOf lib.types.attrs;
    default = null;
    description = ''
      Models preset configuration as a Nix attribute set.
      This is converted to an INI file and passed to llama-server via --model-preset.
      See llama-server documentation for available options.
    '';
  };

  config = {
    services.llama-cpp = {
      enable = true;
      package = pkgsUnstable.llama-cpp-vulkan;
      settings = {
        port = 1112;
        sleep-idle-seconds = 600;
        models-max = 1;
        models-dir = "/run/media/moritz/archive/llama-models/autoload";
        models-preset = pkgs.writeText "llama-models.ini" (
          lib.generators.toINI { } config.my.llama-cpp.modelsPreset
        );
      };
    };

    my.llama-cpp.modelsPreset =
      let
        dir = "/run/media/moritz/archive/llama-models";
        modelMmprojOptions = model: mmproj: {
          model = "${dir}/${model}/${model}.gguf";
          mmproj = "${dir}/${model}/${mmproj}.gguf";
        };

        qwen3Options = {
          reasoning-preserve = false;
          reasoning-effort = "medium";

          ctx-size = 150000;
        };

        gemma4Options = {
          # Needed for images to work with gemma 4
          ubatch-size = 2048;

          ctx-size = 200000;
        };
      in
      {
        "*" = {
          # https://github.com/ggml-org/llama.cpp/discussions/23470
          cache-type-k = "q5_1";
          cache-type-v = "q5_1";

          ctx-size = 100000;
          load-on-startup = "off";
          predict = 30000;
          mmproj-offload = false;
          parallel = 1;
          fit = "off";
        };

        # Qwen 3.8
        "Qwen3.8-27B-UD-IQ4_XS" = qwen3Options // modelMmprojOptions "Qwen3.8-27B-UD-IQ4_XS" "mmproj-BF16";
        "orcarouter_Qwen3.8-27B-Uncensored-IQ4_XS" =
          qwen3Options
          // modelMmprojOptions "orcarouter_Qwen3.8-27B-Uncensored-IQ4_XS" "mmproj-orcarouter_Qwen3.8-27B-Uncensored-bf16";
        "Swift-1.5-Qwen3.8-27B-IQ4_XS" =
          qwen3Options // modelMmprojOptions "Swift-1.5-Qwen3.8-27B-IQ4_XS" "mmproj-F16";

        # Gemma 4
        "gemma-4-26B-A4B-it-UD-IQ4_XS" =
          gemma4Options // modelMmprojOptions "gemma-4-26B-A4B-it-UD-IQ4_XS" "mmproj-BF16";
      };

    services.open-webui = {
      enable = true;
      port = 1111;
      environment = {
        ANONYMIZED_TELEMETRY = "False";
        DO_NOT_TRACK = "True";
        SCARF_NO_ANALYTICS = "True";
        ENABLE_VERSION_UPDATE_CHECK = "False";

        WEBUI_URL = "https://open-webui.rotkehlchen.mvogel.dev";
        ENABLE_OAUTH_SIGNUP = "true";
        OAUTH_MERGE_ACCOUNTS_BY_EMAIL = "true";
        OAUTH_CLIENT_ID = "hCbASFUm5FjbrxGM_KHaq1By_U0tYuwZDS_ZDKL5K4LcMmNpFZsmDnpXP5CNmS6XM1471O-N";
        OPENID_PROVIDER_URL = "https://auth.seidenschwanz.mvogel.dev/.well-known/openid-configuration";
        OAUTH_PROVIDER_NAME = "Authelia";
        OAUTH_SCOPES = "openid email profile groups";
        ENABLE_OAUTH_ROLE_MANAGEMENT = "true";
        OAUTH_ALLOWED_ROLES = "openwebui,openwebui-admin";
        OAUTH_ADMIN_ROLES = "openwebui-admin";
        OAUTH_ROLES_CLAIM = "groups";
        OAUTH_CODE_CHALLENGE_METHOD = "S256";
      };
      environmentFile = config.sops.secrets."open-webui-secrets".path;
    };

    my.proxy.domains.open-webui = {
      proxyPass = "http://localhost:1111";
      proxyWebsockets = true;
      clientMaxBodySize = "100M";
    };
  };
}

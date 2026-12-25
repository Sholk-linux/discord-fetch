{ config, lib, pkgs, ... }:

let
  cfg = config.services.discord-fetch;
  tomlFormat = pkgs.formats.toml { };
in {
  options.services.discord-fetch = {
    enable = lib.mkEnableOption "discord-fetch Discord Rich Presence client";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.discord-fetch;
      defaultText = lib.literalExpression "pkgs.discord-fetch";
      description = "The discord-fetch package to use.";
    };

    settings = lib.mkOption {
      type = with lib.types; attrsOf (oneOf [ str int ]);
      default = { };
      description = ''
        Configuration written to
        {file}`$XDG_CONFIG_HOME/discord-fetch/config.toml`.

        Supported keys: `app_id` (required), `large_image`, `large_text`,
        `platform_override`, `os_override`, `desktop_override`,
        `shell_override`, `separator`.
      '';
      example = lib.literalExpression ''
        {
          app_id = 123456789012345678;
          large_image = "nixos";
          large_text = "OS logo";
          separator = "•";
          shell_override = "zsh";
          os_override = "NixOS 26.05";
        }
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."discord-fetch/config.toml".source =
      tomlFormat.generate "discord-fetch-config.toml" cfg.settings;

    systemd.user.services.discord-fetch = {
      Unit = {
        Description = "Discord status fetcher";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${cfg.package}/bin/discord-fetch";
        Restart = "always";
        RestartSec = 10;
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}

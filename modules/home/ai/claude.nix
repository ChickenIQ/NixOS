{
  flake.homeModules.claude-code =
    { config, pkgs, ... }:
    {
      programs.claude-code = {
        enable = true;
        package = pkgs.unstable.claude-code;
        context = builtins.readFile ./prompt.md;
        configDir = "${config.xdg.configHome}/claude";

        settings = {
          apiKeyHelper = "cat ${config.programs.claude-code.configDir}/key";
          preferredNotifChannel = "notifications_disabled";
          workflowKeywordTriggerEnabled = false;
          disableClaudeAiConnectors = true;
          promptSuggestionEnabled = false;
          spinnerTipsEnabled = false;
          awaySummaryEnabled = false;
          switchModelsOnFlag = false;
          model = "claude-opus-5-5";
          enableArtifact = false;
          feedbackSurveyRate = 0;
          feedbackDrafts = "off";
          tui = "fullscreen";

          env = {
            ANTHROPIC_BASE_URL = "http://box-0.netbird.cloud:8317";
            CLAUDE_CODE_AUTO_MODE_MODEL = "claude-sonnet-5-5";
            CLAUDE_CODE_IDE_SKIP_AUTO_INSTALL = "1";
            CLAUDE_CODE_AUTO_MODE_SERVER = "0";
          };

          enabledPlugins = {
            "rust-analyzer-lsp@claude-plugins-official" = true;
            "gopls-lsp@claude-plugins-official" = true;
          };
        };
      };
    };
}

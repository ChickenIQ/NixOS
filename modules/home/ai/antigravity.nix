{
  flake.homeModules.antigravity =
    { pkgs, ... }:
    {
      programs.antigravity-cli = {
        enable = true;
        package = pkgs.unstable.antigravity-cli;
        context.GEMINI = builtins.readFile ./prompt.md;
        settings = {
          allowNonWorkspaceAccess = true;
          showFeedbackSurvey = false;
          altScreenMode = "always";
          verbosity = "high";
          showTips = false;
        };
      };
    };
}

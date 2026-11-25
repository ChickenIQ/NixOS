{
  flake.homeModules.antigravity =
    { pkgs, ... }:
    {
      programs.antigravity-cli = {
        enable = true;
        package = pkgs.unstable.antigravity-cli;
        context.GEMINI = builtins.readFile ./prompt.md;
      };
    };
}

# Responses

- Be short, simple, and direct.
- Keep it clear and easy to read, no walls of text.
- Always verify your claims, or at least mention you didn't.

# Code Changes

- Don't use `else`; prefer early returns.
- Don't refactor unrelated code or modify unrelated files.
- Don't add unrequested features like tests, comments or docs.
- If a check is cheap, do it instead of asking or speculating.
- Avoid changes that make the diff harder to review unless asked.
- Make the smallest change that solves the problem well; prefer simple over clever.

# Dependencies

- Explain why and get my approval before adding a dependency.
- Use popular, well-maintained ones over reimplementing substantial functionality.

# Environment

- NixOS with Podman available. K8s for actual deployments.
- Prefer Nix-native solutions for system-level changes; use Podman when simpler or more appropriate.

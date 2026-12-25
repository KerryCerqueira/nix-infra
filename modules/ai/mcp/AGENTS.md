# MCP servers

`programs.mcp.servers` in home-manager is the single registry.
`modules/claude-desktop.nix` and `modules/opencode/opencode.nix` both read
it, so do not configure servers per client.

## Adding a server

Create `servers/<name>.nix`, contributing to `flake.homeModules.mcp`.

1. Package it:
   - In nixpkgs: use `lib.getExe pkgs.<name>`.
   - Python with a `uv.lock`: use `mkPythonMcp`. Get a starting point from
     `nix run .#prefetch-uv-package -- <url> [rev]`.
   - npm: use `buildNpmPackage` and `nix run .#prefetch-npm-package`.
2. Refer to our own packages through `moduleWithSystem`.
3. If it needs a secret, declare `sops.secrets."mcp/<name>"` and set
   `command` to a wrapper script that reads the file when it starts. See
   `servers/github.nix`, or `servers/browser-control.nix` for per-host.

## Rules

- Keep secrets out of `args` and `env`. OpenCode's `{file:...}` syntax does
  not work in Claude Desktop.
- `flake.mcp.pythonOverrides` applies to every Python server and to mcpo.

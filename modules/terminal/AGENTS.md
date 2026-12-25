# Terminal

The shell is a wrapped fish, `flake.wrappers.fish`. This concern is moving
off home-manager, so write new work as wrapper modules.

- `fish/options.nix`: our options on top of the upstream fish wrapper.
- `fish/wrapper.nix`: base configuration.
- `fish/<tool>.nix`: one file per tool, contributing to the fish wrapper.
- `fish/src/`: fish files, laid out like `~/.config/fish`.

## Adding a tool

1. Create `fish/<tool>.nix`. Define `flake.wrappers.<tool>` if it needs
   configuration.
2. Add it to `tools.<tool>`. The owning file sets the value; files that only
   use the tool set `lib.mkDefault`. This keeps one copy of each on `PATH`.
3. Put shell integration in `src/conf.d/<tool>.fish` and source it through
   `configFile.content`. Start it with `status is-interactive; or return`.
4. Register autoloaded functions with `functionFiles.<name>.path`.

## Rules

- Do not rely on the order in which `conf.d` files are sourced.
- Do not alias a standard command to a tool that behaves differently.
- Prefer what tools and plugins ship over custom functions.
- Space is the leader in normal mode. Match the Neovim bindings.
- Keep `--no-config` set to false. The upstream default breaks history.
- Keep the oh-my-posh config as JSON, usable from any shell or machine.

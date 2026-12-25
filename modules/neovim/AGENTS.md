# Neovim

A wrapped neovim, `flake.wrappers.neovim`, built with
[nix-wrapper-modules](https://github.com/BirdeeHub/nix-wrapper-modules) and
[lazy.nvim](https://github.com/folke/lazy.nvim). Nix fetches plugins, language
servers and tools. Lua does all runtime configuration, and lazy.nvim handles
loading and merging.

## Layout

- `neovim.nix`: the wrapper, its default aspects, the package and deployments.
- `options/`: the reusable wrapper module,
  `flake.lib.wrapperModules.lazy-neovim`, and the language `enable` options.
- `aspects/`: the Nix side of each concern. Languages are in `aspects/lang/`.
- `src/`: the neovim config directory.
  - `lua/options.lua`, `lua/keymaps.lua`: global settings and keymaps.
  - `lua/lazyspecs/`: the Lua side of each concern, mirroring `aspects/`.
  - `lua/snippets/`: LuaSnip snippets.
  - `lsp/<server>.lua`: one `vim.lsp.Config` per server.
  - `ftplugin/`, `queries/`: filetype settings and treesitter queries.
- `develop.nix`: the default dev shell and `prefetch-vim-plugin`.
- `lib.nix`: `mkConvergentType`, described under "Plugins".

## How Nix and Lua connect

The wrapper generates `init.lua`, which:

1. runs `lazy.configInitExtra`: `options.lua`, `keymaps.lua`, then
   `autocommands.lua`;
2. passes everything in `lazy.plugins` and `lazy.specs` to
   `require("lazy").setup`;
3. configures and enables every server in `lspConfig`.

A plugin therefore has two halves that lazy.nvim merges by name: Nix supplies
its store path, and Lua supplies its spec.

Keep `src/` free of Nix. Store paths and wrapper details belong in the `.nix`
files.

## Aspects

Each concern has a Nix file and usually a Lua spec file of the same name.

```nix
# aspects/editing.nix
{...}: {
  flake.wrappers.neovim = {
    pkgs,
    lib,
    config,
    ...
  }: {
    options.aspects.editing.enable =
      lib.mkEnableOption
      "Text editing features";
    config = lib.mkIf config.aspects.editing.enable {
      lazy = {
        plugins.mini-surround = {
          name = "mini.surround";
          pkg = pkgs.vimPlugins.mini-surround;
        };
        specs = [
          (config.lazy.configSrc + "/lua/lazyspecs/editing.lua")
        ];
      };
    };
  };
}
```

```lua
-- src/lua/lazyspecs/editing.lua
---@type LazySpec
return {
	{
		"echasnovski/mini.surround",
		event = "BufEnter",
		opts = {},
	},
}
```

An aspect may set:

- `lazy.plugins.<name>`: plugin packages.
- `lazy.specs`: paths to Lua spec files.
- `lspConfig.<server>.pkg`: a language server to install and enable.
- `runtimePkgs`: other executables, such as formatters, linters and CLI tools.
- `treesitter.grammars`: parsers, taken from
  `pkgs.vimPlugins.nvim-treesitter.builtGrammars` because those include their
  queries.
- `hosts.python3.withPackages`: Python packages for remote plugins.
- `settings.nvim_lua_env`: Lua packages.

`neovim.nix` enables the general aspects and the `sh`, `mdlangs` and
`markdown` languages. Leave other languages off there and enable them where
they are needed, usually in a project's dev shell:

```nix
config.packages.neovim.wrap {aspects.lang.python.enable = true;}
```

## Plugins

To add a plugin:

1. Choose the aspect it belongs to. For a new concern, create the Nix and Lua
   files, and enable the aspect in `neovim.nix` if it should be on by default.
2. Add it to `lazy.plugins`. If nixpkgs lacks it, build it in the same file
   from the output of `nix run .#prefetch-vim-plugin -- <github-url> [rev]`.
3. Configure it in the Lua spec file.
4. Add any executables it calls to `runtimePkgs`.

`name` must match the name lazy.nvim uses: the repository name, or the spec's
own `name` field if it sets one. Otherwise the two halves do not merge.

Several aspects may declare the same plugin. Identical declarations merge, and
conflicting ones fail evaluation. Declare every plugin an aspect needs instead
of relying on another aspect being enabled.

To extend a plugin that another concern owns, add a spec for it with
`optional = true`. For list options, also set `opts_extend`, or the list is
replaced instead of extended. Which-key groups and conform.nvim formatters are
added this way.

## Languages

To add a language:

1. Declare `aspects.lang.<language>.enable` in `options/lang/core.nix`.
2. Create `aspects/lang/<language>.nix`, with its config under `lib.mkIf`.
3. Set `lspConfig.<server>.pkg`.
4. Create `src/lsp/<server>.lua` with the same server name. Do not call
   `vim.lsp.enable`; the wrapper does.
5. Add grammars to `treesitter.grammars`, and formatters and linters to
   `runtimePkgs`.
6. If it needs plugin configuration, create
   `src/lua/lazyspecs/lang/<language>.lua` and add it to `lazy.specs`. Map
   formatters there with an `optional` conform.nvim spec.
7. Put indentation and other buffer settings in
   `src/ftplugin/<filetype>.lua`.

Use `lspConfig.<server>.config` only for settings that must come from Nix,
such as store paths. Everything else goes in `src/lsp/<server>.lua`.

## Style

- Indent Lua with tabs.
- Annotate spec files with `---@type LazySpec` and server files with
  `---@type vim.lsp.Config`.
- Give every keymap a `desc`. Which-key displays it.
- Leader is space and local leader is comma. Fish mirrors the leader bindings,
  so check `modules/terminal/fish/src` when changing them.

## Testing

```sh
nix build .#neovim
nix run .#neovim -- <file>
nix develop   # neovim with the Lua and Nix aspects enabled
```

`src/` is copied into the store, so Lua changes need a rebuild.

Neovim is built from its own pin, `nixpkgs-neovim`. `options.lua` uses the
private `vim._core.ui2` module, so check messages and the command line after
updating that pin.

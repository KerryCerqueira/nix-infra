# AGENTS.md

Personal Nix monorepo: NixOS hosts, home-manager profiles and wrapped
programs in one flake, built on [flake-parts](https://flake.parts/),
[import-tree](https://github.com/vic/import-tree) and the
[dendritic pattern](https://github.com/mightyiam/dendritic).

Read the nested `AGENTS.md` before working in `modules/neovim`,
`modules/terminal`, `modules/mcp` or `modules/filesystem`.

## Layout

Every `.nix` file under `modules/` is imported as a flake-parts module.
`git add` new files, or the flake will not see them.

Files are organized by concern, not by Nix abstraction layer. One file
may set `flake.nixosModules`, `flake.homeModules`, `flake.wrappers`,
`flake.lib` and `perSystem` together, and many files may define the same
module.

- `modules/hosts/<host>/`: host name, state version,
  `nixosConfigurations`.
- `modules/users/<user>/`: account and profile; `hosts/<host>.nix` for
  facts about that user on that host.
- `modules/<concern>/hosts/<host>.nix`: a concern's host-specific part.
  Hardware is `modules/hardware/<host>.nix`.
- `modules/packaging/`: package builders and prefetch helpers.

Module names, in both `nixosModules` and `homeModules`:

- `<host>`: the whole host. `<host>-core`, where present, is the part
  shared with `<host>-installer`.
- `<user>`: the user everywhere. `<user>-<host>`: that user on that
  host.
- napoleon's user module is `jovianUser`; its account is `steam`.

## Deploying a concern

A concern declares where it is deployed. Do not add imports to host or
user files.

```nix
{
  flake.homeModules.example = {...};
  deployments.homeModules.example = ["kerry" "erika-panza"];
}
```

When the content differs per target, such as a per-host secret, define
the targets directly with `lib.genAttrs [ ... ] (host: ...)`.

## References

- Refer to sibling modules as `config.flake.<output>.<name>`, never by
  path or through `self`. `deployments.nix` uses `self` to avoid
  recursion.
- Inside a NixOS, home, wrapper or `perSystem` function, `config` is
  shadowed. Bind the outer arguments with `top@{...}` and use
  `top.config`.
- Reach packages through `moduleWithSystem`, naming only the arguments
  used:

  ```nix
  {moduleWithSystem, ...}: {
    flake.nixosModules.example = moduleWithSystem (
      perSystem @ {config}: {...}: {
        environment.systemPackages = [perSystem.config.packages.example];
      }
    );
  }
  ```

- Do not use `specialArgs`. Shared data goes in `flake.lib.constants`.
- Overlays belong to NixOS configurations or dev shells, not to
  wrappers.

## Channels

- Stable: claudius, mushu, panza. Unstable: napoleon, sebastiao.
- Modules from channel-bound inputs come in pairs, such as `sops-stable`
  and `sops-unstable`. Deploy the one matching the host.
- Neovim has its own pin, `nixpkgs-neovim`.
- cruncher is a standalone home-manager configuration.

## Secrets

Managed by sops-nix. Each host decrypts with its SSH host key.

- **Never create, edit, decrypt or print anything under a `secrets/`
  directory or in a `secrets.yaml`.** Ask Kerry to do it.
- Prefer one binary file per secret beside its concern, under
  `secrets/<host>/` when it is host-specific.
- Declare secrets at system level with an explicit `owner` and `mode`.
  Home modules read `osConfig.sops.secrets.<name>.path`.
- A new secret path needs a matching rule in `.sops.yaml`.
- Never interpolate a secret's value into Nix. The store is
  world-readable.

## Style

- Format with `alejandra`; aim for 80 columns.
- Group attributes: `foo = {bar = 1; baz = 2;};`, not repeated `foo.`
  paths.
- Write a program's configuration in its own language and link it from
  Nix.

## Commands

Evaluation needs the `nix-command`, `flakes` and `pipe-operators`
features.

```sh
nix flake check
nix build .#nixosConfigurations.<host>.config.system.build.toplevel
nix build .#nixosConfigurations.<host>-installer.config.system.build.isoImage
nix build .#<wrapper>   # each flake.wrappers.<name> is also a package
nix develop             # sops, age, ssh-to-age, neovim with Lua and Nix
```

Do not deploy. Installation, Secure Boot and TPM steps are in
`docs/deployment.md`.

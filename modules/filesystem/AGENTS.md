# Filesystems

Disks are declared with disko: LUKS, btrfs subvolumes and TPM2 unlock.

**Never run disko or any formatting command.** Disko only creates layouts at
install time. A subvolume added here must be created by hand before the next
boot; see `docs/btrfs-migration.md`.

- `hosts/<host>.nix`: the disk layout. Identify disks by `/dev/disk/by-id`.
- `users/<user>/<host>.nix`: that user's home subvolume, snapshot exclusions
  and snapper config, added to the `<user>-<host>` module.

## Paths inside home directories

Mount units and tmpfiles create missing parents as `root:root`, which breaks
Steam and home-manager.

- Declare each missing parent with a tmpfiles `d` rule owned by the user.
- Use a `v` rule for a path excluded from snapshots. Never put a `d` rule on
  the same path, or it silently stops being a subvolume.
- Do not mount bulk storage into a home. Point the program at it instead.
- Leave secrets in `/run/secrets` and point programs there.

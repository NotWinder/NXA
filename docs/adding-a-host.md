# Adding a New Host

This guide walks through adding a new NixOS host to this flake. The flake uses
the dendritic pattern: hosts are data-table entries in `hosts/default.nix`,
composed from named aspects in the `flake.modules.<class>.<name>` registry.

## Step 1: Create the host directory

```bash
mkdir -p hosts/<hostname>/modules
```

## Step 2: Create `hosts/<hostname>/host.nix`

```nix
{
  imports = [
    ./fs.nix
    ./modules
  ];
}
```

## Step 3: Create filesystem config

If using **disko** (btrfs with automatic partitioning):

```nix
{
  imports = [../../modules/system/disko-btrfs.nix];

  # the disk to partition (default: /dev/sda); check with `lsblk` first
  disko.devices.disk.main.device = "/dev/disk/by-id/<disk-id>";
}
```

If using **manual filesystem config**, create `hosts/<hostname>/fs.nix` with your mount points.

## Step 4: Create module files under `hosts/<hostname>/modules/`

At minimum, create a `default.nix` that imports your host-specific option files
(`device.nix`, `profiles.nix`, `usrEnv.nix`, plus `system.nix` and `style.nix`
(GTK/Qt theming, see `hosts/cipher`) if needed). These
set the `config.custom.*` options; see the existing hosts and `modules/options/`
for the full option tree. Pick the window manager with
`custom.usrEnv.programs.<hyprland|niri>.enable = true`.

Common values are already defaults, so only set what differs:

- every host: UEFI grub boot, `/tmp` on disk, and btrfs/vfat/ntfs/exfat support
  (`modules/options/system/`);
- `graphical` role: video, sound, bluetooth, k8s tooling and Tor
  (`modules/roles/graphical.nix`); docker and qemu are per-host opt-ins.

A graphical desktop that matches these (e.g. `amadeus`) needs no `system.nix`
at all.

## Step 5: Register the host in `hosts/default.nix`

Add one row to the `hosts` data table, overriding only what differs from the
defaults (`graphical` role, `desktop` home aspect, no features, `x86_64-linux`):

```nix
<hostname> = { };                            # or e.g. { features = [ "ssh" "gaming" ]; }
```

Servers set `roles = [ "headless" "server" ]` and their own `home`. Enable the
`workstation` profile (browsers, terminals, media, firejail) via
`custom.profiles.workstation.enable = true` in
`hosts/<hostname>/modules/profiles.nix` if the host is a desktop.

## Step 6: Home-manager deltas (only if the host differs)

Create `modules/home/users/<hostname>.nix` and select it with
`home = [ "<hostname>" ]` in the host's row:

```nix
{ self, ... }: {
  flake.modules.homeManager.<hostname> = {
    imports = [
      self.modules.homeManager.desktop   # or base + cli for servers
    ];
    # host-specific settings here
  };
}
```

## Step 7: Set up secrets (optional)

If the host needs secrets:

1. Add an age key for the host in `.sops.yaml`
2. Regenerate `secrets.yaml` with the new key
3. Add the host's secret settings in its `system.nix` if SSH keys etc. are needed

## Step 8: Build and deploy

```bash
# Build the system closure
nix build .#nixosConfigurations.<hostname>.config.system.build.toplevel

# Deploy (on the target machine)
sudo nixos-rebuild switch --flake .#<hostname>

# ...or with colmena: every host in the data table is a node automatically
colmena apply --on <hostname>    # remotely, over SSH to <hostname>
colmena apply-local --sudo       # on the host itself
```

For disko-based installs (first-time setup):

```bash
# erases the disk set in hosts/<hostname>/fs.nix
sudo nix run github:nix-community/disko -- --mode destroy,format,mount --flake .#<hostname>
sudo nixos-install --flake .#<hostname>
```
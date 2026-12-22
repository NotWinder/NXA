AGENTS

This file gives concise, actionable rules and commands for automated agents (and humans) working in this repository.
Follow these exactly unless a change is justified and recorded in the git history.

## Architecture

- **flake-parts entrypoint:** `flake.nix` auto-loads the aspect files at the top of `modules/` via `import-tree` (skipping `modules/_lib/` and the legacy NixOS trees `options|system|hardware|nix|virt|profiles`), and imports `./hosts`, `./lib`, and `./modules/_lib/registry.nix` as flake-parts sub-flakes.
- **Aspect registry:** every module registers a named aspect under `flake.modules.<class>.<name>` (declared in `modules/_lib/registry.nix`; strictly two levels, class → name). The registry's `apply` tags every aspect with `_class`/`_file`, so evals reject cross-class aspects. Classes in use:
  - `nixos` — everything evaluated in the NixOS eval: coarse wrappers over the legacy trees `base` (→ `options/`), `system`, `hardware`, `nix`, `virt`, `profiles` (each wraps its tree's top-level `module.nix`); roles as flat aspects `graphical`, `headless`, `server` (`modules/roles/*.nix`; the former `workstation` role was folded into the workstation profile in phase 5); universal `sops` (`modules/sops.nix`); multi-class feature nixos sides. (The former per-host aspects under `modules/hosts/` were dead — registered but never consumed — and were removed in the 2026-12 review; hosts compose `host.nix` by path from the data table.)
  - `homeManager` — home-manager aspects: `base`, `cli`, `gui`, `misc`, `themes`, `git`, per-WM (`hyprland`/`niri`; the unused `sway` tree was removed in the 2026-12 review), `desktop` (the default, composing the shared ones) + per-host aspects under `modules/home/users/` for hosts that differ. Multi-class features (`ssh`, `gaming`) register both a `nixos` and a `homeManager` aspect from one combined file at the top of `modules/` (e.g. `modules/ssh.nix`, `modules/gaming.nix`).
- **Hosts:** `hosts/default.nix` is a data table (`roles`, `home`, `features`, `system` per host); each host is assembled from the registry by `mkModulesFor` (nixos tree aspects + role aspects + feature aspects (optional nixos side; an unknown feature name fails evaluation) + sops-nix/home-manager + per-host home aspect selection = `home ++ features`), then wrapped by `lib.mkNixosSystem`. Host-specific files stay in `hosts/<name>/` (`host.nix` + `modules/` + filesystem config).
- **Custom library:** `lib/` extends `nixpkgs.lib` with the custom functions that are actually consumed, exposed at the top level: `lib.mkNixosSystem`, `lib.isx86Linux`, `lib.mkGraphicalService`, `lib.serializeTheme`, plus the `lib.xdgTemplate` path. (The former `extendedLib.*` namespace and the unused helpers — `mkSystem`, `mkService`, `primaryMonitor`, `hardenService`, `mkHyprlandService`, `compileSCSS` — were removed in the 2026-12 review.)
- **Option namespace:** All custom options live under `config.custom.*` (declared in `modules/options/`). See README for the full tree.
- **Module trees (`modules/`):**
  - `modules/options/` — declares the `config.custom.*` option tree (usrEnv, system, style, device, profiles, meta).
  - `modules/system/` — system-level module implementations.
  - `modules/system/btrfs-snapshots.nix` — shared btrfs snapshot logic (auto-imported, conditional).
  - `modules/system/secure-mount-options.nix` — shared `/boot` security defaults (auto-imported).
  - `modules/system/disko-btrfs.nix` — shared disko btrfs partition layout.
  - `modules/system/home-manager/module.nix` — the home-manager wiring: sets `home-manager.users.<mainUser>.imports` from the `homeManager` registry aspects selected in `custom.usrEnv.home.aspects`.
  - `modules/hardware/` — hardware-specific modules (CPU, GPU, sound, video, bluetooth).
  - `modules/roles/` — role presets: `graphical`, `headless`, `server`.
  - `modules/profiles/` — profile composables (firejail, tor, workstation).
  - `modules/virt/` — virtualization modules (docker, qemu, waydroid, distrobox).
  - Module discovery: aspect files at the top of `modules/` auto-load via `import-tree`; the legacy trees are excluded there and loaded through the `nixos` registry aspects (each wraps its tree's `module.nix`).
- **Home-manager:** aspects live under `flake.modules.homeManager` (shared in `modules/home.nix` / `modules/_lib/home/`, per-host deltas under `modules/home/users/`); the wiring in `modules/system/home-manager/module.nix` composes the host's selected aspects. No `extraSpecialArgs`/`specialArgs` are passed to home-manager.
- **Secrets:** SOPS-managed (`.sops.yaml` with age keys per user/host; `secrets.yaml` encrypted). The `sops-nix` flake input is used at the host level.

## Build / Lint / Test

```bash
nix flake check                                     # build every host (checks.<system>.<host>)
just check-eval                                     # evaluate every host without building (see justfile; not `nix flake check --no-build`, whose read-only store breaks on a fresh machine)
nix flake show [--json | jq '.']                    # discover all outputs
nix build .#nixosConfigurations.<hostname>.config.system.build.toplevel  # build single host
nix develop                                         # shell with nixpkgs-fmt, deadnix, statix, just, jq, sops
just lint                                           # deadnix + statix (run inside `nix develop`; CI enforces it)
just update                                         # update flake inputs, then check-eval
```

Formatting (run before committing):
```bash
nix fmt                                             # nixpkgs-fmt over the tree; `nix fmt -- --check .` to check only
jq . <file>.json >/dev/null                         # validate JSON
```

Flake tooling outputs (formatter, dev shell, per-host checks) live in `modules/dev.nix`; the colmena deployment hive (`colmenaHive`, one node per host, reusing each host's modules) in `modules/deploy.nix`. Deploy with `colmena apply --on <host>` or `just deploy <host>`.

## Key conventions

- **All custom options** are under `config.custom.*` (declared in `modules/options/`, accessed as `config.custom.usrEnv`, `config.custom.system`, etc.).
- **Roles** stack tags and defaults: graphical adds `system.nixos.tags = ["graphical"]` plus `mkDefault` desktop settings (video/sound/bluetooth, virtualisation, Tor). Universal host defaults (UEFI grub, filesystems) are the option defaults in `modules/options/system/`; host files set only what differs.
- **stateVersion:** `system.stateVersion` defaults to `"25.05"` in `modules/options/system/module.nix`; home-manager stays at `"23.11"`. Do not bump either.
- **Host modules** are assembled by `mkModulesFor` in `hosts/default.nix`: nixos tree aspects (base/system/hardware/nix/virt/profiles) + roles + extra modules (sops-nix, home-manager).
- **ExtraModules pattern:** always pass `sops-nix` and `hm` as extra modules for graphical/workstation hosts (done centrally in `mkModulesFor`).
- **Adding a host:** see `docs/adding-a-host.md`.

## Secrets safety

- The repo contains `secrets/secrets.yaml` (SOPS-encrypted) and `secrets/.sops.yaml` (age key config).
- Agents must never print, transmit, or commit secrets.
- Use the repo's existing SOPS workflow (age keys + sops-nix) — do not add raw secrets to commits.
- **Sops conventions (phase 5):** the global `defaultSopsFile = ../secrets/secrets.yaml` lives in `modules/sops.nix` (a universal `nixos.sops` aspect, composed for every host); secret entries are declared by the module that uses them (e.g. the MusicBrainz ones in `modules/profiles/workstation.nix`), host-only ones in `hosts/<name>/modules/system.nix`; consumers read paths via `config.sops.secrets.<name>.path` (see `modules/system/services/networking/wireguard.nix`, `modules/system/programs/ssh.nix`).

## Commits & PRs

- One-line imperative summary + body explaining why, not just what.
- Do not force-push main branches. Prefer a branch + PR for rebases.
- CI (`.github/workflows/check.yml`): formatting, `just lint` and `just check-eval` on every push/PR; per-host builds on pushes to `main` and manual runs. No pre-commit hooks are configured.

## Tooling

- If formatting tools aren't installed locally: `nix fmt` or `nix develop`
- The `.gitignore` ignores `result`, `result-*`, `.direnv/`, `.claude/`, `*.hm.old` and `hosts/*/certs/*.key`.

## Before committing

- Run `nix fmt` (nixpkgs-fmt) on changed `.nix` files.
- Run `just lint` inside `nix develop`.
- Ensure no secrets are staged.
- Run `just check-eval` (or `nix flake check` to also build) if the change touches build logic. Don't read package contents at eval time (`readFile`/`pathExists` on a package, i.e. IFD): CI disallows it.

If blocked or ambiguous: pick the least-surprising option (minimal change that keeps the build green) and note the choice in the commit message.

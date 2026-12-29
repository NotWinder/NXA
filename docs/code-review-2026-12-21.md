# Full-repo code review — 2026-12-21

Baseline: `just check-eval` passes — all 8 hosts, devShell, formatter, colmena hive evaluate clean.
Findings are about quality, security, and structure, not breakage.

Status legend: `[ ]` pending · `[~]` in progress · `[x]` done · `[deferred]` consciously postponed

---

## 1. What's structurally good

The aspect-registry design (`modules/_lib/registry.nix` + flake-parts) is sound: class-tagged
aspects, `_file` provenance, hosts assembled from a data table, `mkNixosSystem` wrapper, colmena
reusing the same modules. The dendritic migration landed cleanly — no double-imports, HM wiring
passes `osConfig` correctly, and all 15 flake inputs are consumed.

---

## 2. P0 — Security

| # | Item | Status |
|---|------|--------|
| 1 | Plaintext MusicBrainz credentials (`modules/_lib/home/cipher/cli/media/beets.nix:66-67`), active on all 7 graphical hosts via the workstation profile | `[x]` moved to sops (`musicbrainz_user`/`musicbrainz_pass`), merged into the beets config at HM activation; **owner: rotate the password, then `sops secrets/secrets.yaml`** |
| 2 | Committed yescrypt hash as `initialHashedPassword`, identical on every host (`modules/system/users/user.nix:26`) | `[x]` moved to sops (`main_user_password_hash`, `neededForUsers`), consumed via `hashedPasswordFile`; applied at user creation (mutableUsers=true), existing users unaffected |
| 3 | Firewall disabled fleet-wide (`modules/system/networking/module.nix:24`); `openFirewall` is a no-op; `nftables.enable` option has no implementation | `[x]` on by default since 2026-12-29 (`trustedInterfaces` covers the sing-box tunnel and Docker); services open their own ports. nftables not implemented |
| 4 | Single age recipient encrypts all secrets for all hosts; malformed `keys:` structure in `secrets/.sops.yaml` | `[deferred]` keep as-is for now |
| 5 | `forticlient-ipsec.xml` at repo root with plaintext PSK, untracked only via local `.git/info/exclude` | `[x]` deleted (replaced by vpnc); exclude entry removed |
| 6 | `_lib/home/ssh.nix`: 363-line dump with duplicated machine entries and inconsistent naming | `[x]` deduplicated (9 identical `comp-*` entries removed) and marked pending review; **owner: prune dead entries from the listed aliases** |
| 7 | Misc: Bluetooth `JustWorksRepairing="always"`; adb udev `MODE="0666"`; Steam `dedicatedServer.openFirewall=true`; qemu trusts phantom `br0`; garage `RUST_LOG=debug` + admin API on `[::]:3903` | `[x]` JustWorksRepairing→confirm; adb MODE→0660 + `adbusers` group now declared; steam openFirewall→false; br0 removed; RUST_LOG→warn. Garage admin-API bind left as-is (latent, no host enables it) |

### Phase 0 changes applied (2026-12-21)

- `secrets/secrets.yaml`: added `main_user_password_hash`, `musicbrainz_user`, `musicbrainz_pass` (sops-encrypted).
- `modules/_lib/home/cipher/cli/media/beets.nix`: credentials out of the nix store; sops secrets merged into `~/.config/beets/config.yaml` by a `home.activation` step (YAML-escaped, 0600); assertion if secrets undeclared.
- `modules/profiles/workstation.nix`: declares `sops.secrets.musicbrainz_{user,pass}` (owner = mainUser) when beets is enabled.
- `modules/system/users/user.nix`: `initialHashedPassword` removed; `hashedPasswordFile` from sops.
- `modules/system/networking/module.nix`: firewall-disable rationale documented.
- `modules/_lib/home/ssh.nix`: duplicate aliases removed; review marker added.
- `modules/hardware/bluetooth.nix`, `modules/system/programs/adb.nix`, `modules/system/programs/gaming/steam.nix`, `modules/virt/qemu.nix`, `modules/system/services/databases/garage.nix`: misc hardening (see table).
- `forticlient-ipsec.xml` deleted.
- Verified: `just check-eval` passes for all 8 hosts; sops manifests inspected per host.

### Phase 1 changes applied (2026-12-21)

- WM: `custom.programs.hyprland.enable = true` on heu/magi/wired (P4 refactor deferred).
- Hyprland: `workspace_swipe_distance = 300`; `$MODSHIFT` defined; duplicate workspace-bind block removed; `monitors.conf`/`workspaces.conf` created-if-missing at activation.
- niri: window-rule regexes unquoted (Firefox-PiP + KeePassXC rules live again); dead swaylock/orca binds removed; terminal bind via option.
- `SSH_AUTH_SOCK` moved to `/etc/profile.d/ssh-auth-sock.sh`.
- mangohud disabled on brau1589/cipher (config kept).
- rofi install gate dropped the `desktop != "none"` condition.
- lorian: pulse fallback gated; asusd behind new `custom.device.asus.enable` (on for brau1589 only — confirmed ASUS host); thunar/wireshark desktop/laptop-gated; k8s tooling behind `virtualisation.enable`; AI/MCP + dev toolchain behind `workstation.enable`; `video=` param gated on `video.enable`; power key → poweroff on non-video hosts. fish kept (login shell).
- swapfile: nixpkgs `size` convergence dropped (it `rm -f`s mismatched files); create-if-missing `ExecStartPre` added — never resizes an existing swapfile.
- flatpak `XDG_DATA_DIRS` prepends instead of replacing; `btusb` → `boot.kernelModules`; `git.nix` menu source direct (no `runCommandLocal`); initrd `tpm` gated on `hasTPM`; `device.type` default `null` (assertion now fires); `/etc/nyx` whole-flake symlink removed.
- brau1589 DNS: kept, documented (coredns container).
- Verified: `just check-eval` passes for all 8 hosts; per-host spot checks (lorian package/service set, heu hyprland, brau1589 asusd, swap units, configurationRevision); `nix fmt --check` clean.

---

## 3. P1 — Bugs broken today — ✅ COMPLETE 2026-12-21

| # | Item | Status |
|---|------|--------|
| 1 | heu/magi/wired have no WM (`custom.usrEnv.desktop` has no consumer) | `[x]` cleanup: `custom.programs.hyprland.enable = true` added on all three. P4 item 3 (one WM-selection mechanism) remains the main fix |
| 2 | Hyprland config bugs (`workspace_swipe_distance = true`, undefined `$MODSHIFT`, missing `monitors.conf`/`workspaces.conf` sources, duplicate workspace binds) | `[x]` swipe distance → 300; `$MODSHIFT = SUPER SHIFT` defined; source files created-if-missing at activation (nwg-displays workflow preserved); generated duplicate bind block removed |
| 3 | niri rules silently dead (KDL-style `r#"..."#` quoting) | `[x]` plain strings; Firefox-PiP + KeePassXC rules now match |
| 4 | `SSH_AUTH_SOCK` literal `${UID}` | `[x]` replaced with `/etc/profile.d/ssh-auth-sock.sh` (guarded, expands at shell start). Note: fish doesn't read /etc/profile |
| 5 | mangohud `no_display = true` | `[x]` switched off on brau1589 + cipher (`gaming.mangohud.enable = false`); config kept for a later pass |
| 6 | Launcher mismatch (rofi not installed where binds spawn it; dead swaylock/orca binds) | `[x]` rofi gate dropped the `desktop != "none"` condition; niri's dead swaylock/orca binds removed; niri terminal bind now uses `custom.usrEnv.programs.default.terminal` |
| 7 | lorian overload (PulseAudio, asusd, Thunar, wireshark, k8s tooling, AI/dev stack, HDMI kernel param, power-button suspend) | `[x]` all removed: pulse fallback gated on sound support; asusd behind new `custom.device.asus.enable` (on for brau1589 only — confirmed ASUS host 2026-12-21); thunar/wireshark gated to desktop/laptop; k8s tooling behind `virtualisation.enable`; AI+MCP and node/python/cargo/go behind `workstation.enable`; video= param gated on `video.enable`; power key → poweroff without video. fish kept (lorian's login shell) |
| 8 | sing-box config wiped on reboot | `[deferred]` retired until a more general fix (owner decision 2026-12-21) |
| 9 | brau1589 DNS → 127.0.0.1 | `[kept]` deliberate: coredns Docker container decides the upstream; documented in `hosts/brau1589/modules/system.nix` |
| 10 | Dirty-tree revision recording + whole-flake `/etc/nyx` symlink | `[x]` verified nix already records `<rev>-dirty` for dirty trees (original expression was correct); `/etc/nyx` symlink removed (no consumer; copied the whole worktree into the store) |
| 11 | Smaller: swapfile, flatpak XDG_DATA_DIRS, btusb, git.nix IFD-build, TPM, device.type | `[x]` swap: dropped nixpkgs' destructive `size` convergence, added create-if-missing (never resizes — protects brau1589); XDG_DATA_DIRS now prepends instead of replacing; `btusb` → `boot.kernelModules`; git.nix uses a direct source (no eval-time build); initrd TPM gated on `hasTPM`; `device.type` default `null` so its assertion fires |

---

## 4. P2 — Latent bugs / eval bombs

- Selecting `colorScheme.name = "Tokyonight Storm"` throws at eval (slug `tokyonight-storm` vs file `tokyo-night.nix`) — same root cause as the foot-preset mismatch.
- `mongodb` with `enableAuth` + no `initialRootPasswordFile` → nixpkgs assertion fails eval; `ntpd-rs` asserts against timesyncd (which is enabled); postgres `dataDir = /srv/storage/postgresql/15` is never provisioned → `initdb` fails on a fresh host; `redis.nix` uses the renamed `services.redis.enable` and is never imported, while searxng flips `database.redis.enable` expecting a socket.
- ZFS module sets `boot.kernelPackages` at plain priority vs `mkOverride 500` kernel selector → a custom-kernel ZFS host gets a kernel without ZFS → **unbootable pool**.
- Impermanence: assertion message describes the *opposite* of the failure; rollback service hardcodes `/dev/mapper/enc` + a `/root-blank` subvolume disko never creates; 5 `extra*` options never consumed.
- HM wiring: unguarded `registry.${name}` lookup (cryptic error on typo); `aspects = [ ]` fails opaquely; only `mainUser` is wired despite `custom.system.users` promising a list; default aspects include the GUI stack.
- `swaybg.nix`: `builtins.fetchurl` with `lib.fakeHash` — eval-time network fetch with a placeholder hash.
- brau1589 uses the legacy `wayland.windowManager.niri` namespace (rest of repo: `programs.niri`) — its F5 bind may be inert.
- `DISKO_DEVICE` is read via `builtins.getEnv` at eval time with a `/dev/sda` fallback — the same flake evaluates different (potentially destructive) configs depending on shell env; undocumented in `adding-a-host.md`.
- `mkForce 2` on boot timeout makes it un-overridable; `secure-mount-options` creates a `/boot` entry with no `fsType` if a future host sets `isUEFI` without defining `/boot`.

---

## 5. P3 — Dead code inventory — ✅ COMPLETE 2026-12-21 (5 commits)

Purged as listed, except: `nftables.enable` kept (deferred firewall work, P2.2), `usrEnv.desktop`/`device.monitors`/`screenlock` kept for the P4 WM-selection consolidation, `virtualisation.enable` now consumed (k8s gate, P1). New finding during the purge: **`syncthing` was listed as dead but is actually enabled unconditionally** by `modules/system/services/syncthing.nix` on every host (no config, no host asked for it) — left running; the owner decided to keep it (2026-12-22).

| Area | Items |
|---|---|
| Host assembly | `modules/hosts/*.nix` — all 8 files, never consumed (double-import hazard if ever wired) |
| Hosts | `hosts/brau1589/disko.nix` (unimported near-copy of shared layout) |
| Services | entire `databases/` tree (no host enables any), `redis.nix` (unimported + stale option), `searxng`/`syncthing`/`nginx` (no nginx impl exists), `ntpd.nix`, `security/` tree (literally empty) |
| Boot | systemd-boot loader, secure-boot/lanzaboote, plymouth/memtest, LVM, mdadm.conf |
| Other | `impermanence.nix` + options, `podman.nix` (unreachable), sway tree (4 files, no host enables sway), `windowrule.nix` (100% commented), commented legacy git config, `noisetorch` (replaced by rnnoise), orphaned `cava.nix`, ccache module, kmscon block, phantom `nix-builder` trusted user, dead nix-gc AC-power override |
| Options | ~25 dead: `nftables.enable`, `optimizeTcp`, `headscale`, `vaultwarden`, `fixWebcam`, `tailscale.isClient/isServer`, `virtualisation.enable`, `libvirt.enable`, `printing.extraDrivers`, `usrEnv.desktop`, `device.monitors`, `style.wallpapers`, `colorScheme.variant`, `gtk.usePortal`, `gaming.chess`, impermanence `extra*` ×5, `boot.recommendedLoaderConfig`/`loadRecommendedModules`, `programs.editors`, `git.{enable,signingKey}`, `default.{fileManager,editor,launcher}`, `meta.system/nodeAddress`, plus 15 copy-pasted `host`/`port` blocks where **only `searxng.settings.port` is read** |
| lib | `primaryMonitor`, `hardenService`, `mkHyprlandService`, `compileSCSS`, `mkSystem` alias, `extendedLib` namespace (nothing consumes it; everyone uses top-level aliases) |
| Also | dead sops secret `vaultwarden_server_key` + orphan `ca.pem`/postgres DB hooks; disabled `brand-crawler-stack` unit; `/snapshots` subvolume created but never used (snapshots write to `/var/lib/snapshots` on root); `dejavu_fonts` listed twice; `kubernetese.nix` typo |

---

## 6. P4 — Structural refactor proposals

1. **Firewall posture**: enable by default (`mkDefault true`), implement the nftables option, per-host allowlists, role-driven. (Blocked on the sing-box investigation — see P0.3.)
2. **One host-assembly model**: delete `modules/hosts/`, keep the data table; derive `home` from hostname and default `system`; replace `registry.nixos.${f} or { }` with an assertion so feature typos fail loudly instead of silently dropping.
3. **One WM-selection mechanism**: make `custom.usrEnv.desktop` the single source of truth that derives `custom.programs.<wm>.enable` (fixes heu/magi/wired + rofi gate + amadeus/salieri inconsistency), then delete or wire the dead option.
4. **Consolidate the option tree**: merge `custom.programs.*` into `custom.usrEnv.programs.*`; move `config.meta.*` under `custom.*`; unify screenlock/wallpaper gating; generate the palette enum from `builtins.readDir ./palettes` (11 of 13 palettes unreachable); fix `types.port` everywhere.
5. **`_lib/home/cipher/` → rename to `shared/`** (live HM config for *all* hosts — the name is a misnomer), and delete the 6 byte-identical per-user passthroughs or make the per-user layer the only place deltas live.
6. **ssh.nix → data table**: one `{ name = { ip, user, port } }` table generating aliases; purge employer infra; replace the key-copy systemd service with sops `path=` (today the private key exists in two places and rotation leaves a stale copy).
7. **Collapse service options**: the 15 `host`/`port` blocks → a `mkListenSvc` data-table builder (or delete all but the consumed ones).
8. **Unify filesystems**: disko everywhere with an injectable device (kill the `getEnv` footgun), generate per-host install-time disko files from the shared module, one snapshot location (point the service at disko's `/snapshots`).
9. **Per-host package sets**: gate AI/dev/k8s/Thunar/wireshark by role — lorian should get almost nothing; the graphical role shouldn't mkDefault qemu+docker+kvmgt onto every desktop.
10. **stateVersion**: `mkDefault "25.05"` once in the options tree (kill the 8× repetition), align HM's `23.11` → `25.05`, move real defaults out of the option-file `default`s that `mkDefault`s shadow.
11. **nix tree cleanup**: migrate deprecated `connect-timeout`, remove phantom trust, one store-optimise mechanism, document or fix the pure-eval/dirty stack, drop the pointless `NIX_PATH` entry, consider exposing only what's needed in `/etc` instead of the whole flake.
12. **Input hygiene**: add `nixpkgs.follows` to `nyxexprs` (pulls a second nixpkgs into the eval graph); pin the dms fork (personal fork on a floating `stable` branch); comment the deliberate hyprland-nixpkgs pinning.

---

## 7. P5 — CI, tooling, docs

- **CI gaps**: no deadnix/statix anywhere; shellcheck/shfmt recipes are dead (zero `.sh` files exist); AGENTS.md references a nonexistent `.yamllint.yaml`; PR build host hardcoded to `lorian`; no `concurrency` group; CI duplicates `check-eval` verbatim instead of calling it; aarch64 never eval-checked.
- **Doc drift**: README advertises `custom.hardware.*`/`custom.services.*` that don't exist; `forticlient` feature missing from all docs; AGENTS.md's `.gitignore`/`home ++ features`/`mkService` claims are stale; `adding-a-host.md` misses `DISKO_DEVICE`, `style.nix`, and the install command can't work for disko hosts; `meta.nix` docs reference Headscale and a nonexistent `hosts.nix`; nyx/nxa branding mixed (`/etc/nyx`, `nyxLib`, self-referential comment).
- **Suggestion**: add a `just update` recipe (`nix flake update && just check-eval`) + scheduled eval-only job to make nixos-unstable tracking deliberate rather than ad hoc.

---

## 8. Work order

- **Phase 0 (P0 security)** — ✅ COMPLETE 2026-12-21 (see status table in §2; committed + pushed).
- **Phase 1 (quick wins)** — ✅ COMPLETE 2026-12-21 (§3 all items resolved; sing-box deferred by owner; committed + pushed).
- **Phase 2 (security posture)** — ✅ 2026-12-29; see §9.
- **Phase 3 (dead code purge)** — ✅ COMPLETE 2026-12-21 (5 commits; see §5 for the syncthing exception + kept-for-P4 items).
- **Phase 4 (structural)** — ✅ 2026-12-22: §6 items 2-5, 8 and 10-12 (item 7 was covered by Phase 3). Item 6 (ssh): on 2026-12-29 the host list moved into the `ssh_hosts` sops secret (all entries kept; still in git history); the private-key copy service is unchanged. The ZFS kernel conflict in §4 is parked for much later (owner, 2026-12-22); check cipher before touching it. Deviations: `custom.usrEnv.desktop` was removed rather than wired up (brau1589 runs two WMs); hosts default to the `desktop` home aspect instead of one named after the host; `nyxexprs` has no nixpkgs input to follow.
- **Phase 5 (tooling/docs)** — ✅ 2026-12-22: deadnix + statix in CI (`repeated_keys` disabled, ZFS module excluded from statix), concurrency group, CI calls `just check-eval`, shell tooling removed, `just update`, doc fixes. Skipped: scheduled update job, aarch64 eval (all hosts are x86_64).

---

## 9. Phase 2 (security posture) — status (2026-12-21)

| # | Item | Status |
|---|------|--------|
| 1 | sshd hardening | `[x]` keys-only on every host: `PasswordAuthentication`/`KbdInteractiveAuthentication` off, `PermitRootLogin = "prohibit-password"`. Required fixing inbound auth first: nothing populated `authorized_keys` (the ssh feature only provisioned the *outbound* keypair), so key-only auth would have locked everyone out. The fleet public key is now a plaintext string in the global sshd module (public keys are not secret; `authorizedKeys.keyFiles` is read at eval time and cannot point at runtime sops paths). The sops `ssh_public_key` secret remains for the outbound keypair copy. ⚠️ nix now owns `~/.ssh/authorized_keys` — hand-added keys on a host are replaced on next switch. |
| 2 | firewall + nftables | `[x]` firewall on by default (2026-12-29); nftables not implemented. |
| 3 | graphical-role virt defaults (qemu/docker/kvmgt) | `[x]` qemu + docker mkDefaults dropped from the graphical role (2026-12-21); docker explicitly enabled on cipher + brau1589 (the media-stack hosts); `kvmgt` removed from the opt-in qemu module (Intel-only GVT-g, gone from recent kernels); `oci-containers.backend = "docker"` scoped to docker-enabled hosts. Verified: libvirtd/qemu off everywhere, k8s tooling still on desktops, absent on lorian. |
| 4 | forticlient feature | `[x]` removed from brau1589's features and `modules/forticlient.nix` deleted (replaced by vpnc). The strongswan overlay + `integrity_test` bits stay — nm-l2tp's L2TP/IPsec needs IKEv1 regardless of FortiGate. |
| 5 | Minor leftovers (qemu `namespaces = []`/`dynamic_ownership` confirmation, Tor double-gating comment) | `[x]` qemu settings moot (owner confirmed nothing uses qemu; module stays opt-in — revisit if ever re-enabled); Tor double-gating documented in `modules/roles/graphical.nix`. |
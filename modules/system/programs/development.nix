{ pkgs, lib, config, ... }: {
  # Developer toolchain: workstations only. Headless/server hosts (lorian)
  # don't get node/python/cargo/go (code review P1.7).
  environment.systemPackages = with pkgs;
    lib.optionals config.custom.profiles.workstation.enable [
      nodejs_24
      python3
      cargo
      rustup
      go
    ];
}

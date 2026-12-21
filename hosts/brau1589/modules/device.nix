{
  config.custom = {
    device = {
      type = "desktop";
      cpu.type = "amd";
      gpu = {
        type = "hybrid-nv";
        nvidia.isHybrid = true;
        nvidia.nvidiaOpen = true;
      };
      monitors = [ "HDMI-A-1" ];
      hasBluetooth = true;
      hasSound = true;
      # brau1589 is an ASUS host (confirmed 2026-12-21); the asusd module
      # is gated on this flag (it used to run on every host — code review
      # P1.7). Keep it off elsewhere.
      asus.enable = true;
    };
  };
}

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
      # brau1589 is the ASUS machine the (previously ungated) asusd module
      # was written for — verify and remove if wrong (code review P1.7).
      asus.enable = true;
    };
  };
}

{ config, ... }: {
  # While PipeWire is an objectively superior sound server to PulseAudio
  # the system should fall back to PulseAudio if (and only if) the system
  # advertises sound support, but PipeWire is disabled. The bare
  # `!pipewire.enable` also enabled PulseAudio on soundless hosts (headless
  # servers run without PipeWire, so the negation was true there) — gate on
  # sound support explicitly (code review P1.7).
  services.pulseaudio.enable =
    config.custom.system.sound.enable
    && config.custom.device.hasSound
    && !config.services.pipewire.enable;
}

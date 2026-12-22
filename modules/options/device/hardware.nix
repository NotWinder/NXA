# credit to raf (https://github.com/NotAShelf) (both comments and the code):
{ config
, lib
, ...
}:
let
  inherit (lib.options) mkOption mkEnableOption;
  inherit (lib.types) nullOr listOf enum str;
in
{
  options.custom.device = {
    type = mkOption {
      # nullOr so the "missing device type" assertion below can actually fire:
      # the old default "" was not in the enum and the assertion checked
      # `!= null`, so it never triggered (code review P1.11).
      type = nullOr (enum [ "laptop" "desktop" "server" "hybrid" "lite" "vm" ]);
      default = null;
      description = ''
        The type/purpose of the device that will be used within the rest of the configuration.
          - laptop: portable devices with batter optimizations
          - desktop: stationary devices configured for maximum performance
          - server: server and infrastructure
          - hybrid: provide both desktop and server functionality
          - lite: a lite device, such as a raspberry pi
          - vm: a virtual machine
      '';
    };
    # the type of cpu your system has - vm and regular cpus currently do not differ
    # as I do not work with vms, but they have been added for forward-compatibility.
    # A single value: devices with CPUs from more than one vendor aren't modelled.
    cpu = {
      type = mkOption {
        type = nullOr (enum [ "pi" "intel" "vm-intel" "amd" "vm-amd" ]);
        default = null;
        description = ''
          The manifaturer/type of the primary system CPU.

          Determines which ucode services will be enabled
          and provides additional kernel packages based on
          the type passed. In case of some vendors, this
          option may also enable additional daemons to
          assist with device health or safety.
        '';
      };

      amd = {
        pstate.enable = mkEnableOption "AMD P-State Driver";
        zenpower = {
          enable = mkEnableOption "AMD Zenpower Driver";
          args = mkOption {
            type = str;
            default = "-p 0 -v 3C -f A0"; # Pstate 0, 1.175 voltage, 4000 clock speed
            description = ''
              The percentage of the maximum clock speed that the CPU will be limited to.

              This is useful for reducing power consumption and heat generation on laptops
              and desktops
            '';
          };
        };
      };
    };

    ## winder
    # i have added individual options for each of the main line gpu options
    # for the use case that there would be 2 gpu's in the system(sure the gpu.type
    # can be a list instead of an enum but i like using boolians more)
    gpu = {
      type = mkOption {
        type = nullOr (enum [ "pi" "amd" "intel" "nvidia" "hybrid-nv" "hybrid-amd" "hybrid-intel" ]);
        default = null;
        description = ''
          The manifaturer/type of the primary system GPU. Allows the correct GPU
          drivers to be loaded, potentially optimizing video output performance
        '';
      };

      nvidia = {
        isHybrid = mkEnableOption "Indicates if the system is a hybrid GPU setup (e.g., NVIDIA + AMD)";
        nvidiaOpen = mkEnableOption "Use the open NVIDIA kernel module instead of the proprietary one";
      };
    };

    monitors = mkOption {
      type = listOf str;
      default = [ ];
      description = ''
        A list of monitors connected to the system.

        This does not affect any drivers and such, it is only necessary for
        declaring things like monitors in window manager configurations.
        It is not necessary to declare this, but wallpaper and workspace
        configurations will be affected by the monitors list

        ::: {.tip}
          Monitors should be listed from left to right in the order they are placed
          assuming the leftmost (first element) is the primary one. This is not a
          solution to the possibility of a monitor being placed above or below another
          but it currently works.
        :::
      '';
    };

    asus = {
      # ASUS ROG daemon (asusd): only enable on actual ASUS hardware; the
      # module is gated on this (it used to run on every host).
      enable = mkEnableOption "the ASUS ROG daemon (asusd)";
    };
  };

  config.assertions = [
    {
      assertion = config.custom.device.type != null;
      message = ''
        ${config.custom.meta.hostname} is missing a device type. Please define it
        in the appropriate host configuration!
      '';
    }
  ];
}

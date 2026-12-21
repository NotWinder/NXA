{ config
, lib
, pkgs
, ...
}:
let
  inherit (lib) literalExpression mkEnableOption mkOption types;

  cfg = config.custom.system.boot;
in
{
  # pre-boot and bootloader configurations
  options.custom.system.boot = {
    enableKernelTweaks = mkEnableOption "security and performance related kernel parameters" // { default = true; };
    isUEFI = mkEnableOption "Whether or not the system supports uefi boot";
    tmpOnTmpfs =
      mkEnableOption ''
        `/tmp` living on tmpfs. false means it will be cleared manually on each reboot

        This option defaults to `true` if the host provides patches to the kernel package in
        `boot.kernelPatches`
      ''
      // { default = config.boot.kernelPatches == [ ]; };

    initrd = {
      enableTweaks = mkEnableOption "quality of life tweaks for the initrd stage" // { default = true; };
      optimizeCompressor = mkEnableOption ''
        initrd compression algorithm optimizations for size.

        Enabling this option will force initrd to use zstd (default) with
        level 19 and -T0 (STDIN). This will reduce the initrd size greatly
        at the cost of compression speed.

        Not recommended for low-end hardware.
      '';
    };

    kernel = mkOption {
      type = with types; nullOr raw;
      default = pkgs.linuxPackages;
      example = literalExpression "pkgs.linuxPackages_latest";
      description = "The kernel to use for the system.";
    };

    extraModprobeConfig = mkOption {
      type = types.str;
      default = ''options hid_apple fnmode=1'';
      description = "Extra modprobe config that will be passed to system modprobe config.";
    };

    extraKernelParams = mkOption {
      type = with types; listOf str;
      default = [ ];
      description = "Extra kernel parameters to be added to the kernel command line.";
    };

    extraModulePackages = mkOption {
      type = with types; listOf package;
      default = [ ];
      example = literalExpression ''with config.boot.kernelPackages; [acpi_call]'';
      description = "Extra kernel modules to be loaded.";
    };

    loader = mkOption {
      type = types.enum [ "none" "grub" ];
      default = "none";
      description = "The bootloader that should be used for the device.";
    };

    grub = {
      device = mkOption {
        type = with types; nullOr str;
        default = "nodev";
        description = "The device to install the bootloader to.";
      };
    };
  };

  config = {
    assertions = [
      {
        assertion = cfg.kernel != null;
        message = ''
          Your system does not specify a kernel package. This is intended behaviour
          and is to avoid specifying default kernels that are not compatible with
          active hardware.

          To supress this error, you must set `config.custom.system.boot.kernel`
          to a valid kernel package.
        '';
      }
    ];
  };
}

{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    mdadm
    dmraid
    btrfs-progs
    btrfs-snap
    btrfs-list
    btrfs-heatmap
    btrfs-assistant
  ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      systemd-boot.memtest86.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernel.sysctl = {
      # Lowered from 90: less eager swapping during gameplay/background load.
      # Doesn't affect the hibernate/resume setup, only swap pressure behavior.
      "vm.swappiness" = 25;
    };
  };

  hardware = {
    enableRedistributableFirmware = true;
    ksm.enable = true;
    cpu = {
      amd.updateMicrocode = true;
      intel.updateMicrocode = true;
    };
  };

  services.fwupd = {
    enable = true;
  };
}

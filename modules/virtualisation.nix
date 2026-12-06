{ pkgs, ... }:
{
  virtualisation = {
    libvirtd.enable = true;
  };

  users.extraUsers.bag.extraGroups = [ "libvirtd" "docker" ];

  environment.systemPackages = with pkgs; [
    virt-viewer
    virt-manager
    #vagrant
    bridge-utils
    spice-vdagent
  ];

  services.nfs.server.enable = true;

  # for vagrant nfs
  networking.firewall.extraCommands = ''
    ip46tables -I INPUT 1 -i vboxnet+ -p tcp -m tcp --dport 2049 -j ACCEPT
    ip46tables -I INPUT 1 -i vboxbr+ -p tcp -m tcp --dport 2049 -j ACCEPT
  '';

  networking.firewall.checkReversePath = false;
  networking.firewall.trustedInterfaces = [ "virbr0" ];

  virtualisation = {
    docker = {
      enable = true;
      enableOnBoot = false;
      storageDriver = "btrfs";
      daemon.settings = {
        "default-address-pools" = [
          {
            "base" = "10.200.0.0/16";
            "size" = 24;
          }
        ];
      };
    };

    containerd = {
      enable = true;
    };

    waydroid.enable = true;
  };
}

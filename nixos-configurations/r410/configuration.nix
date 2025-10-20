{
  config,
  lib,
  modulesPath,
  pkgs,
  sources,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    "${sources.disko}/module.nix"
    ./disk-config.nix
    {
      disko.devices.disk = {
        usb0.device = "/dev/disk/by-id/usb-SanDisk_Cruzer_Blade_4C530001301224110572-0:0";
        hdd0.device = "/dev/disk/by-id/ata-ST3500514NS_9WJ09TTQ";
        hdd1.device = "/dev/disk/by-id/ata-ST3500514NS_9WJ0DWNK";
      };
    }
  ];
  config = lib.mkMerge [
    {
      networking = {
        hostId = "453dc72f";
        hostName = "r410";
      };
      system.stateVersion = "25.05";
      boot.initrd.systemd.enable = true;
      services.fwupd.enable = true;
      console.earlySetup = true;
      i18n.supportedLocales = [
        "en_US.UTF-8/UTF-8"
        "de_DE.UTF-8/UTF-8"
      ];
      time.timeZone = "Europe/Berlin";
      nix.extraOptions = "experimental-features = nix-command flakes";
      programs = {
        bash.completion.enable = true;
        ssh.startAgent = true;
      };
      security = {
        pam.sshAgentAuth.enable = true;
        sudo.enable = true;
      };
      services = {
        acpid.enable = true;
        dbus.enable = true;
        logrotate.enable = true;
      };
      boot.loader.grub = {
        efiInstallAsRemovable = true;
        efiSupport = true;
      };
      hardware.enableRedistributableFirmware = true;
      users.users.root.password = "nixos";
      nix = {
        nixPath = [ "nixpkgs=${pkgs.path}" ];
        channel.enable = false;
      };
      environment.systemPackages = with pkgs; [ btop ];
    }
  ];
}

{
  config,
  lib,
  pkgs,
  sources,
  ...
}:
{
  imports = [
    (import "${sources.mobile-nixos}/lib/configuration.nix" {
      device = "lenovo-krane";
    })
    (import "${sources.nixos-facter-modules}/modules/nixos/facter.nix")
  ];
  facter.reportPath = ./facter.json;
  system.stateVersion = "25.11";
  nixpkgs = {
    hostPlatform.system = "aarch64-linux";
    buildPlatform.system = "aarch64-linux";
  };
  networking.hostName = "duet";
  services.cage = {
    enable = true;
    program = pkgs.writeScript "cage" ''
      ${lib.getExe pkgs.wlr-randr} --output DSI-1 --transform 90
      ${lib.getExe pkgs.firefox} -kiosk http://192.168.178.177:8123
    '';
  };
  users.users.${config.services.cage.user} = {
    group = "${config.services.cage.user}";
    isNormalUser = true;
  };
  users.groups.${config.services.cage.user} = { };
  hardware.bluetooth.enable = true;
  systemd.services."autovt@tty1".enable = false;
  hardware.enableAllFirmware = true;
  nixpkgs.config.allowUnfree = true;
  services.udev.extraRules = ''
    ENV{LIBINPUT_CALIBRATION_MATRIX}="0 -1 1 1 0 0"
  '';
  nix = {
    channel.enable = false;
    nixPath = [ "nixpkgs=${pkgs.path}" ];
  };
}

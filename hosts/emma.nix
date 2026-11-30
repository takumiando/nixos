{ pkgs, ... }:

{
  imports =
    [
      ./hardware/emma.nix
      ../modules/common.nix
      ../modules/keyboard.nix
      ../modules/zooey.nix
      ../modules/swapfile.nix
      ../modules/numworks.nix
    ];

  networking.hostName = "emma";

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  environment.systemPackages = with pkgs; [
    prusa-slicer
  ];
}

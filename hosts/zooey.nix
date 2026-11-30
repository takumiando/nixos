{ ... }:

{
  imports =
    [
      ./hardware/zooey.nix
      ../modules/common.nix
      ../modules/keyboard.nix
      ../modules/sway.nix
    ];

  networking.hostName = "zooey";

  # Enable fingerprint reader
  services.fprintd.enable = true;
}

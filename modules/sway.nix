{ config, pkgs, ... }:

{
  imports = [ ./desktop.nix ];

  home-manager.users.takumi.imports = [ ../home/sway.nix ];

  environment.systemPackages = with pkgs; [
    swaybg
    swaynotificationcenter
    swayosd
    waybar
    rio
    rofi
    waypaper
    yq-go
    xwayland-satellite
    brightnessctl
    pavucontrol
    playerctl
    grim
    slurp
    hyprpicker
    hyprlock
    nwg-displays
    mate-polkit
    wifitui
  ];

  programs.sway = {
    enable = true;
    package = pkgs.swayfx;
    wrapperFeatures.gtk = true;
  };

  services.blueman.enable = true;

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        user = "greeter";
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd ${config.programs.sway.package}/bin/sway";
      };
    };
  };

  security.pam.services.greetd.enableGnomeKeyring = true;
}

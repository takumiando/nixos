{ pkgs, ... }:

let
  swaySession = {
    PartOf = [ "sway-session.target" ];
    After = [ "graphical-session-pre.target" ];
  };
  wantedBySway = [ "sway-session.target" ];

  # Hyprlock has no ready-fd. Wait for the compositor to acknowledge the lock
  # before letting swayidle's synchronous before-sleep command return.
  startHyprlock = pkgs.writeShellScript "start-hyprlock" ''
    set -o pipefail
    ${pkgs.coreutils}/bin/stdbuf -oL -eL ${pkgs.hyprlock}/bin/hyprlock --grace 0 --no-fade-in 2>&1 |
      while IFS= read -r line; do
        printf '%s\n' "$line"
        case "$line" in
          *"onLockLocked called"*) ${pkgs.systemd}/bin/systemd-notify --ready ;;
        esac
      done
  '';
in
{
  systemd.user.services = {
    hyprlock = {
      Unit = swaySession // { Description = "Hyprlock session lock"; };
      Service = {
        Type = "notify";
        NotifyAccess = "all";
        ExecStart = startHyprlock;
        TimeoutStartSec = 4;
      };
    };

    mate-polkit = {
      Unit = swaySession // { Description = "MATE Polkit authentication agent"; };
      Service = {
        ExecStart = "${pkgs.mate-polkit}/libexec/polkit-mate-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = wantedBySway;
    };

    swayidle = {
      Unit = swaySession // { Description = "Sway idle locking and display power management"; };
      Service = {
        # Sway handles the lid; suppress logind's duplicate action for this session.
        ExecStart = ''${pkgs.systemd}/bin/systemd-inhibit --what=handle-lid-switch --mode=block --who=swayidle "--why=Sway handles lid close" ${pkgs.swayidle}/bin/swayidle -w'';
        Restart = "on-failure";
        RestartSec = 1;
      };
      Install.WantedBy = wantedBySway;
    };

    swayosd = {
      Unit = swaySession // { Description = "SwayOSD on-screen display"; };
      Service = {
        Type = "dbus";
        BusName = "org.erikreider.swayosd-server";
        ExecStart = "${pkgs.swayosd}/bin/swayosd-server";
        Restart = "on-failure";
        RestartSec = 1;
      };
      Install.WantedBy = wantedBySway;
    };
  };
}

# Quickshell

## Lock screen

Use **Lock** in the Control Center, or **Super + Ctrl + L** in Hyprland.
You can also launch it directly:

```sh
qs --no-duplicate -p ~/.config/quickshell/Lock.qml
```

The lock runs separately from the bar and covers every monitor using Wayland's
session-lock protocol. Enter your current user's password and press Enter or the
lock button to unlock. Escape clears the input. The card shows the active MPRIS
player and a play/pause control, plus Sleep, Reboot, and Shut down buttons.
The background fills each screen with a blurred, dimmed `~/wallpaper.jpg`,
falling back to black while loading or if the image is missing or unreadable.

The Home Manager Hyprland module enables `hypridle` for the graphical session.
Before system suspend (including lid-close suspend and the Control Center's
Sleep button), it requests this lock and delays sleep until Hyprland reports the
session locked, subject to logind's sleep-inhibitor timeout. It also handles
`loginctl lock-session`. No idle lock or automatic suspend timeout is configured.
Apply the NixOS configuration and log in again to activate the service, or start
it in the current graphical session after rebuilding:

```sh
systemctl --user start hypridle.service
```

Authentication uses the `swaylock` PAM policy in `/etc/pam.d/swaylock`, selected
by `Config.lockPamService`. The NixOS desktop module declares this policy; on
other systems, install your distribution's swaylock PAM configuration before
locking. Passwords are passed directly to PAM and never to a shell command.

To inspect the UI in a regular window without locking or enabling authentication
and power actions:

```sh
QS_LOCK_PREVIEW=1 qs -p ~/.config/quickshell/Lock.qml
```

Close the preview window to exit. Like other Wayland session lockers, a crashed
lock process leaves the session locked; recovery then requires switching to a
TTY and restarting the session.

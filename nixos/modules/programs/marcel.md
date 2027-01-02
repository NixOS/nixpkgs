# Marcel {#module-programs-marcel}

Marcel is a graphical file manager with a persistent preview pane.
Set `programs.marcel.enable = true` to install it with the desktop defaults you already use.

`programs.marcel.defaultDirectoryHandler` makes Marcel the default for opening folders.
`programs.marcel.fileManager1` lets Marcel answer D-Bus requests such as “Show in Folder”.
A per-user D-Bus service registration can take precedence over the system service.

`programs.marcel.fileChooserPortal` registers Marcel as a backend for the XDG file chooser.
Set the FileChooser preference in the portal configuration your desktop uses, alongside the preferences for its other portals.
For example, a Hyprland setup that uses GTK for general portals and Hyprland for screen sharing can use the following configuration.

```nix
{
  programs.marcel = {
    enable = true;
    defaultDirectoryHandler = true;
    fileManager1 = true;
    fileChooserPortal = true;
  };

  xdg.portal.config.hyprland = {
    default = [ "gtk" ];
    "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
    "org.freedesktop.impl.portal.FileChooser" = [ "marcel" ];
  };
}
```

Applications that use the XDG file chooser will open Marcel's file picker.
Firefox uses the portal picker when `widget.use-xdg-desktop-portal.file-picker` is `1`.

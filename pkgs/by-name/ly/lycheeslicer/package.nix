{
  appimageTools,
  fetchurl,
  makeDesktopItem,
  lib,
  libxshmfence,
  wayland,
  wayland-protocols,
}:
let
  pname = "lycheeslicer";
  version = "8.0.7";

  src = fetchurl {
    url = "https://mango-lychee.nyc3.cdn.digitaloceanspaces.com/LycheeSlicer-${version}-linux-x86_64.GLIBC-235.AppImage";
    hash = "sha256-RiaP0u6oKTz5BVlEAVKdUbiKjnQ/Fzf9xmxqHQHfl6o=";
  };

  desktopItem = makeDesktopItem {
    name = "Lychee Slicer";
    genericName = "Resin Slicer";
    comment = "All-in-one 3D slicer for Resin and Filament";
    desktopName = "LycheeSlicer";
    noDisplay = false;
    exec = "lycheeslicer %U";
    terminal = false;
    mimeTypes = [
      "model/stl"
      "x-scheme-handler/lycheeslicer"
    ];
    categories = [ "Graphics" ];
    keywords = [
      "STL"
      "Slicer"
      "Printing"
    ];
  };

in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm444 -t $out/share/applications ${desktopItem}/share/applications/*
  '';

  extraBwrapArgs = [
    "--tmpfs /var/lib"
    "--dir /var/lib/dbus"
    "--ro-bind /etc/machine-id /var/lib/dbus/machine-id"
  ];

  extraPkgs = _: [
    libxshmfence
    wayland
    wayland-protocols
  ];

  meta = {
    description = "All-in-one 3D slicer for resin and FDM printers";
    homepage = "https://lychee.mango3d.io/";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      tarinaky
      ZachDavies
      racci
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "lycheeslicer";
  };
}

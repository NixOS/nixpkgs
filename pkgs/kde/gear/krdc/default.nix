{
  mkKdeDerivation,
  pkg-config,
  shared-mime-info,
  qtwayland,
  kscreen,
  libssh,
  libvncserver,
  freerdp,
  fuse3,
  spice-glib,
  spice-protocol,
}:
mkKdeDerivation {
  pname = "krdc";

  extraNativeBuildInputs = [
    pkg-config
    shared-mime-info
  ];

  extraBuildInputs = [
    qtwayland

    kscreen

    libssh
    libvncserver
    freerdp
    fuse3
    spice-glib
    spice-protocol
  ];

  meta.mainProgram = "krdc";
}

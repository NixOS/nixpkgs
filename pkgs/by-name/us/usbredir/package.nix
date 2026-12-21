{
  lib,
  stdenv,
  fetchFromGitLab,
  pkg-config,
  meson,
  ninja,
  glib,
  libusb1,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "usbredir";
  version = "0.15.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "spice";
    repo = "usbredir";
    tag = "usbredir-${finalAttrs.version}";
    hash = "sha256-a+RaJO70jxsrVwSG+PzDg2luvBHqBdNdRdLOGhdhjzY=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    glib
  ];

  propagatedBuildInputs = [
    libusb1
  ];

  mesonFlags = [
    (lib.mesonEnable "git_werror" false)
    (lib.mesonEnable "tools" true)
    (lib.mesonEnable "fuzzing" false)
  ];

  outputs = [
    "out"
    "dev"
  ];

  meta = {
    description = "USB traffic redirection protocol";
    mainProgram = "usbredirect";
    homepage = "https://www.spice-space.org/usbredir.html";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.unix;
    teams = [ lib.teams.freedesktop ];
  };
})

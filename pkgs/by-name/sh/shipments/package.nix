{
  desktop-file-utils,
  fetchFromSourcehut,
  gobject-introspection,
  gtk3,
  lib,
  libhandy,
  meson,
  ninja,
  pkg-config,
  python3,
  stdenv,
  wrapGAppsHook3,
}:

let
  pythonEnv = python3.withPackages (
    ps: with ps; [
      pygobject3
      requests
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "shipments";
  version = "0.3.0";

  src = fetchFromSourcehut {
    owner = "~martijnbraam";
    repo = "shipments";
    rev = finalAttrs.version;
    hash = "sha256-8wX1s5mPCdMINIQP4m5q5StKqxY6CGBBxIxyQAvU7Pc=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    desktop-file-utils
    meson
    ninja
    pkg-config
    pythonEnv # Shebang of shipments from python.find_installation
    wrapGAppsHook3
    gobject-introspection
  ];

  buildInputs = [
    gtk3
    libhandy
    pythonEnv
  ];

  meta = {
    description = "Postal package tracking application";
    mainProgram = "shipments";
    homepage = "https://sr.ht/~martijnbraam/shipments/";
    changelog = "https://git.sr.ht/~martijnbraam/shipments/refs/${finalAttrs.version}";
    license = lib.licenses.lgpl3;
    maintainers = with lib.maintainers; [ michaelgrahamevans ];
  };
})

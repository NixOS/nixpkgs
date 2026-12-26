{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  zlib,
  libgcc,
  libGL,
  fontconfig,
  freetype,
  wayland,
  alsa-lib,
  libx11,
  libxext,
  libxrender,
  libxtst,
  libxi,
  glib,
  libxkbcommon,
  dbus,
}:

let
  version = "15.15";
  fullVersion = if lib.length (lib.splitVersion version) == 2 then "${version}.0" else version;
in
stdenv.mkDerivation {
  pname = "tasks-org";
  inherit version;

  src = fetchurl {
    url = "https://github.com/tasks/tasks/releases/download/${version}/tasks-org-${fullVersion}-linux-amd64.tar.gz";
    hash = "sha256-tVYGJycaDd1M5ytVUSkWnSbWCiUCM6bc3h4PnukNQck=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    zlib
    libgcc
    stdenv.cc.cc.lib
    libGL
    fontconfig
    freetype
    wayland
    alsa-lib
    libx11
    libxext
    libxrender
    libxtst
    libxi
    glib
    libxkbcommon
  ];

  sourceRoot = "tasks-org-${fullVersion}";

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib $out/share

    cp bin/tasks-org $out/bin/
    cp -r lib/* $out/lib/
    cp -r share/* $out/share/

    # Fix hardcoded path in desktop entry
    substituteInPlace $out/share/applications/org.tasks.desktop \
      --replace-fail "/usr/lib/tasksorg-llc/tasks-org/bin/tasks-org" "$out/bin/tasks-org"

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/tasks-org \
      --prefix LD_LIBRARY_PATH : "$out/lib/runtime/lib:$out/lib/runtime/lib/server:${lib.makeLibraryPath [ dbus ]}"
  '';

  meta = {
    description = "Tasks.org - Astrid Tasks successor, task management app";
    homepage = "https://tasks.org";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = [ lib.maintainers.repparw ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "tasks-org";
  };
}

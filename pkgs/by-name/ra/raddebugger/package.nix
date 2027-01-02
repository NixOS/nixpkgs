{
  lib,
  stdenv,
  fetchFromGitHub,
  bash,
  freetype,
  libx11,
  libxext,
  libxfixes,
  libxrandr,
  libGL,
  makeWrapper,
  libllvm,
  zenity,
  makeDesktopItem,
  copyDesktopItems,
  nix-update-script,
  raddebugger,
  gccStdenv,
  clangStdenv,
}:

let
  compiler = stdenv.cc.cc.pname;
in
assert compiler == "gcc" || compiler == "clang";

stdenv.mkDerivation (finalAttrs: {
  pname = "raddebugger";
  version = "0.9.30-alpha";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "EpicGames";
    repo = "raddebugger";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uC3PjxgEe/XrVn73+q2SOQElQ+C6i62ybBXhyegfjlc=";
  };

  nativeBuildInputs = [
    bash
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [
    freetype
    libx11
    libxext
    libxfixes
    libxrandr
    libGL
  ];

  postPatch = ''
    patchShebangs build.sh
  '';

  buildPhase = ''
    runHook preBuild

    ./build.sh '${compiler}' release \
      raddbg raddbg_non_graphical raddbg_server radlink radbin \
      ${if finalAttrs.doCheck then "torture" else ""}

    runHook postBuild
  '';

  doCheck = false; # fails on my machine

  checkPhase = ''
    runHook preCheck

    ./build/torture '*'

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 -t "$out/bin" \
      build/{raddbg,raddbg_non_graphical,raddbg_server,radlink,radbin}
    install -Dm644 data/logo.png "$out/share/icons/hicolor/256x256/raddbg.png"

    runHook postInstall
  '';

  postFixup = ''
    for prog in "$out/bin/"*; do
      wrapProgram "$prog" \
        --prefix PATH : "${
          lib.makeBinPath [
            zenity
            libllvm
          ]
        }"
    done
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "raddbg";
      desktopName = "RAD Debugger";
      genericName = "Debugger";
      comment = "Graphical debugger";
      icon = "raddbg";
      exec = "raddbg %U";
      terminal = false;
      categories = [
        "Development"
        "Debugger"
      ];
      startupNotify = true;
      startupWMClass = "RADDBG";
    })
  ];

  passthru = {
    tests = {
      raddebugger-gcc = raddebugger.override { stdenv = gccStdenv; };
      raddebugger-clang = raddebugger.override { stdenv = clangStdenv; };
    };
    updateScript = nix-update-script { extraArgs = [ "--version=unstable" ]; };
  };

  meta = {
    homepage = "https://github.com/EpicGames/raddebugger";
    description = "A native, user-mode, multi-process, graphical debugger.";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    maintainers = with lib.maintainers; [ mithicspirit ];
    mainProgram = "raddbg";
  };
})

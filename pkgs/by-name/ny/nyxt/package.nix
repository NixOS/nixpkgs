{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  cef-binary,
  cmake,
  pkg-config,
  sbcl,
  wayland-scanner,
  wrapGAppsHook3,
  enchant,
  gsettings-desktop-schemas,
  libffi,
  libfixposix,
  libghostty-vt,
  libGL,
  libx11,
  libxcb,
  libxext,
  openssl,
  sqlite,
  wayland,
  xdg-user-dirs,
  xdg-utils,
  testers,
  nixosTests,
}:

let
  version = "5.4.0";

  src = fetchFromGitHub {
    owner = "atlas-engineer";
    repo = "nyxt";
    tag = version;
    hash = "sha256-3ig6vgY46/NXK02mkVQjMDiR1zYL80JNnPg0DT4MDuQ=";
  };

  # Fetch dependencies with upstream ocicl packages instead of manual
  # generations.
  # Remove this when we have something like ocicl2nix.
  ocicl = fetchurl {
    url = "https://github.com/atlas-engineer/nyxt/releases/download/${version}/nyxt-${version}-ocicl.tar.gz";
    hash = "sha256-xUdZ9kVXHItFMCb9CL6aH0RKlNfQ8O44Lm1peyDZBYI=";
  };

  # CFFI loads these by soname both when building and when starting the SBCL image.
  libraryPath = lib.makeLibraryPath [
    enchant
    libffi
    libfixposix
    openssl
    sqlite
  ];
  binPath = lib.makeBinPath [
    xdg-user-dirs
    xdg-utils
  ];

  # Nyxt needs Atlas Engineer's CEF patches, including CaptureDocumentPreview.
  cef = cef-binary.overrideAttrs (
    finalAttrs: _: {
      version = "150.0.22";
      gitRevision = "c1a097e";
      chromiumVersion = "150.0.7871.256";
      src =
        let
          release = "${finalAttrs.version}%2Bg${finalAttrs.gitRevision}%2Bchromium-${finalAttrs.chromiumVersion}";
        in
        fetchurl {
          url = "https://github.com/atlas-engineer/cef/releases/download/${release}/cef_binary_${release}_linux64_minimal.tar.bz2";
          hash = "sha256-sK/HUMkh9GnR0dzgRR52LYDnDqPugOMhymZma/TOFm8=";
        };
      postInstall = ''
        patchelf --add-rpath ${
          lib.makeLibraryPath [
            libGL
            libx11
            libxcb
            libxext
          ]
        } "$out/Release/libGLESv2.so"
      '';
    }
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "nyxt";
  inherit version;

  srcs = [
    src
    ocicl
  ];
  sourceRoot = src.name;

  nativeBuildInputs = [
    cmake
    pkg-config
    sbcl
    wayland-scanner
    wrapGAppsHook3
  ];

  buildInputs = [
    # CEF loads GTK3 dynamically.
    gsettings-desktop-schemas
    libffi
    libfixposix
    # cl-clipboard needs these.
    libx11
    wayland
  ];

  dontUseCmakeConfigure = true;
  # Stripping the executable would destroy the embedded SBCL image.
  dontStrip = true;

  postUnpack = ''
    mv ocicl "$sourceRoot/"
  '';

  postPatch = ''
    # Use the local ASDF registry instead of loading the OCICL runtime.
    sed -i '/OCICL_RUNTIME/d; /ocicl-runtime:/d' makefile

    # Keep CFFI's search path local to SBCL and collect garbage before saving the image.
    substituteInPlace makefile \
      --replace-fail '$(LISP) $(LISP_FLAGS)' 'LD_LIBRARY_PATH=${libraryPath} $(LISP) $(LISP_FLAGS)' \
      --replace-fail '(nyxt:prepare-relocatable-libraries)' '(progn (nyxt:prepare-relocatable-libraries) (sb-ext:gc :full t))'

    # The development defaults point into the build tree and disable sandboxing.
    substituteInPlace ocicl/cl-cef-*/source/lisp/core.lisp \
      --replace-fail '(asdf:system-relative-pathname :cl-cef "build/cl-cef-helper")' "#p\"$out/lib/nyxt/cl-cef-helper\"" \
      --replace-fail '(asdf:system-relative-pathname :cl-cef "build/")' '#p"${cef}/Resources/"' \
      --replace-fail $'(no-sandbox-p\n    t' $'(no-sandbox-p\n    nil'
  '';

  makeFlags = [
    "CEF_ROOT=${cef}"
    "OCICL=true"
  ];
  buildFlags = [ "nyxt" ];

  preBuild = ''
    export HOME="$TMPDIR"
    export CMAKE_BUILD_PARALLEL_LEVEL="$NIX_BUILD_CORES"
    # Upstream's 32 GiB heap produces an image too large for the test VM.
    makeFlagsArray+=("SBCL_FLAGS=--dynamic-space-size 3072")

    # The archive contains duplicate systems and an older Nyxt snapshot.
    # Expose only the pinned ASD files, using this checkout for Nyxt and NASDF.
    mkdir systems
    awk -F', ' '$1 != "nyxt" && $1 != "nasdf" { print $3 }' ocicl.csv |
      while read -r path; do
        ln -s "$PWD/ocicl/$path" systems/
      done
    ln -s "$PWD/nyxt.asd" "$PWD/libraries/nasdf/nasdf.asd" systems/
    export CL_SOURCE_REGISTRY="$PWD/systems"
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 nyxt "$out/bin/nyxt"
    install -Dm755 -t "$out/lib/nyxt" ocicl/cl-cef-*/build/{libcl-cef.so,cl-cef-helper} ocicl/cl-clipboard-*/libcl-clipboard.so
    # Chromium also looks up ICU data relative to libcef.so.
    ln -s ${cef}/{Release,Resources}/* "$out/lib/nyxt/"
    install -Dm644 assets/nyxt.desktop -t "$out/share/applications"
    install -Dm644 assets/nyxt.metainfo.xml -t "$out/share/metainfo"
    install -Dm644 assets/glyphs/nyxt.svg "$out/share/icons/hicolor/scalable/apps/nyxt.svg"
    for icon in assets/icons/nyxt_*.png; do
      size=''${icon##*_}
      install -Dm644 "$icon" "$out/share/icons/hicolor/''${size%.png}/apps/nyxt.png"
    done
    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --set CL_CEF_LIBRARY "$out/lib/nyxt/libcl-cef.so"
      --set CL_CLIPBOARD_LIBRARY "$out/lib/nyxt/libcl-clipboard.so"
      --set LIBGHOSTTY_VT "${libghostty-vt}/lib/libghostty-vt.so.1"
      --prefix LD_LIBRARY_PATH : "${libraryPath}"
      --prefix PATH : "${binPath}"
    )
  '';

  passthru.tests = {
    version = testers.testVersion { package = finalAttrs.finalPackage; };
    inherit (nixosTests) nyxt;
  };

  meta = {
    description = "Extensible web browser written in Common Lisp";
    mainProgram = "nyxt";
    homepage = "https://nyxt-browser.com/";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      lewo
      dariof4
    ];
    platforms = [ "x86_64-linux" ];
  };
})

{
  lib,
  _7zz,
  alsa-lib,
  systemdLibs,
  wrapGAppsHook4,
  autoPatchelfHook,
  blas,
  dpkg,
  fetchurl,
  gtk3,
  libglvnd,
  libxkbcommon,
  makeShellWrapper,
  libgbm,
  musl,
  nss,
  patchelf,
  openssl,
  stdenv,
  unixodbc,
  libxdamage,
  libxcomposite,
  libx11,
  libxkbfile,
  libsecret,
  webkitgtk_4_1,
  libxtst,
  libei,
  libjpeg8,
  pipewire,
}:
let
  pname = "positron-bin";
  version = "2026.12.0-353";
in
stdenv.mkDerivation {
  dontFixup = stdenv.hostPlatform.isDarwin;
  inherit version pname;

  src =
    if stdenv.hostPlatform.isDarwin then
      fetchurl {
        url = "https://cdn.posit.co/positron/releases/mac/arm64/Positron-${version}-arm64.dmg";
        hash = "sha256-2+jj7vPK8BdaznPTsNc7TXo7IiZlbtZk7DAEJ/aubyI=";
      }
    else if stdenv.hostPlatform.system == "aarch64-linux" then
      fetchurl {
        url = "https://cdn.posit.co/positron/releases/deb/arm64/Positron-${version}-arm64.deb";
        hash = "sha256-HzTk3hPRtgZY2LMTfR+9RBSBbja0pvTgDPoEFSwc6XI=";
      }
    else
      fetchurl {
        url = "https://cdn.posit.co/positron/releases/deb/x86_64/Positron-${version}-x64.deb";
        hash = "sha256-al6NgV1V70QKXg4guXKkjVN4/NIqz+zNckthC5fWh4s=";
      };

  buildInputs = [
    makeShellWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    gtk3
    libglvnd
    libxkbcommon
    libgbm
    musl
    nss
    stdenv.cc.cc
    openssl
    libx11
    libxcomposite
    libxdamage
    libxkbfile
    libsecret
    webkitgtk_4_1
    libei
    libjpeg8
    pipewire
    libxtst
    unixodbc
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    blas
    patchelf
  ];

  nativeBuildInputs =
    lib.optionals stdenv.hostPlatform.isLinux [
      autoPatchelfHook
      dpkg
      wrapGAppsHook4
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      _7zz
    ];

  # Don't patch ONNX Runtime providers.
  autoPatchelfIgnoreMissingDeps = lib.optionals stdenv.hostPlatform.isLinux [
    "libcublas.so.12"
    "libcublasLt.so.12"
    "libcudart.so.12"
    "libcudnn.so.9"
    "libcufft.so.11"
    "libcurand.so.10"
    "libnvinfer.so.10"
    "libnvonnxparser.so.10"
  ];

  runtimeDependencies = lib.optionals stdenv.hostPlatform.isLinux [
    (lib.getLib systemdLibs) # Needed to fix the "Zygote could not fork" error.
    (lib.getLib libsecret) # Undeclared `dlopen`, buildInputs can't see it.
  ];

  installPhase =
    if stdenv.hostPlatform.isDarwin then
      ''
        runHook preInstall
        mkdir -p "$out/Applications/Positron.app" "$out/bin"
        cp -r Positron.app/. "$out/Applications/Positron.app"

        # Positron will use the system version of BLAS if we don't provide the nix version.
        makeShellWrapper "$out/Applications/Positron.app/Contents/Resources/app/bin/code" "$out/bin/positron" \
          --prefix DYLD_INSERT_LIBRARIES : "${lib.makeLibraryPath [ blas ]}/libblas.dylib" \
          --add-flags "--disable-updates"

        runHook postInstall
      ''
    else
      ''
        runHook preInstall
        mkdir -p "$out/share"
        cp -r usr/share/pixmaps "$out/share/pixmaps"
        cp -r usr/share/positron "$out/share/positron"

        mkdir -p "$out/share/applications"
        install -m 444 -D usr/share/applications/positron.desktop "$out/share/applications/positron.desktop"
        substituteInPlace "$out/share/applications/positron.desktop" \
          --replace-fail \
          "Icon=co.posit.positron" \
          "Icon=$out/share/pixmaps/co.posit.positron.png" \
          --replace-fail \
          "Exec=/usr/share/positron/positron %F" \
          "Exec=$out/bin/positron %F" \
          --replace-fail \
          "/usr/share/positron/positron --new-window %F" \
          "$out/bin/positron --new-window %F"

        # Fix libGL.so not found errors.
        wrapProgram "$out/share/positron/positron" \
          --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ libglvnd ]}" \
          --append-flags "--disable-updates"


        mkdir -p "$out/bin"
        ln -s "$out/share/positron/bin/positron" "$out/bin/positron"
        runHook postInstall
      '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Positron, a next-generation data science IDE";
    homepage = "https://github.com/posit-dev/positron";
    license = lib.licenses.elastic20;
    maintainers = with lib.maintainers; [
      b-rodrigues
      detroyejr
      hectorgray
    ];
    mainProgram = "positron";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
}

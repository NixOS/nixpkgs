{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  unzip,
  wrapGAppsHook3,
  makeWrapper,
  runtimeShell,
  gtk3,
  libxtst,
  libxscrnsaver,
  libxrender,
  libxrandr,
  libxi,
  libxfixes,
  libxext,
  libxdamage,
  libxcursor,
  libxcomposite,
  libx11,
  libxshmfence,
  libxkbfile,
  glib,
  cairo,
  pango,
  dbus,
  cups,
  at-spi2-atk,
  at-spi2-core,
  atk,
  libdrm,
  gdk-pixbuf,
  nss,
  nspr,
  alsa-lib,
  expat,
  libxkbcommon,
  libgbm,
  vulkan-loader,
  systemdLibs,
  libGL,
  krb5,
  fontconfig,
  freetype,
  libnotify,
  libsecret,
  libuuid,
  libxcb,
  patchelf,
}:

let
  pname = "mongodb-compass";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.53.4";
=======
<<<<<<< HEAD
  version = "1.53.4";
=======
  version = "1.54.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.54.0";
=======
  version = "1.53.4";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  selectSystem =
    attrs:
    attrs.${stdenv.hostPlatform.system} or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  src = fetchurl {
    url = "https://downloads.mongodb.com/compass/${
      selectSystem {
        x86_64-linux = "mongodb-compass_${version}_amd64.deb";
        aarch64-darwin = "mongodb-compass-${version}-darwin-arm64.zip";
      }
    }";
    hash = selectSystem {
<<<<<<< HEAD
<<<<<<< HEAD
      x86_64-linux = "sha256-33jfWjCsN1EodwNrG/J6ny5L9Y3qTxFzBOmuS+YFVS4=";
      aarch64-darwin = "sha256-WeggpBXEPPj/euA4sqP9O0AbDawF4U3QrLCJGjDIBdg=";
=======
<<<<<<< HEAD
      x86_64-linux = "sha256-33jfWjCsN1EodwNrG/J6ny5L9Y3qTxFzBOmuS+YFVS4=";
      aarch64-darwin = "sha256-WeggpBXEPPj/euA4sqP9O0AbDawF4U3QrLCJGjDIBdg=";
=======
      x86_64-linux = "sha256-o063vOyThWTKXTwYLjthhxnavovx8HeOYbt0BFwLWy4=";
      aarch64-darwin = "sha256-IOlpjz55/PwXyg/3XxjoFqjmGWC2qklSBGPUd8dIcZ8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      x86_64-linux = "sha256-o063vOyThWTKXTwYLjthhxnavovx8HeOYbt0BFwLWy4=";
      aarch64-darwin = "sha256-IOlpjz55/PwXyg/3XxjoFqjmGWC2qklSBGPUd8dIcZ8=";
=======
      x86_64-linux = "sha256-33jfWjCsN1EodwNrG/J6ny5L9Y3qTxFzBOmuS+YFVS4=";
      aarch64-darwin = "sha256-WeggpBXEPPj/euA4sqP9O0AbDawF4U3QrLCJGjDIBdg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
  };

  appName = "MongoDB Compass.app";

  rpath = lib.makeLibraryPath [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libGL
    libnotify
    libsecret
    libuuid
    libxcb
    libxkbcommon
    libgbm
    nspr
    nss
    pango
    stdenv.cc.cc
    systemdLibs
    libx11
    libxscrnsaver
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxtst
    libxkbfile
    libxshmfence
    (lib.getLib stdenv.cc.cc)
  ];
in
stdenv.mkDerivation (finalAttrs: {
  inherit pname version src;

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs =
    lib.optionals stdenv.hostPlatform.isLinux [
      dpkg
      wrapGAppsHook3
      patchelf
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [ unzip ];

  dontUnpack = stdenv.hostPlatform.isLinux;
  dontFixup = stdenv.hostPlatform.isDarwin;
  sourceRoot = lib.optionalString stdenv.hostPlatform.isDarwin appName;

  buildCommand = lib.optionalString stdenv.hostPlatform.isLinux ''
    IFS=$'\n'

    # The deb file contains a setuid binary, so 'dpkg -x' doesn't work here
    dpkg --fsys-tarfile $src | tar --extract

    mkdir -p $out
    mv usr/* $out

    rm -rf $out/share/lintian

    # The node_modules are bringing in non-linux files/dependencies
    find $out -name "*.app" -exec rm -rf {} \; || true
    find $out -name "*.dll" -delete
    find $out -name "*.exe" -delete

    # Otherwise it looks "suspicious"
    chmod -R g-w $out

    for file in `find $out -type f -perm /0111 -o -name \*.so\*`; do
      echo "Manipulating file: $file"
      patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" "$file" || true
      patchelf --set-rpath ${rpath}:$out/lib/mongodb-compass "$file" || true
    done

    gappsWrapperArgsHook
    wrapGApp "$out/bin/mongodb-compass"
  '';

  installPhase = ''
    runHook preInstall

    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      # Create directories for the application bundle and the launcher script.
      mkdir -p "$out/Applications/${appName}" "$out/bin"

      # Copy the unzipped app bundle into the Applications folder.
      cp -R . "$out/Applications/${appName}"

      # Create a launcher script that opens the app.
      cat > "$out/bin/${pname}" << EOF
      #!${runtimeShell}
      open -na "$out/Applications/${appName}" --args "\$@"
      EOF
      chmod +x "$out/bin/${pname}"
    ''}

    runHook postInstall
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "GUI for MongoDB";
    homepage = "https://github.com/mongodb-js/compass";
    changelog = "https://github.com/mongodb-js/compass/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.sspl;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "mongodb-compass";
    maintainers = with lib.maintainers; [
      friedow
      iamanaws
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
  };
})

{
  lib,
  stdenvNoCC,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  _7zz,
  zstd,
  alsa-lib,
  curl,
  fontconfig,
  libglvnd,
  libxkbcommon,
  vulkan-loader,
  wayland,
  xdg-utils,
  libxi,
  libxcursor,
  libx11,
  libxcb,
  xz, # liblzma
  zlib,
  makeWrapper,
  waylandSupport ? false,
}:

let
  pname = "warp-terminal";
  versions = lib.importJSON ./versions.json;
  passthru.updateScript = ./update.sh;

  linux_arch = if stdenv.hostPlatform.system == "x86_64-linux" then "x86_64" else "aarch64";

  linux = stdenv.mkDerivation (finalAttrs: {
    inherit pname meta passthru;
    inherit (versions."linux_${linux_arch}") version;
    src = fetchurl {
      inherit (versions."linux_${linux_arch}") hash;
      url = "https://releases.warp.dev/stable/v${finalAttrs.version}/warp-terminal-v${finalAttrs.version}-1-${linux_arch}.pkg.tar.zst";
    };

    sourceRoot = ".";

    postPatch = ''
      substituteInPlace usr/bin/warp-terminal \
        --replace-fail /opt/ $out/opt/
    '';

    nativeBuildInputs = [
      autoPatchelfHook
      zstd
      makeWrapper
    ];

    buildInputs = [
      alsa-lib # libasound.so.2
      curl
      fontconfig
      (lib.getLib stdenv.cc.cc) # libstdc++.so libgcc_s.so
      zlib
      xz
    ];

    runtimeDependencies = [
      libglvnd # for libegl
      libxkbcommon
      stdenv.cc.libc
      vulkan-loader
      xdg-utils
      libx11
      libxcb
      libxcursor
      libxi
    ]
    ++ lib.optionals waylandSupport [ wayland ];

    # Warp cannot update itself inside the Nix store. Pinning every release
    # channel to the packaged version hides the "unable to perform the update" banner.
    channelVersions =
      let
        packaged.version = "v${finalAttrs.version}";
      in
      builtins.toJSON {
        stable = packaged;
        preview = packaged;
        dev = packaged;
      };

    installPhase = ''
      runHook preInstall

      mkdir $out
      cp -r opt usr/* $out

      mkdir -p $out/share/warp-terminal
      echo "$channelVersions" > $out/share/warp-terminal/channel_versions.json

      wrapProgram $out/bin/warp-terminal \
        --set-default WARP_CHANNEL_VERSIONS_PATH $out/share/warp-terminal/channel_versions.json \
        ${lib.optionalString waylandSupport "--set WARP_ENABLE_WAYLAND 1"}

      runHook postInstall
    '';

    postFixup = ''
      # Link missing libfontconfig to fix font discovery
      # https://github.com/warpdotdev/Warp/issues/5793
      patchelf \
        --add-needed libfontconfig.so.1 \
        $out/opt/warpdotdev/warp-terminal/warp
    '';
  });

  darwin = stdenvNoCC.mkDerivation (finalAttrs: {
    inherit pname meta passthru;
    inherit (versions.darwin) version;
    src = fetchurl {
      inherit (versions.darwin) hash;
      url = "https://releases.warp.dev/stable/v${finalAttrs.version}/Warp.dmg";
    };

    sourceRoot = ".";

    # Warp.dmg is APFS formatted, which is unsupported by undmg
    nativeBuildInputs = [ _7zz ];

    # Warp.app ships signed and notarized. Rewriting the shebang of
    # Contents/Resources/bin/oz breaks the code signature seal, so macOS
    # refuses to launch the app. /bin/bash always exists on darwin anyway.
    dontPatchShebangs = true;

    installPhase = ''
      runHook preInstall

      mkdir -p $out/Applications
      cp -r *.app $out/Applications

      runHook postInstall
    '';
  });

  meta = {
    description = "Rust-based terminal";
    homepage = "https://www.warp.dev";
    license = with lib.licenses; [
      mit
      agpl3Only
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [
      _4evy
      johnrtitor
      logger
    ];
    platforms = lib.platforms.darwin ++ [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };

in
if stdenvNoCC.hostPlatform.isDarwin then darwin else linux

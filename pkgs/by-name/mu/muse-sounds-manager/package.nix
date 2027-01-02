{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  fontconfig,
  zlib,
  icu,
  libx11,
  libxext,
  libxi,
  libxrandr,
  libice,
  libsm,
  openssl,
  gnupg,
}:

let
  publicKeys = {
    "55E56E87253268905D61554226EF34113E338109" = fetchurl {
      url = "https://web.archive.org/web/20261221103849if_/https://muse-cdn.com/muse-sounds-manager-signing-key.asc";
      hash = "sha256-qevQ619xMJLkwFoJYitErQx3PImhVqUmA+VSWBHgpXQ=";
    };
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "muse-sounds-manager";
  version = "2.3.3.1011";

  # Permalinks from https://support.musehub.com/en/articles/15070607-changelog
  src = fetchurl (srcFinalAttrs: {
    url = "https://muse-cdn.com/muse-sounds-manager/Muse_Sounds_Manager_x64_${finalAttrs.version}.tar.gz";
    hash = "sha256-6O9FxUtNEpwm6xyEmCtwf2sHlvkcglqHUG9V9WHToYM=";

    nativeBuildInputs = [ gnupg ];
    downloadToTemp = true;

    derivationArgs = {
      signature = fetchurl {
        url = "https://muse-cdn.com/muse-sounds-manager/Muse_Sounds_Manager_x64_${finalAttrs.version}.tar.gz.asc";
        hash = "sha256-4keTohaVfQwn+S4UYWnyaXlT69qooSJnvGOEcw/1fOU=";
      };
    };

    postFetch = ''
      pushd $(mktemp -d)
      export GNUPGHOME=./gnupg
      mkdir -m 700 -p $GNUPGHOME
      gpg --import ${publicKeys."55E56E87253268905D61554226EF34113E338109"}
      gpg --batch --verify ${srcFinalAttrs.signature} $downloadedFile
      popd
      mv $downloadedFile $out
    '';
  });

  nativeBuildInputs = [
    autoPatchelfHook
  ];

  buildInputs = [
    fontconfig
    stdenv.cc.cc
    zlib
  ]
  ++ finalAttrs.runtimeDependencies;

  runtimeDependencies = map lib.getLib [
    icu
    libx11
    libxext
    libxi
    libxrandr
    libice
    libsm
    openssl
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out $out/share/applications $out/share/icons
    cp -p -R bin/ $out/
    cp -p res/*.desktop $out/share/applications
    cp -p -R res/icons $out/share

    runHook postInstall
  '';

  dontStrip = true;

  meta = {
    description = "Manage Muse Sounds (Muse Hub) libraries for MuseScore";
    homepage = "https://musescore.org/";
    license = lib.licenses.unfree;
    mainProgram = "muse-sounds-manager";
    maintainers = with lib.maintainers; [
      sarunint
    ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})

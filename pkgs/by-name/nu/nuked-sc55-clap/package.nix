{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  fetchpatch2,
  nix-update-script,
  pkg-config,
  speexdsp,
  writableTmpDirAsHomeHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nuked-sc55-clap";
  version = "0.12.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "johnnovak";
    repo = "Nuked-SC55-CLAP";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SWGREqAfnq/7KEAbAtE2m8p1QlyqW84szlgkUFmdex4=";
  };

  # fix missing size_t on Darwin
  patches = [
    (fetchpatch2 {
      url = "https://github.com/jcmoyer/Nuked-SC55/commit/326cdb4025a85e8d84fd3aa1f5803d562523b2ec.patch?full_index=1";
      hash = "sha256-B1GxMTtHTh7FkOorWZABgUWXdAgyrg2wQiLxuwcuG24=";
      extraPrefix = "src/nuked-sc55/";
      name = "include-cstddef.patch";
      stripLen = 2;
    })
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ writableTmpDirAsHomeHook ];

  buildInputs = [
    speexdsp
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/clap
    cp -r Nuked-SC55.clap $out/lib/clap/

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLAP plugin of the Nuked SC-55 Roland SC-55 emulator";
    longDescription = ''
      Emulates the Roland SC-55 family of Sound Canvas synthesizers. The
      original ROM files are required and are not included.
    '';
    homepage = "https://github.com/johnnovak/Nuked-SC55-CLAP";
    changelog = "https://github.com/johnnovak/Nuked-SC55-CLAP/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})

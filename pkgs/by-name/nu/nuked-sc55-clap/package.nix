{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nix-update-script,
  pkg-config,
  speexdsp,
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

  # Don't copy the bundle into ~/Library after building on macOS
  postPatch = ''
    sed -i '/add_custom_command(TARGET Nuked-SC55-CLAP POST_BUILD/,/^    )$/d' CMakeLists.txt
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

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

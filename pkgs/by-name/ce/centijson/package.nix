{
  cmake,
  fetchFromGitHub,
  lib,
  nix-update-script,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "centijson";
  version = "0.0.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mity";
    repo = "centijson";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ruyTE/IzpIlRxIWNRntLDUUHeijmhxL00ShIfKctl4k=";
  };

  nativeBuildInputs = [
    cmake
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib
    mkdir -p $out/include
    cp libjson.a $out/lib/
    cp $src/src/*.h $out/include

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/mity/centijson";
    description = "";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ felixsinger ];
    platforms = lib.platforms.unix;
  };
})

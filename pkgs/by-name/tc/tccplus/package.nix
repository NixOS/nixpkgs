{
  lib,
  stdenv,
  darwin,
  fetchFromGitHub,
}:

stdenv.mkDerivation {
  pname = "tccplus";
  version = "0-unstable-2024-09-25";

  src = fetchFromGitHub {
    owner = "jslegendre";
    repo = "tccplus";
    rev = "62ad0a9b389d80d19df68ad2e518e89352c45cda";
    hash = "sha256-YUzSHl0oNdaUz7LNlaPqG7/MUfdJeny9n4Mxbo6pWiI=";
  };

  strictDeps = true;
  __structuredAttrs = true;
  dontConfigure = true;

  nativeBuildInputs = [ darwin.sigtool ];

  buildPhase = ''
    runHook preBuild
    $CC -fobjc-arc -o tccplus.bin tccplus/main.m \
      -framework Foundation -framework CoreServices
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 tccplus.bin "''${outputs[out]}/bin/tccplus"
    runHook postInstall
  '';

  # TCC.framework checks the private entitlement embedded here before allowing
  # changes to permission records.
  postFixup = ''
    codesign --entitlements tccplus/tccplus.entitlements -f -s - "''${outputs[out]}/bin/tccplus"
  '';

  meta = {
    description = "TCC utility with extended capabilities to grant or reset permissions for any macOS app";
    longDescription = ''
      A command-line utility that calls private functions in macOS's
      TCC.framework to grant or reset Transparency, Consent, and Control
      permissions for any application bundle identifier. Changing these
      records requires System Integrity Protection and Apple Mobile File
      Integrity to be disabled.
    '';
    homepage = "https://github.com/jslegendre/tccplus";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.NikoPit ];
    platforms = lib.platforms.darwin;
    mainProgram = "tccplus";
  };
}

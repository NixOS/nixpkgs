{
  lib,
  stdenv,
  fetchFromGitHub,
  swift,
  swiftpm,
  rcodesign,
  open-apple-macros,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dockpin";
  version = "2.3.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "green2grey";
    repo = "DockPin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i5y7hbgvKOMMwf/X/G9eeLK0yxd/Y4MmOtg7EmR5t8U=";
  };

  nativeBuildInputs = [
    swift
    swiftpm
    rcodesign
  ];

  # SwiftUI's @State is a macro in the macOS 27 SDK.
  buildInputs = [ open-apple-macros ];

  # Leave out the Sparkle updater; Nix updates the app.
  env.DOCKPIN_WITHOUT_SPARKLE = "1";

  # Package.resolved only pins Sparkle.
  postPatch = ''
    rm Package.resolved
  '';

  # Bundle layout from upstream's README ("Without the built-in updater").
  installPhase = ''
    runHook preInstall

    app=$out/Applications/DockPin.app/Contents
    mkdir -p $app/MacOS $app/Resources
    cp "$(swiftpmBinPath)/DockPin" $app/MacOS/
    cp DockPin.icns CHANGELOG.md $app/Resources/
    cp -R Resources/*.lproj $app/Resources/
    # Drop Sparkle's SU* keys and their values.
    sed '/<key>SU[A-Za-z]*<\/key>/{N;d;}' Info.plist > $app/Info.plist

    runHook postInstall
  '';

  postFixup = ''
    rcodesign sign --binary-identifier com.green2grey.DockPin $out/Applications/DockPin.app
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Menu bar app that keeps the macOS Dock on the display you choose";
    homepage = "https://github.com/green2grey/DockPin";
    changelog = "https://github.com/green2grey/DockPin/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ tioan ];
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    platforms = [ "aarch64-darwin" ];
  };
})

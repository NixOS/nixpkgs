{
  lib,
  stdenv,
  fetchFromGitHub,
  makeBinaryWrapper,
  rsync,
  versionCheckHook,
}:

let
  # Literate-programming tool that Inform is written in.
  inweb = fetchFromGitHub {
    owner = "ganelson";
    repo = "inweb";
    tag = "v7.2.0";
    hash = "sha256-kgyMzqGyZ1aihx8f9OCFOd2dlAUhUp98ni4rcgNrPq0=";
  };

  # Test runner; Inform's build uses it to compile the kits.
  intest = fetchFromGitHub {
    owner = "ganelson";
    repo = "intest";
    tag = "v2.1.0";
    hash = "sha256-inihQiuGAwSPR9wl/+W3LdrAopfOanUcsYL0kNDGshc=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "inform7";
  version = "10.1.2";

  src = fetchFromGitHub {
    owner = "ganelson";
    repo = "inform";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EkUTQNm0Hetk7IHxF44aZCZyCRfNEMzdQQ0AwrjHXP8=";
  };

  patches = [
    # Backport of https://github.com/ganelson/inform/commit/eabc31edfb5cdce2daa1967a896d6a2795e6a09e
    # inter keeps a pointer to a stack variable after its scope ends; this crashes on darwin.
    ./fix-assimilation-point-scope.patch
  ];

  nativeBuildInputs = [
    makeBinaryWrapper
    rsync
  ];

  strictDeps = true;
  __structuredAttrs = true;

  # Inform expects inweb and intest next to its own source directory.
  postUnpack = ''
    cp -r ${inweb} inweb
    cp -r ${intest} intest
    chmod -R u+w inweb intest
  '';

  # Let the compiler wrapper choose the target.
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace ../inweb/Materials/platforms/*macosarm.mk* \
      --replace-fail '-target arm64-apple-macos11 ' ""
  '';

  buildPhase = ''
    runHook preBuild

    pushd ..
    bash inweb/scripts/first.sh ${if stdenv.hostPlatform.isDarwin then "macosarm" else "linux"}
    bash intest/scripts/first.sh
    popd
    bash scripts/first.sh

    runHook postBuild
  '';

  installFlags = [
    "INTEGRATION=1"
    "BUILTINCOMPS=${placeholder "out"}/libexec/inform7"
    "INTERNAL=${placeholder "out"}/share/inform7/Internal"
    "INBLORBNAME=inblorb"
    "INFORM6NAME=inform6"
    "INFORM7NAME=inform7"
    "INTESTNAME=intest"
    "BUILTINHTML=${placeholder "out"}/share/doc/inform7"
    "BUILTINHTMLINNER=${placeholder "out"}/share/doc/inform7"
    "INDOCOPTS=-to ${placeholder "out"}/share/doc/inform7 website"
  ];

  installTargets = [ "forceintegration" ];

  postInstall = ''
    makeWrapper $out/libexec/inform7/inform7 $out/bin/inform7 \
      --add-flags "-internal $out/share/inform7/Internal"
    ln -s $out/libexec/inform7/inblorb $out/bin/inblorb
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-version";
  doInstallCheck = true;

  # The kits are built with inter, whose failures the makefile ignores.
  installCheckPhase = ''
    runHook preInstallCheck

    mkdir -p Test.inform/Source
    echo 'The Lab is a room.' > Test.inform/Source/story.ni
    $out/bin/inform7 -project Test.inform -no-census-update
    $out/libexec/inform7/inform6 -E2 -w -G Test.inform/Build/auto.inf test.ulx

    runHook postInstallCheck
  '';

  meta = {
    description = "Design system for interactive fiction";
    homepage = "https://ganelson.github.io/inform-website/";
    changelog = "https://github.com/ganelson/inform/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.artistic2;
    mainProgram = "inform7";
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.unix;
  };
})

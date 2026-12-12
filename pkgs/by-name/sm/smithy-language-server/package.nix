{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  jre,
  gradle,
  runCommand,
  writeShellScript,
  nix-update,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "smithy-language-server";
  version = "0.10.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "smithy-lang";
    repo = "smithy-language-server";
    tag = finalAttrs.version;
    hash = "sha256-YxaOiT5cLVyCnFCa48eHydn1OYqiZ7Xg/kCvX3uCkUY=";
  };

  nativeBuildInputs = [
    gradle
    makeWrapper
  ];

  gradleBuildTask = "installDist";

  # `ProjectLoaderTest.loadsProjectWithMavenDep() resolves dependencies from
  # Maven Central at test time, which is impossible in the build sandbox.
  postPatch = ''
    substituteInPlace src/test/java/software/amazon/smithy/lsp/project/ProjectLoaderTest.java \
      --replace-fail \
        "public void loadsProjectWithMavenDep()" \
        "@org.junit.jupiter.api.Disabled(\"requires network access\") public void loadsProjectWithMavenDep()"
  '';
  doCheck = true;

  mitmCache = gradle.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json;
  };

  __darwinAllowLocalNetworking = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,share/smithy-language-server}
    cp -r build/install/smithy-language-server/lib $out/share/smithy-language-server/

    makeWrapper ${lib.getExe jre} $out/bin/smithy-language-server \
      --set CLASSPATH "$out/share/smithy-language-server/lib/*" \
      --add-flags "software.amazon.smithy.lsp.Main"

    runHook postInstall
  '';

  passthru.updateScript = writeShellScript "update-smithy-language-server" ''
    ${lib.getExe nix-update} smithy-language-server
    $(nix-build -A smithy-language-server.mitmCache.updateScript --no-out-link)
  '';

  passthru.tests = {
    help = runCommand "${finalAttrs.pname}-help-test" { } ''
      ${lib.getExe finalAttrs.finalPackage} --help &> $out
      grep "Run the Smithy Language Server" $out
    '';
  };

  meta = {
    mainProgram = "smithy-language-server";
    description = "Language server implementation for the Smithy IDL";
    homepage = "https://github.com/smithy-lang/smithy-language-server";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # deps
    ];
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ yoquec ];
    inherit (jre.meta) platforms;
  };
})

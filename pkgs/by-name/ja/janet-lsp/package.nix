{
  lib,
  stdenv,
  fetchFromGitHub,
  janet,
  jpm,
  makeWrapper,
  spork,
  versionCheckHook,
}:

let
  # Keep revisions in sync with upstream's lockfile
  cmd = fetchFromGitHub {
    owner = "CFiggers";
    repo = "cmd";
    rev = "b0a34d6e854578bd672d43303e80b9777af08b42";
    hash = "sha256-Kkwde3hHgbi8aj9ud6rOh13KWVxdNCNY4zXnDVj7uzA=";
  };
  judge = fetchFromGitHub {
    owner = "CFiggers";
    repo = "judge";
    rev = "1d329cb3a7384c3ff0f6232e60d81aa9db3a5440";
    hash = "sha256-iR7bCEVvJK3lF9m4hXJhQ4JRnhvcGjgBrWuWIiYT7dg=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "janet-lsp";
  version = "0.0.13";

  src = fetchFromGitHub {
    owner = "CFiggers";
    repo = "janet-lsp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lJzTQmjQyyWq+HYEInJuPdcxUwz+KybI5jl0pj9jtIs=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  postPatch = ''
    substituteInPlace src/main.janet \
      --replace-fail '["git" "rev-parse" "--short" "HEAD"]' '["echo" "release"]'
  '';

  nativeBuildInputs = [
    janet
    jpm
    makeWrapper
  ];

  # Manually construct the dependencies: we don't have Janet builder yet.
  buildPhase = ''
    runHook preBuild

    modpath=janet_modules
    mkdir $modpath
    ln -s ${lib.getLib spork}/lib/janet/spork $modpath/spork
    ln -s ${cmd}/src $modpath/cmd
    ln -s ${judge}/src $modpath/judge
    jpm --modpath=$modpath build

    runHook postBuild
  '';

  # jpm only builds a .jimage, which needs janet to run it. Upstream's launcher
  # script expects the image in janet's default module directory, which doesn't
  # work in Nix, so wrap janet directly instead.
  installPhase = ''
    runHook preInstall

    install -Dm644 build/janet-lsp.jimage -t $out/share/janet-lsp

    makeWrapper ${lib.getExe janet} $out/bin/janet-lsp \
      --add-flags "-i $out/share/janet-lsp/janet-lsp.jimage"

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Language server for the Janet programming language";
    homepage = "https://github.com/CFiggers/janet-lsp";
    changelog = "https://github.com/CFiggers/janet-lsp/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.shunueda ];
    mainProgram = "janet-lsp";
    inherit (jpm.meta) platforms;
  };
})

{
  lib,
  stdenv,
  makeWrapper,
  fetchFromGitHub,
  cctools,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "macdylibbundler";
  version = "1.0.5";

  src = fetchFromGitHub {
    owner = "auriamg";
    repo = "macdylibbundler";
    tag = finalAttrs.version;
    hash = "sha256-bVNrgJlEHeF7XwOwg8DlOvSzn6m6dw9us8CSOJr/Ivc=";
  };

  strictDeps = true;

  nativeBuildInputs = [ makeWrapper ];

  makeFlags = [ "PREFIX=$(out)" ];

  postInstall = ''
    wrapProgram $out/bin/dylibbundler \
      --prefix PATH ":" "${cctools}/bin"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--help";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Utility to ease bundling libraries into executables for OSX";
    longDescription = ''
      dylibbundler is a small command-line programs that aims to make bundling
      .dylibs as easy as possible. It automatically determines which dylibs are
      needed by your program, copies these libraries inside the app bundle, and
      fixes both them and the executable to be ready for distribution... all
      this with a single command on the terminal! It will also work if your
      program uses plug-ins that have dependencies too.
    '';
    homepage = "https://github.com/auriamg/macdylibbundler";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
    maintainers = [ lib.maintainers.nomeata ];
    mainProgram = "dylibbundler";
  };
})

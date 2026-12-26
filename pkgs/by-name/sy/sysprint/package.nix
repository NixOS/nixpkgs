{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  installShellFiles,
  hwdata,
  nix-update-script,
}:

rustPlatform.buildRustPackage rec {
  pname = "sysprint";
  version = "4.8.5";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "MBKCHEL";
    repo = "SysPrint";
    tag = version;
    hash = "sha256-gq4O2f/biTASrfL7lyHOIeMWtYjL4jfgQe8S9tKfAaQ=";
  };

  cargoHash = "sha256-pc7HGbeNKQaDLPH2nW+4r+QdoJ0VVJi58YiY9slEExo=";

  nativeBuildInputs = [
    installShellFiles
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ makeWrapper ];

  postInstall = ''
    installShellCompletion \
      --bash --name sysprint completions/sysprint.bash \
      --zsh  --name _sysprint completions/_sysprint \
      --fish --name sysprint.fish completions/sysprint.fish
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/sysprint \
      --prefix XDG_DATA_DIRS : ${hwdata}/share
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast and lightweight ASCII system information fetch tool";
    homepage = "https://github.com/MBKCHEL/SysPrint";
    license = lib.licenses.gpl3Only;
    mainProgram = "sysprint";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [
      amnez3a
      mbkchel
    ];
  };
}

{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  openssl,
  pkg-config,
  installShellFiles,
  bash,
  # rbw-fzf
  withFzf ? false,
  fzf,
  perl,
  # rbw-rofi
  withRofi ? false,
  rofi,
  xclip,
  # pass-import
  withPass ? false,
  pass,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rbw";
  version = "1.24.0";

  src = fetchFromGitHub {
    owner = "TimotheFCN";
    repo = "rbw-ng";
    rev = finalAttrs.version;
    hash = "sha256-V02VG6ioGuhcaARVEcTLAjRQVFRg1NjfcXsDlSFRJy4=";
  };

  cargoHash = "sha256-39gOS9oWdeWTjmAS5SgVDFbADpmRYvTrnnwZsFdn2zw=";

  nativeBuildInputs = [
    installShellFiles
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ pkg-config ];

  buildInputs = [ bash ]; # for git-credential-rbw

  preConfigure = lib.optionalString stdenv.hostPlatform.isLinux ''
    export OPENSSL_INCLUDE_DIR="${openssl.dev}/include"
    export OPENSSL_LIB_DIR="${lib.getLib openssl}/lib"
  '';

  postInstall = ''
    install -Dm755 -t $out/bin bin/git-credential-rbw
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd rbw \
      --bash <($out/bin/rbw gen-completions bash) \
      --fish <($out/bin/rbw gen-completions fish) \
      --nushell <($out/bin/rbw gen-completions nushell) \
      --zsh <($out/bin/rbw gen-completions zsh)
  ''
  + lib.optionalString withFzf ''
    install -Dm755 -t $out/bin bin/rbw-fzf
    substituteInPlace $out/bin/rbw-fzf \
      --replace fzf ${fzf}/bin/fzf \
      --replace perl ${perl}/bin/perl
  ''
  + lib.optionalString withRofi ''
    install -Dm755 -t $out/bin bin/rbw-rofi
    substituteInPlace $out/bin/rbw-rofi \
      --replace rofi ${rofi}/bin/rofi \
      --replace xclip ${xclip}/bin/xclip
  ''
  + lib.optionalString withPass ''
    install -Dm755 -t $out/bin bin/pass-import
    substituteInPlace $out/bin/pass-import \
      --replace pass ${pass}/bin/pass
  '';

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Unofficial command line client for Bitwarden";
    homepage = "https://github.com/TimotheFCN/rbw-ng";
    changelog = "https://github.com/TimotheFCN/rbw-ng/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      albakham
      jasonxue1
      pyrox0
    ];
    mainProgram = "rbw";
  };
})

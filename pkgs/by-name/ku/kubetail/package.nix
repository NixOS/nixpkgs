{
  stdenv,
  fetchFromGitHub,
  lib,
  installShellFiles,
  makeWrapper,
  kubectl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kubetail";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "johanhaleby";
    repo = "kubetail";
    rev = finalAttrs.version;
    sha256 = "sha256-CVfblEee+GBi/F/EfXrL6fnAGK9YqoCriXZCDy4TyG0=";
  };

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  installPhase = ''
    install -Dm755 kubetail "$out/bin/kubetail"
    wrapProgram $out/bin/kubetail --prefix PATH : ${lib.makeBinPath [ kubectl ]}

    installShellCompletion completion/kubetail.{bash,fish,zsh}
  '';

  meta = {
    description = "Bash script to tail Kubernetes logs from multiple pods at the same time";
    mainProgram = "kubetail";
    longDescription = ''
      Bash script that enables you to aggregate (tail/follow) logs from
      multiple pods into one stream. This is the same as running "kubectl logs
      -f " but for multiple pods.
    '';
    homepage = "https://github.com/johanhaleby/kubetail";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      kalbasit
      qjoly
    ];
    platforms = lib.platforms.all;
  };
})

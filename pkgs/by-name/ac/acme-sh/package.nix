{
  lib,
  stdenv,
  fetchFromGitHub,
  coreutils,
  curl,
  dnsutils,
  gnugrep,
  gnused,
  iproute2,
  makeWrapper,
  openssl,
  socat,
  unixtools,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "acme.sh";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.1.7";
=======
<<<<<<< HEAD
  version = "3.1.7";
=======
  version = "3.1.8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.1.8";
=======
  version = "3.1.7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "acmesh-official";
    repo = "acme.sh";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-7ipUGuq45M1hnIH70XfjrxvPngFbAn93iSxlWB5Ggds=";
=======
<<<<<<< HEAD
    hash = "sha256-7ipUGuq45M1hnIH70XfjrxvPngFbAn93iSxlWB5Ggds=";
=======
    hash = "sha256-13alEsQyPY3a36Z2S2bbjxYFA+x4d3wWZ620e+20ezo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-13alEsQyPY3a36Z2S2bbjxYFA+x4d3wWZ620e+20ezo=";
=======
    hash = "sha256-7ipUGuq45M1hnIH70XfjrxvPngFbAn93iSxlWB5Ggds=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    makeWrapper
  ];

  installPhase =
    let
      binPath = lib.makeBinPath [
        coreutils
        curl
        dnsutils
        gnugrep
        gnused
        openssl
        socat
        (if stdenv.hostPlatform.isLinux then iproute2 else unixtools.netstat)
      ];
    in
    ''
      runHook preInstall

      mkdir -p $out $out/bin $out/libexec
      cp -R $src/* $_
      makeWrapper $out/libexec/acme.sh $out/bin/acme.sh \
        --prefix PATH : "${binPath}"

      runHook postInstall
    '';

  meta = {
    homepage = "https://acme.sh/";
    changelog = "https://github.com/acmesh-official/acme.sh/releases/tag/${finalAttrs.version}";
    description = "Pure Unix shell script implementing ACME client protocol";
    longDescription = ''
      An ACME Shell script: acme.sh

      - An ACME protocol client written purely in Shell (Unix shell) language.
      - Full ACME protocol implementation.
      - Support ECDSA certs
      - Support SAN and wildcard certs
      - Simple, powerful and very easy to use. You only need 3 minutes to learn it.
      - Bash, dash and sh compatible.
      - Purely written in Shell with no dependencies on python.
      - Just one script to issue, renew and install your certificates automatically.
      - DOES NOT require root/sudoer access.
      - Docker ready
      - IPv6 ready
      - Cron job notifications for renewal or error etc.
    '';
    license = lib.licenses.gpl3Only;
    inherit (coreutils.meta) platforms;
    mainProgram = "acme.sh";
    maintainers = with lib.maintainers; [ miniharinn ];
  };
})

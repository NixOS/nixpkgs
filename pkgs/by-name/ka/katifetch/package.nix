{
  lib,
  stdenv,
  fetchFromGitHub,
  bash,
  coreutils,
  makeWrapper,
}:

stdenv.mkDerivation rec {
  pname = "katifetch";
  version = "13.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "ximimoments";
    repo = "katifetch";
    rev = version;
    hash = "sha256-/k+bF76sr/OSGlr0m/li4VinQNU4mZsmEv8AhMTNivg=";
  };

  nativeBuildInputs = [ makeWrapper ];

  buildInputs = [
    bash
    coreutils
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/katifetch $out/bin

    cp katifetch.sh $out/share/katifetch/
    cp -r themes assets $out/share/katifetch/
    chmod +x $out/share/katifetch/katifetch.sh
    chmod +x $out/share/katifetch/assets/kaka.sh

    makeWrapper $out/share/katifetch/katifetch.sh $out/bin/katifetch \
      --prefix PATH : ${
        lib.makeBinPath [
          bash
          coreutils
        ]
      }

    runHook postInstall
  '';

  meta = {
    description = "Customizable system information tool inspired by Neofetch";
    homepage = "https://github.com/ximimoments/katifetch";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "katifetch";
  };
}

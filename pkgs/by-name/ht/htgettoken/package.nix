{
  lib,
  fetchFromGitHub,
  makeBinaryWrapper,
  python3,
  bash,
  curl,
  coreutils,
  gnused,
  jq,
  scitokens-cpp,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "htgettoken";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.6";
=======
<<<<<<< HEAD
  version = "2.6";
=======
  version = "2.7";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.7";
=======
  version = "2.6";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "fermitools";
    repo = "htgettoken";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-jHKKTnFZ+6LHaB61wi5+Ht6ZHrE4dDqADIMfGWI47oM=";
=======
<<<<<<< HEAD
    hash = "sha256-jHKKTnFZ+6LHaB61wi5+Ht6ZHrE4dDqADIMfGWI47oM=";
=======
    hash = "sha256-dlTxfAkVfYv5AfD0z32AtB+d8FzL7hAQFARjnsmEGmY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-dlTxfAkVfYv5AfD0z32AtB+d8FzL7hAQFARjnsmEGmY=";
=======
    hash = "sha256-jHKKTnFZ+6LHaB61wi5+Ht6ZHrE4dDqADIMfGWI47oM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = with python3.pkgs; [
    setuptools
  ];

  nativeBuildInputs = [
    makeBinaryWrapper
  ];

  buildInputs = [
    bash
    curl
    coreutils
    jq
    scitokens-cpp
  ];

  dependencies = with python3.pkgs; [
    gssapi
    paramiko
    urllib3
  ];

  postInstall = ''
    wrapProgram $out/bin/htdecodetoken \
        --prefix PATH : ${
          lib.makeBinPath [
            coreutils
            jq
            scitokens-cpp
          ]
        }
    wrapProgram $out/bin/htdestroytoken \
        --prefix PATH : $out/bin:${
          lib.makeBinPath [
            coreutils
            curl
          ]
        }
    wrapProgram $out/bin/httokensh \
        --prefix PATH : $out/bin:${
          lib.makeBinPath [
            coreutils
            gnused
            jq
          ]
        }
  '';

  meta = {
    description = "Gets OIDC authentication tokens for High Throughput Computing via a Hashicorp vault server ";
    license = lib.licenses.bsd3;
    homepage = "https://github.com/fermitools/htgettoken";
    maintainers = with lib.maintainers; [ veprbl ];
  };
})

{
  lib,
  fetchFromGitHub,
  python3Packages,
  xhost,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "exegol";
  version = "6.0.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ThePorgs";
    repo = "Exegol";
    tag = finalAttrs.version;
    hash = "sha256-wOUvEA7W44ogYlVdCQHK8IVrlAVD1Ypq+UgryHXsuXs=";
  };

  build-system = with python3Packages; [ pdm-backend ];

  pythonRelaxDeps = [
    "argcomplete"
    "cryptography"
    "docker"
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    "gitpython"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    "gitpython"
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "pydantic"
    "requests"
    "rich"
    "supabase"
  ];

  dependencies =
    with python3Packages;
    [
      argcomplete
      cryptography
      docker
      gitpython
      ifaddr
      pydantic
      pyjwt
      pyyaml
      requests
      rich
      supabase
      tzlocal
      xhost
    ]
    ++ pyjwt.optional-dependencies.crypto;

  pythonImportsCheck = [ "exegol" ];

  # No relevant python tests nor --version flag
  doCheck = false;

  meta = {
    description = "Fully featured and community-driven hacking environment";
    longDescription = ''
      Exegol is a community-driven hacking environment, powerful and yet
      simple enough to be used by anyone in day to day engagements. Exegol is
      the best solution to deploy powerful hacking environments securely,
      easily, professionally. Exegol fits pentesters, CTF players, bug bounty
      hunters, researchers, beginners and advanced users, defenders, from
      stylish macOS users and corporate Windows pros to UNIX-like power users.
    '';
    homepage = "https://github.com/ThePorgs/Exegol";
    changelog = "https://github.com/ThePorgs/Exegol/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      gpl3Only
      (mkLicense {
        shortName = "esl10";
        fullName = "Exegol Software License (ESL) - Version 1.0";
        url = "https://docs.exegol.com/legal/software-license";
        # Please use exegol4 if you prefer to avoid the unfree version of Exegol.
        free = false;
        redistributable = false;
      })
    ];
    mainProgram = "exegol";
    maintainers = with lib.maintainers; [
      _0b11stan
      charB66
      macbucheron
    ];
  };
})

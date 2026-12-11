{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  python314Packages,
  nix-update-script,
  makeWrapper,
  nixosTests,
  unrar-free,
  _experimental-update-script-combinators,
}:

let
  python3Packages = python314Packages;

  pythonDeps = with python3Packages; [
    flask
    flask-cors
    flask-socketio
    python-socketio
    requests
    pysocks
    defusedxml
    beautifulsoup4
    tqdm
    dnspython
    gunicorn
    gevent
    gevent-websocket
    psutil
    emoji
    rarfile
    qbittorrent-api
    transmission-rpc
    authlib
    joserfc
    apprise
    httpx
    h2
    publicsuffixlist
<<<<<<< HEAD
<<<<<<< HEAD
  ];

  version = "1.7.2";
=======
<<<<<<< HEAD
<<<<<<< HEAD
  ];

  version = "1.7.2";
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    socksio
  ];

  version = "1.8.0";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  ];

  version = "1.7.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "calibrain";
    repo = "shelfmark";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-EEClImnY9xW4qOzfCLCFgrp9gbxdMGWOQzXolkxVa+I=";
=======
<<<<<<< HEAD
    hash = "sha256-EEClImnY9xW4qOzfCLCFgrp9gbxdMGWOQzXolkxVa+I=";
=======
    hash = "sha256-4rgWaW1XKYvFw/UGEZEmFHUbr4Pcin/G2i4hdCLBplU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-4rgWaW1XKYvFw/UGEZEmFHUbr4Pcin/G2i4hdCLBplU=";
=======
    hash = "sha256-EEClImnY9xW4qOzfCLCFgrp9gbxdMGWOQzXolkxVa+I=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  frontend = buildNpmPackage (finalAttrs: {
    pname = "shelfmark-frontend";
    inherit version src;

    sourceRoot = "${finalAttrs.src.name}/src/frontend";

<<<<<<< HEAD
<<<<<<< HEAD
    npmDepsHash = "sha256-uVbsjh0lKPzYD+2OWv6+FYFkgBqmN5OgdLGu87+qc7Q=";
=======
<<<<<<< HEAD
    npmDepsHash = "sha256-uVbsjh0lKPzYD+2OWv6+FYFkgBqmN5OgdLGu87+qc7Q=";
=======
    npmDepsHash = "sha256-ngaPaEANDi9gRKkadGkgwWkAhJMN537RD5XhXQkRl48=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    npmDepsHash = "sha256-ngaPaEANDi9gRKkadGkgwWkAhJMN537RD5XhXQkRl48=";
=======
    npmDepsHash = "sha256-uVbsjh0lKPzYD+2OWv6+FYFkgBqmN5OgdLGu87+qc7Q=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    installPhase = ''
      runHook preInstall
      cp -r dist $out
      runHook postInstall
    '';
  });
in
stdenv.mkDerivation (finalAttrs: {
  pname = "shelfmark";
  inherit version src;

  strictDeps = true;

  nativeBuildInputs = [
    python3Packages.wrapPython
    makeWrapper
  ];

  pythonPath = pythonDeps;

  installPhase = ''
    runHook preInstall

    wrapPythonPrograms

    mkdir -p $out/libexec $out/bin

    cp -r shelfmark $out/libexec/shelfmark
    cp -r data $out/libexec/data
    ln -s ${frontend} $out/libexec/frontend-dist

    makeWrapper ${python3Packages.python.interpreter} $out/bin/shelfmark \
      --prefix PATH : ${
        lib.makeBinPath [
          python3Packages.python
          unrar-free
        ]
      } \
      --set PYTHONPATH "$out/libexec:$program_PYTHONPATH" \
      --set USING_EXTERNAL_BYPASSER true \
      --add-flags "-m gunicorn.app.wsgiapp --worker-class geventwebsocket.gunicorn.workers.GeventWebSocketWorker --workers 1 -t 300 shelfmark.main:app"

    runHook postInstall
  '';

  passthru = {
    inherit frontend;

    tests = {
      inherit (nixosTests) shelfmark;
    };

    updateScript = _experimental-update-script-combinators.sequence [
      (nix-update-script { })
      (nix-update-script {
        extraArgs = [
          "--subpackage=frontend"
          "--version=skip"
        ];
      })
    ];
  };

  meta = {
    description = "Self-hosted web interface for searching and downloading books and audiobooks";
    homepage = "https://github.com/calibrain/shelfmark";
    changelog = "https://github.com/calibrain/shelfmark/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      jamiemagee
      pyrox0
    ];
    mainProgram = "shelfmark";
  };
})

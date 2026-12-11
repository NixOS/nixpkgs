{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "sonos-card";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "10.12.0";
=======
<<<<<<< HEAD
  version = "10.12.0";
=======
  version = "10.15.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "10.15.1";
=======
  version = "10.12.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "punxaphil";
    repo = "custom-sonos-card";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-uG6e0PziN3X4kSf6FuoDkaFnoCVNgVJvz+24150WWNo=";
=======
<<<<<<< HEAD
    hash = "sha256-uG6e0PziN3X4kSf6FuoDkaFnoCVNgVJvz+24150WWNo=";
=======
    hash = "sha256-RMm5GiEWqQDGHfWP2Y5GXvgNT70FOKlzzjaCs35/Eb8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-RMm5GiEWqQDGHfWP2Y5GXvgNT70FOKlzzjaCs35/Eb8=";
=======
    hash = "sha256-uG6e0PziN3X4kSf6FuoDkaFnoCVNgVJvz+24150WWNo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace package.json \
      --replace-fail "npm run lint -- --fix &&" "" \
      --replace-fail "&& bash create-dist-maxi-media-player.sh" ""
  '';

<<<<<<< HEAD
<<<<<<< HEAD
  npmDepsHash = "sha256-u41YRqNXk+BvrZkCZjjMLl3yYJidDcELjeA3mgAnt5A=";
=======
<<<<<<< HEAD
  npmDepsHash = "sha256-u41YRqNXk+BvrZkCZjjMLl3yYJidDcELjeA3mgAnt5A=";
=======
  npmDepsHash = "sha256-x71VpTzUX7PIUxv/KVAB8h3gJhCw8+/zCbcyQZNqHPU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  npmDepsHash = "sha256-x71VpTzUX7PIUxv/KVAB8h3gJhCw8+/zCbcyQZNqHPU=";
=======
  npmDepsHash = "sha256-u41YRqNXk+BvrZkCZjjMLl3yYJidDcELjeA3mgAnt5A=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  installPhase = ''
    runHook preInstall

    install -D dist/custom-sonos-card.js $out/custom-sonos-card.js

    runHook postInstall
  '';

  passthru.entrypoint = "custom-sonos-card.js";

  meta = {
    changelog = "https://github.com/punxaphil/custom-sonos-card/releases/tag/${src.tag}";
    description = "Lovelace card for controlling Sonos speakers in Home Assistant";
    homepage = "https://github.com/punxaphil/custom-sonos-card";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
  };
}

{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

<<<<<<< HEAD
<<<<<<< HEAD
buildNpmPackage rec {
  pname = "vuetorrent";
  version = "2.37.0";
=======
<<<<<<< HEAD
buildNpmPackage rec {
  pname = "vuetorrent";
  version = "2.37.0";
=======
buildNpmPackage (finalAttrs: {
  pname = "vuetorrent";
  version = "2.38.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
buildNpmPackage (finalAttrs: {
  pname = "vuetorrent";
  version = "2.38.0";
=======
buildNpmPackage rec {
  pname = "vuetorrent";
  version = "2.37.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "VueTorrent";
    repo = "VueTorrent";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    tag = "v${version}";
    hash = "sha256-Z34k5GrNF5ybhWSngWzJ8zAT/3v/wj2KmDa3FqyqmxM=";
  };

  npmDepsHash = "sha256-kOq1ocM9OwjDTs38WjrGIpfl5o9REWyChwfBcKJZ/40=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    tag = "v${finalAttrs.version}";
    hash = "sha256-KNTHLXYixJRt2GAIWj4dDD3GPnkMMXAm49kJtBT0I7E=";
  };

  npmDepsHash = "sha256-wg+sr4e0F5vczUKPQlU2Md4smpFxtoTBSRMrDTzqkAQ=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    tag = "v${version}";
    hash = "sha256-Z34k5GrNF5ybhWSngWzJ8zAT/3v/wj2KmDa3FqyqmxM=";
  };

  npmDepsHash = "sha256-kOq1ocM9OwjDTs38WjrGIpfl5o9REWyChwfBcKJZ/40=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share
    cp -r vuetorrent $out/share/vuetorrent

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Full-featured BitTorrent client written in Vue";
    homepage = "https://github.com/VueTorrent/VueTorrent";
<<<<<<< HEAD
<<<<<<< HEAD
    changelog = "https://github.com/VueTorrent/VueTorrent/releases/tag/${src.tag}";
=======
<<<<<<< HEAD
    changelog = "https://github.com/VueTorrent/VueTorrent/releases/tag/${src.tag}";
=======
    changelog = "https://github.com/VueTorrent/VueTorrent/releases/tag/${finalAttrs.src.tag}";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    changelog = "https://github.com/VueTorrent/VueTorrent/releases/tag/${finalAttrs.src.tag}";
=======
    changelog = "https://github.com/VueTorrent/VueTorrent/releases/tag/${src.tag}";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      redxtech
      yarn
    ];
  };
<<<<<<< HEAD
<<<<<<< HEAD
}
=======
<<<<<<< HEAD
}
=======
})
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
})
=======
}
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

{
  lib,
  fetchFromGitHub,
  callPackage,
  php,
  makeBinaryWrapper,
  _7zz,
  curl,
  gitMinimal,
  unzip,
  xz,
  versionCheckHook,
}:
php.buildComposerProject2 (finalAttrs: {
  pname = "composer";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.11.3";
=======
<<<<<<< HEAD
  version = "2.11.3";
=======
  version = "2.11.4";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.11.4";
=======
  version = "2.11.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "composer";
    repo = "composer";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-BxDRFb4oMb7U+Ta3gVkCdcZSzvUTM3qYyUw4iJdA4ug=";
=======
<<<<<<< HEAD
    hash = "sha256-BxDRFb4oMb7U+Ta3gVkCdcZSzvUTM3qYyUw4iJdA4ug=";
=======
    hash = "sha256-HLwpWtGXEwrrsS0Xo6IcN4G4rslL6ZqK7MqwkmGRKzI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-HLwpWtGXEwrrsS0Xo6IcN4G4rslL6ZqK7MqwkmGRKzI=";
=======
    hash = "sha256-BxDRFb4oMb7U+Ta3gVkCdcZSzvUTM3qYyUw4iJdA4ug=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    makeBinaryWrapper
  ];

  # Bootstrapping Composer (source) with Composer (PHAR distribution).
  # Override the default `composer` attribute to prevent infinite recursion.
  composer = callPackage ../../../build-support/php/pkgs/composer-phar.nix {
    inherit (finalAttrs) version;
    inherit (finalAttrs.passthru) pharHash;
  };

<<<<<<< HEAD
<<<<<<< HEAD
  vendorHash = "sha256-6749y4jWraTDYBijGWFwSDSPdejsnEoe6CFX9HrtavY=";
=======
<<<<<<< HEAD
  vendorHash = "sha256-6749y4jWraTDYBijGWFwSDSPdejsnEoe6CFX9HrtavY=";
=======
  vendorHash = "sha256-Ih4cacoZliBrHeOieJoUCuJnelLyFb4fR2ryrHh9q5Y=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  vendorHash = "sha256-Ih4cacoZliBrHeOieJoUCuJnelLyFb4fR2ryrHh9q5Y=";
=======
  vendorHash = "sha256-6749y4jWraTDYBijGWFwSDSPdejsnEoe6CFX9HrtavY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  postInstall = ''
    wrapProgram $out/bin/composer \
      --prefix PATH : ${
        lib.makeBinPath [
          _7zz
          curl
          gitMinimal
          unzip
          xz
        ]
      }
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  # Hash used by ../../../build-support/php/pkgs/composer-phar.nix to
  # use together with the version from this package to keep the
  # bootstrap phar file up-to-date together with the end user composer
  # package.
<<<<<<< HEAD
<<<<<<< HEAD
  passthru.pharHash = "sha256-BPiwA9pOOiRZBWWR+/69ArTcPlresVhha5DPVaZRE+w=";
=======
<<<<<<< HEAD
  passthru.pharHash = "sha256-BPiwA9pOOiRZBWWR+/69ArTcPlresVhha5DPVaZRE+w=";
=======
  passthru.pharHash = "sha256-Vk6O8cCfCNPjJEtlLmE3nuUVOo6gFN684EkKyfgeyN4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  passthru.pharHash = "sha256-Vk6O8cCfCNPjJEtlLmE3nuUVOo6gFN684EkKyfgeyN4=";
=======
  passthru.pharHash = "sha256-BPiwA9pOOiRZBWWR+/69ArTcPlresVhha5DPVaZRE+w=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  meta = {
    changelog = "https://github.com/composer/composer/releases/tag/${finalAttrs.version}";
    description = "Dependency Manager for PHP";
    homepage = "https://getcomposer.org/";
    license = lib.licenses.mit;
    mainProgram = "composer";
    teams = [ lib.teams.php ];
  };
})

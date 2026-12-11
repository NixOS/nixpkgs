{
  lib,
  stdenv,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  bashNonInteractive,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  bashNonInteractive,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  php,
  nixosTests,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "filesender";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.15";
=======
<<<<<<< HEAD
  version = "3.15";
=======
  version = "3.16";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.16";
=======
  version = "3.15";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "filesender";
    repo = "filesender";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-IK8r0wqP2tEo1gtH4fPF5/hfXtR7rSwVUJ/Yci98kiY=";
  };

=======
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-IK8r0wqP2tEo1gtH4fPF5/hfXtR7rSwVUJ/Yci98kiY=";
  };

=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-MbvRZoNZ8uvo85H3rWtyXAR4CGN7dK+xDAxmUsLPG3w=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  # Shebangs of the scripts, such as StorageFilesystemForward/pREST/pREST
  buildInputs = [ bashNonInteractive ];

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-IK8r0wqP2tEo1gtH4fPF5/hfXtR7rSwVUJ/Yci98kiY=";
  };

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  patches = [
    # /nix/store is read-only, but filesender searches config and logs inside
    # of installation directory. This patch changes search directories to
    # `FILESENDER_CONFIG_DIR` and `FILESENDER_LOG_DIR` environment variables.
    ./separate_mutable_paths.patch
  ];

  postPatch = ''
    # remove broken symlinks
    rm docker/assets/etc/nginx/sites-enabled/default
    rm docker/assets/usr/local/sbin/php-fpm-env
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/
    cp -R . $out/

    ln -s ${finalAttrs.passthru.oidcDeps}/share/php/filesender-oidc/vendor \
      $out/optional-dependencies/oidc/vendor

    runHook postInstall
  '';

  passthru = {
    oidcDeps = php.buildComposerProject2 {
      pname = "filesender-oidc";
      inherit (finalAttrs) version;
      src = "${finalAttrs.src}/optional-dependencies/oidc";
<<<<<<< HEAD
<<<<<<< HEAD
      vendorHash = "sha256-0ovOcWxzieEffmrhdC3P5Xh395G629cbfB2GbXgoU8M=";
=======
<<<<<<< HEAD
      vendorHash = "sha256-0ovOcWxzieEffmrhdC3P5Xh395G629cbfB2GbXgoU8M=";
=======
      vendorHash = "sha256-Th76eRN7k1IaF71OKJCg19LIr3AMJ9rYbgdQqdkvEFU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      vendorHash = "sha256-Th76eRN7k1IaF71OKJCg19LIr3AMJ9rYbgdQqdkvEFU=";
=======
      vendorHash = "sha256-0ovOcWxzieEffmrhdC3P5Xh395G629cbfB2GbXgoU8M=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      composerStrictValidation = false;
    };
    tests = {
      inherit (nixosTests) filesender;
    };
    updateScript = nix-update-script {
      extraArgs = [ "--subpackage=oidcDeps" ];
    };
  };

  meta = {
    description = "Web application for sending large files to other users";
    homepage = "https://filesender.org/";
    changelog = "https://github.com/filesender/filesender/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = [ ];
    teams = with lib.teams; [ ngi ];
  };
})

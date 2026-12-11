{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:
buildNpmPackage rec {
  pname = "i18next-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.96.1";
=======
<<<<<<< HEAD
  version = "1.96.1";
=======
  version = "1.98.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.98.0";
=======
  version = "1.96.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "i18next";
    repo = "i18next-cli";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-E1cDH4FP6qpTGeV1I1IhTYxk1LZRzm/gAE93juV5KX0=";
=======
<<<<<<< HEAD
    hash = "sha256-E1cDH4FP6qpTGeV1I1IhTYxk1LZRzm/gAE93juV5KX0=";
=======
    hash = "sha256-ucLXZl7QoySXT4TIhiO/w6+kIIBRvKRN4n1RVK2wFyw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-ucLXZl7QoySXT4TIhiO/w6+kIIBRvKRN4n1RVK2wFyw=";
=======
    hash = "sha256-E1cDH4FP6qpTGeV1I1IhTYxk1LZRzm/gAE93juV5KX0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  # NOTE: Generating lock-file
  # npm install --package-lock-only
  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

<<<<<<< HEAD
<<<<<<< HEAD
  npmDepsHash = "sha256-neDZzMi6OBUhlm7BbkPW6wgoCHkdEvm0IjoCTyzBP9E=";
=======
<<<<<<< HEAD
  npmDepsHash = "sha256-neDZzMi6OBUhlm7BbkPW6wgoCHkdEvm0IjoCTyzBP9E=";
=======
  npmDepsHash = "sha256-3JkqGx8WHuqrWXNQcIFw/upEmdXvo4Nm8H3ENAIbYGQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  npmDepsHash = "sha256-3JkqGx8WHuqrWXNQcIFw/upEmdXvo4Nm8H3ENAIbYGQ=";
=======
  npmDepsHash = "sha256-neDZzMi6OBUhlm7BbkPW6wgoCHkdEvm0IjoCTyzBP9E=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--generate-lockfile" ];
  };

  meta = {
    description = "A unified, high-performance i18next CLI";
    changelog = "https://github.com/i18next/i18next-cli/blob/v${version}/CHANGELOG.md";
    homepage = "https://www.locize.com/blog/i18next-cli";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.pbek ];
    mainProgram = "i18next-cli";
  };
}

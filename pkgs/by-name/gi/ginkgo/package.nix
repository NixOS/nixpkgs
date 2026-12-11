{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  ginkgo,
}:

buildGoModule (finalAttrs: {
  pname = "ginkgo";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.35.0";
=======
<<<<<<< HEAD
  version = "2.35.0";
=======
  version = "2.36.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.36.0";
=======
  version = "2.35.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "onsi";
    repo = "ginkgo";
    rev = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    sha256 = "sha256-gdI1LUSRASwr2Ad/BOkrfWvceCTBjvprLKp8gLNCAPw=";
  };
  vendorHash = "sha256-lj8b9f5q9hbPML7uLca74lTCadNOCtGIDmvP+CUwJx4=";
=======
<<<<<<< HEAD
    sha256 = "sha256-gdI1LUSRASwr2Ad/BOkrfWvceCTBjvprLKp8gLNCAPw=";
  };
  vendorHash = "sha256-lj8b9f5q9hbPML7uLca74lTCadNOCtGIDmvP+CUwJx4=";
=======
    sha256 = "sha256-JYhdgI9Z/sdBf1Y/2qNHO3+megRYHXIf8zjM3E/4hnY=";
  };
  vendorHash = "sha256-3O1B4suAk4tq4D6r2qI9IkiaITd0PvVBj78xrbIDHZ8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    sha256 = "sha256-JYhdgI9Z/sdBf1Y/2qNHO3+megRYHXIf8zjM3E/4hnY=";
  };
  vendorHash = "sha256-3O1B4suAk4tq4D6r2qI9IkiaITd0PvVBj78xrbIDHZ8=";
=======
    sha256 = "sha256-gdI1LUSRASwr2Ad/BOkrfWvceCTBjvprLKp8gLNCAPw=";
  };
  vendorHash = "sha256-lj8b9f5q9hbPML7uLca74lTCadNOCtGIDmvP+CUwJx4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # integration tests expect more file changes
  # types tests are missing CodeLocation
  excludedPackages = [
    "integration"
    "types"
  ];

  __darwinAllowLocalNetworking = true;

  passthru.tests.version = testers.testVersion {
    package = ginkgo;
    command = "ginkgo version";
  };

  meta = {
    homepage = "https://onsi.github.io/ginkgo/";
    changelog = "https://github.com/onsi/ginkgo/blob/master/CHANGELOG.md";
    description = "Modern Testing Framework for Go";
    mainProgram = "ginkgo";
    longDescription = ''
      Ginkgo is a testing framework for Go designed to help you write expressive
      tests. It is best paired with the Gomega matcher library. When combined,
      Ginkgo and Gomega provide a rich and expressive DSL
      (Domain-specific Language) for writing tests.

      Ginkgo is sometimes described as a "Behavior Driven Development" (BDD)
      framework. In reality, Ginkgo is a general purpose testing framework in
      active use across a wide variety of testing contexts: unit tests,
      integration tests, acceptance test, performance tests, etc.
    '';
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      saschagrunert
      jk
    ];
  };
})

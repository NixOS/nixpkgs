{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "bazelisk";
  version = "1.31.0";

  src = fetchFromGitHub {
    owner = "bazelbuild";
    repo = "bazelisk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-axKP+88ELTRWPgkjYbQ5icLtVH7HeyoQ1ITAxAdkIS4=";
  };

  vendorHash = "sha256-ISnsLuk3+FbpCiQmcyCuPq3vz2uVEawtto0F9NRo9vo=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/bazelbuild/bazelisk/core.BazeliskVersion=v${finalAttrs.version}"
  ];

  passthru.tests = {
    inherit (nixosTests) bazelisk;
  };

  meta = {
    description = "User-friendly launcher for Bazel";
    mainProgram = "bazelisk";
    longDescription = ''
      A user-friendly launcher for Bazel that automatically downloads and
      runs the correct Bazel version for a given project.

      On NixOS, enable the `programs.bazelisk` module to set up `nix-ld`,
      `envfs`, and a system `/etc/bazel.bazelrc` with Nix store tool paths.
    '';
    homepage = "https://github.com/bazelbuild/bazelisk";
    changelog = "https://github.com/bazelbuild/bazelisk/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      hythera
    ];
  };
})

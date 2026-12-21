{
  lib,
  fetchFromGitHub,
  buildGoModule,
  versionCheckHook,
  makeWrapper,
}:

buildGoModule (finalAttrs: {
  pname = "trufflehog";
  version = "3.100.2";

  src = fetchFromGitHub {
    owner = "trufflesecurity";
    repo = "trufflehog";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UHp/q0uJUfS/tgRfDnxwxS/m7t668xo/lQXNEIL2Cp4=";
  };

  vendorHash = "sha256-fEMCMOLELs7isOv9BA93rvC/xLRSb6KNez+IRPPHinU=";

  nativeBuildInputs = [ makeWrapper ];

  proxyVendor = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/trufflesecurity/trufflehog/v3/pkg/version.BuildVersion=${finalAttrs.version}"
  ];

  # Test cases run git clone and require network access
  doCheck = false;

  postInstall = ''
    rm $out/bin/{generate,snifftest}

    wrapProgram $out/bin/trufflehog \
      --run '
        has_no_update=0
        for arg in "$@"; do
          case "$arg" in
            --) break ;;
            --no-update|--no-no-update) has_no_update=1; break ;;
          esac
        done
        if (( ! has_no_update )); then
          set -- --no-update "$@"
        fi
      '
  '';

  doInstallCheck = true;

  postInstallCheck = ''
    checkDir="$(mktemp -d)"
    printf 'benign fixture\n' > "$checkDir/fixture.txt"
    scanFixture() {
      local tmpdir="$checkDir/tmp"
      local stderr="$checkDir/stderr"
      rm -rf "$tmpdir"
      mkdir -p "$tmpdir"
      TMPDIR="$tmpdir" "$out/bin/trufflehog" "$@" 2>"$stderr"
      if grep -q '\[updater parent\]' "$stderr"; then
        cat "$stderr" >&2
        exit 1
      fi
      if [ -n "$(find "$tmpdir" -maxdepth 1 -name 'overseer-*' -print -quit)" ]; then
        ls -la "$tmpdir" >&2
        exit 1
      fi
    }
    scanFixture filesystem "$checkDir/fixture.txt" --no-verification --fail-on-scan-errors
    scanFixture filesystem "$checkDir/fixture.txt" --no-verification --fail-on-scan-errors --no-update
    scanFixture --no-update filesystem "$checkDir/fixture.txt" --no-verification --fail-on-scan-errors
  '';

  meta = {
    description = "Find credentials all over the place";
    homepage = "https://github.com/trufflesecurity/trufflehog";
    changelog = "https://github.com/trufflesecurity/trufflehog/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      fab
      sarcasticadmin
    ];
    mainProgram = "trufflehog";
  };
})

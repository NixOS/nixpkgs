{
  stdenv,
  lib,
  fetchFromGitHub,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "uradvd";
  version = "r26-1e64364d";

  src = fetchFromGitHub {
    owner = "freifunk-gluon";
    repo = "uradvd";
    rev = "1e64364d323acb8c71285a6fb85d384334e7007d";
    hash = "sha256-2W58QYM6t4IcctL20plidC8m2UzqueCq8tSQmHyrRIQ=";

    # Verify the version we're using is the same as the version that would
    # normally be computed.  The computation here is taken from the upstream
    # Makefile.
    deepClone = true;
    leaveDotGit = false;
    postCheckout = ''
      count="$(git -C "$out" rev-list --count HEAD)"
      shortrev="$(git -C "$out" rev-parse --short=8 HEAD)"
      computed_version=r"$count"-"$shortrev"
      printf 'found: %s\n' "$computed_version" >&2
      printf 'expected: %s\n' ${lib.escapeShellArg finalAttrs.version} >&2
      if [[ "$computed_version" != ${lib.escapeShellArg finalAttrs.version} ]]; then
          echo 'unexpected version mismatch'
      fi
    '';
  };

  # The check in the `src` definition means we can override the way upstream
  # would calculate the version number and be confident we're not changing
  # anything.
  makeFlags = [ "VERSION=${finalAttrs.version}" ];

  installPhase = ''
    runHook preInstall

    install -D --mode=0755 uradvd -t "$out/bin"

    runHook postInstall
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  meta = {
    description = "Tiny IPv6 Router Advertisement Daemon";
    homepage = "https://github.com/freifunk-gluon/uradvd";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ aiyion ];
    mainProgram = "uradvd";
  };
})

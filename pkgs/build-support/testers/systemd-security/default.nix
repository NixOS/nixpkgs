{
  lib,
  bubblewrap,
  stdenvNoCC,
  systemd,
}:
# See https://nixos.org/manual/nixpkgs/unstable/#tester-systemdSecurity
# or doc/build-helpers/testers.chapter.md
{
  unit,
  maxExposure,
}:
assert lib.assertMsg (
  lib.isInt maxExposure || lib.isFloat maxExposure
) "testers.systemdSecurity: `maxExposure` must be a number";
assert lib.assertMsg (
  maxExposure >= 0 && maxExposure <= 10
) "testers.systemdSecurity: `maxExposure` must be between 0 and 10";
stdenvNoCC.mkDerivation {
  __structuredAttrs = true;
  strictDeps = true;
  name =
    let
      base = baseNameOf unit;
      # remove store path hashes
      match = builtins.match "[0-9a-z]{32}-(.*)" base;
    in
    "systemd-security-${if match == null then base else lib.head match}";
  inherit unit;
  # exposure has one decimal
  threshold = builtins.floor (maxExposure * 10 + 0.5);
  dontUnpack = true;
  nativeBuildInputs = [
    bubblewrap
    systemd
  ];
  doCheck = true;
  dontConfigure = true;
  dontBuild = true;
  # `systemd-analyze` makes `/run/systemd`, but `/run` is not there in the build sandbox
  checkPhase = ''
    runHook preCheck
    file=$unit
    if [[ -d $unit ]]; then
      files=("$unit"/*)
      if [[ ''${#files[@]} -ne 1 ]]; then
        echo "testers.systemdSecurity: the directory $unit must contain exactly one unit file" >&2
        exit 2
      fi
      file=''${files[0]}
    fi
    bwrap \
      --ro-bind /nix /nix \
      --dev-bind /dev /dev \
      --ro-bind /proc /proc \
      --tmpfs /run \
      --tmpfs /tmp \
      systemd-analyze security --offline=true --threshold="$threshold" --no-pager "$file"
    runHook postCheck
  '';
  installPhase = ''
    touch "$out"
  '';
  meta.platforms = lib.platforms.linux;
}

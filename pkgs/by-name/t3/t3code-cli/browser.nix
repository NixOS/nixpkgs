{
  playwright-driver,
  runCommand,
  stdenv,
}:
let
  platform =
    {
      x86_64-linux = "linux64";
      aarch64-linux = "linux-arm64";
    }
    .${stdenv.hostPlatform.system} or null;
  name = "chrome-headless-shell";
  executable = "${playwright-driver.components.chromium-headless-shell}/${name}-${platform}/${name}";
in
if platform == null then
  null
else
  runCommand name
    {
      # AppArmor matches the real executable.
      passthru.appArmorPath = executable;
      meta.mainProgram = name;
    }
    ''
      test -x ${executable}
      mkdir -p "$out/bin"
      ln -s ${executable} "$out/bin/${name}"
    ''

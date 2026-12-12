{
  lib,
  makeSetupHook,
  file,
}:
makeSetupHook {
  name = "remove-binary-blobs-hook";
  substitutions = {
    file = lib.getExe file;
  };
  meta = {
    description = "remove binary blobs from packages";
    maintainers = with lib.maintainers; [ grimmauld ];
    license = lib.licenses.mit;
  };
} ./hook.sh

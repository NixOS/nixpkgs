{
  lib,
  qemu,
  git,
  meson,
  cacert,
  fetchurl,
}:

(qemu.override {
  hostCpuTargets = [ "e2k-linux-user" ];
  userOnly = true;
}).overrideAttrs
  (oldAttrs: {
    pname = "qemu-e2k";
    version = "1.2";

    __structuredAttrs = true;
    strictDeps = true;

    src = fetchurl {
      url = "https://dev.mcst.ru/downloads/2026-06-17/qemu-e2k.tar.gz";
      downloadToTemp = true;
      nativeBuildInputs = [
        cacert
        git
        meson
      ];

      postFetch = ''
        mkdir -p "$out"
        tar -xf "$downloadedFile" --strip-components=1 -C "$out"

        (
          cd "$out"
          for prj in subprojects/*.wrap; do
            meson subprojects download "$(basename "$prj" .wrap)"
            rm -rf "subprojects/$(basename "$prj" .wrap)/.git"
          done
        )
      '';
      recursiveHash = true;
      hash = "sha256-+AMRUpgzCbMYVpqhfEZCKJfESUe2X3DUq0Dru6ba58U=";
    };

    passthru = { };

    meta = {
      inherit (oldAttrs.meta) license platforms;
      homepage = "https://git.openelbrus.ru/mcst/qemu/";
      description = "QEMU mirror with patches for Elbrus architecture support";
      maintainers = with lib.maintainers; [ highghlow ];
      mainProgram = "qemu-e2k";
    };
  })

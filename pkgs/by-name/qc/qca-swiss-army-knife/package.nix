{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  libpciaccess,
  perl,
  pkg-config,
  python3,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qca-swiss-army-knife";
  version = "20130108-unstable-2026-12-13";

  src = fetchFromGitHub {
    owner = "qualcomm";
    repo = "qca-swiss-army-knife";
    rev = "c98e7cace89e1968faad3d4e87181ab0d6ef0446";
    hash = "sha256-uay5TNN9nqMa+0IdsrXpQ9jk8HFJJqmgihQm4D5Zy5g=";
  };

  sourceRoot = "${finalAttrs.src.name}/tools/edump";

  __structuredAttrs = true;
  strictDeps = true;

  env.NIX_CFLAGS_COMPILE = "-Wno-return-mismatch";

  nativeBuildInputs = [
    autoreconfHook
    perl
    pkg-config
    python3
  ];

  buildInputs = [ libpciaccess ];

  postPatch = ''
    chmod -R u+w ..
    patchShebangs ..
    substituteInPlace ../halregdump/Makefile ../initvals/Makefile \
      --replace-fail 'gcc ' '$(CC) '
  '';

  configureFlags = [ "CFLAGS=-std=gnu17" ];

  postBuild = ''
    make -C ../halregdump CC="$CC"
    make -C ../initvals CC="$CC"
  '';

  installPhase = ''
    runHook preInstall

    make install
    install -Dm755 ../halregdump/hal-reg-dump -t $out/bin
    install -Dm755 ../initvals/initvals -t $out/bin

    for tool in ../scripts/ath*/*; do
      install -Dm755 "$tool" -T "$out/bin/$(basename "$tool")"
    done

    install -Dm644 ../../tracing/plugins/*.py -t $out/share/qca-swiss-army-knife/tracing/plugins
    install -Dm644 ../../README ../../LICENSE -t $out/share/doc/qca-swiss-army-knife

    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Utilities for Qualcomm Atheros wireless driver development";
    homepage = "https://github.com/qualcomm/qca-swiss-army-knife";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ dmfrpro ];
    platforms = lib.platforms.linux;
  };
})

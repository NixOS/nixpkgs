{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  installShellFiles,
  perl,
  coreutils,
  gzip,
  bzip2,
  xz,
  systemd,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "logwatch";
  version = "7.15";

  src = fetchurl {
    url = "mirror://sourceforge/logwatch/logwatch-${finalAttrs.version}/logwatch-${finalAttrs.version}.tar.gz";
    hash = "sha256-WRN4PVL+AqGP15as7iM17spDyxfpE+yjPi8hHmTy/Ns=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    makeWrapper
    installShellFiles
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    base=$out/share/logwatch

    install -d $base/{dist.conf,default.conf}/{logfiles,services} $base/default.conf/html \
      $base/scripts/{logfiles,services,shared} $base/lib

    install -m644 README HOWTO-Customize-LogWatch -t $base
    install -m644 conf/*.conf -t $base/default.conf
    install -m644 conf/logfiles/* -t $base/default.conf/logfiles
    install -m644 conf/services/* -t $base/default.conf/services
    install -m644 conf/html/* -t $base/default.conf/html
    install -m755 scripts/logwatch.pl -t $base/scripts
    for d in scripts/logfiles/*; do
      install -Dm644 $d/* -t $base/$d
    done
    install -m644 scripts/shared/* -t $base/scripts/shared
    install -m644 scripts/services/* -t $base/scripts/services
    install -m644 lib/* -t $base/lib

    substituteInPlace $base/scripts/logwatch.pl \
      --replace-fail '"/usr/share/logwatch"' "\"$base\"" \
      --replace-fail '"/var/cache/logwatch"' "\$ENV{'TMPDIR'} // \"/tmp\""

    makeWrapper ${lib.getExe perl} $out/bin/logwatch \
      --add-flags $base/scripts/logwatch.pl \
      --prefix PATH : ${
        lib.makeBinPath (
          [
            coreutils
            gzip
            bzip2
            xz
          ]
          ++ lib.optional stdenv.hostPlatform.isLinux systemd
        )
      }

    installManPage logwatch.8 logwatch.conf.5 ignore.conf.5 override.conf.5

    install -Dm644 scheduler/logwatch.{service,timer} -t $out/lib/systemd/system
    substituteInPlace $out/lib/systemd/system/logwatch.service \
      --replace-fail /usr/bin/logwatch $out/bin/logwatch

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Customizable log analysis system that reports on system logs";
    homepage = "https://sourceforge.net/projects/logwatch/";
    mainProgram = "logwatch";
    license = with lib.licenses; [ mit ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ castorNova2 ];
  };
})

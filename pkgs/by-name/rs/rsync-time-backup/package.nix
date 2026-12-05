{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  bash,
  coreutils,
  findutils,
  gawk,
  gnugrep,
  gnused,
  openssh,
  procps,
  perl,
  rsync,
  writableTmpDirAsHomeHook,
  versionCheckHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rsync-time-backup";
  version = "1.1.5-unstable-2025-05-27";

  src = fetchFromGitHub {
    owner = "laurent22";
    repo = "rsync-time-backup";
    rev = "9b3ea2d41036bcebb8da4564cab35b5019a552cd";
    hash = "sha256-leIGz/DM5R4nBDqFActgs+wY6HwarOqpyCr9O3oVx/M=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  buildInputs = [ bash ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 rsync_tmbackup.sh $out/bin/rsync_tmbackup

    sed -i '1a export PATH="${
      lib.makeBinPath (
        [
          coreutils
          findutils
          gawk
          gnugrep
          gnused
          openssh
          rsync
        ]
        ++ lib.optionals stdenvNoCC.hostPlatform.isLinux [ procps ]
        ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [ perl ]
      )
    }:$PATH"' $out/bin/rsync_tmbackup

    runHook postInstall
  '';

  meta = {
    description = "Time Machine style backup with rsync";
    homepage = "https://github.com/laurent22/rsync-time-backup";
    mainProgram = "rsync_tmpbackup";
    license = with lib.licenses; [ mit ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ castorNova2 ];
  };
})

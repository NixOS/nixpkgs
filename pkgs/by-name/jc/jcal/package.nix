{
  lib,
  stdenv,
  fetchurl,
  readline,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "jcal";
  version = "0.6.0";

  src = fetchurl {
    url = "https://download.savannah.nongnu.org/releases/jcal/jcal-${finalAttrs.version}.tar.gz";
    hash = "sha256-H/MLVcKqqEg84TZ0we0IxKbMoxvKpZi9I4icF9uypBk=";
  };

  buildInputs = [ readline ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "-V";

  meta = {
    description = "Jalali calendar is a small and portable free software library to manipulate date and time in Jalali calendar system";
    homepage = "http://nongnu.org/jcal/";
    license = lib.licenses.gpl3;
    mainProgram = "jcal";
    maintainers = with lib.maintainers; [ kamadorueda ];
    platforms = lib.platforms.all;
  };
})

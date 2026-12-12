{
  fastjar,
  fetchGuixPatch,
  fetchurl,
  file,
  jikes,
  lib,
  pkg-config,
  stdenv,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "classpath";
  version = "0.93";

  src = fetchurl {
    url = "mirror://gnu/classpath/classpath-${finalAttrs.version}.tar.gz";
    sha256 = "0i99wf9xd3hw1sj2sazychb9prx8nadxh2clgvk3zlmb28v0jbfz";
  };

  patches = [
    (fetchGuixPatch "classpath-aarch64-support.patch" "0m5ashj8lqhwpswabbi1yawh7vvbaxdg5dnm9p8r4m3bcsws1rq2")
    (fetchGuixPatch "classpath-miscompilation.patch" "17nwlvhn2zlj1gbyp1vg9ydff89qw4zylawnh3wkp2zq46ngi0i5")
  ];

  nativeBuildInputs = [
    pkg-config
    jikes
    fastjar
    file # Silences a configure step
  ];

  env.NIX_CFLAGS_COMPILE = "-Wno-error=implicit-function-declaration";
  env.JAVAC = lib.getExe jikes;

  configureFlags = [
    # Most features are not needed for bootstrapping
    "--disable-gtk-peer"
    "--disable-gconf-peer"
    "--disable-plugin"
    "--disable-Werror"
    "--disable-alsa"
    "--disable-gmp"
    "--disable-dssi"
    "--disable-gjdoc"
  ];

  meta = {
    description = "Essential libraries for Java";
    homepage = "https://www.gnu.org/software/classpath/";
    maintainers = [ ];
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
  };
})

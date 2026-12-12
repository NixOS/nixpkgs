{
  classpath-bootstrap,
  ecj-bootstrap,
  ecj-javac-wrapper,
  fetchGuixPatch,
  fetchurl,
  jamvm-1-bootstrap,
  lib,
}:
classpath-bootstrap.overrideAttrs (oldAttrs: {
  version = "0.99";
  src = fetchurl {
    url = "mirror://gnu/classpath/classpath-0.99.tar.gz";
    sha256 = "1j7cby4k66f1nvckm48xcmh352b1d1b33qk7l6hi7dp9i9zjjagr";
  };

  patches = [
    # Classpath patches from Guix
    # https://codeberg.org/guix/guix/src/commit/fccd7554669ed49178948c75b9e5bbdc8d7265ad/gnu/packages/patches/
    (fetchGuixPatch "classpath-aarch64-support.patch" "0m5ashj8lqhwpswabbi1yawh7vvbaxdg5dnm9p8r4m3bcsws1rq2")
  ];

  env = oldAttrs.env // {
    JAVAC = lib.getExe ecj-javac-wrapper;
    JAVA = lib.getExe jamvm-1-bootstrap;
    GCJ_JAVAC_TRUE = "no";
    ac_cv_prog_java_works = "yes";
  };

  configureFlags = [
    "--with-ecj-jar=${ecj-bootstrap}/share/java/ecj-bootstrap.jar"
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
})

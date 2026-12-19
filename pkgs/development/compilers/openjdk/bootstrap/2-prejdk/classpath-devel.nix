{
  autoreconfHook,
  classpath,
  classpath-bootstrap,
  ecj-bootstrap,
  ecj-javac-wrapper,
  fetchgit,
  fetchGuixPatch,
  gettext,
  jamvm-1-bootstrap,
  lib,
  libtool,
  texinfo,
}:
let
  srcRev = "e7c13ee0cf2005206fbec0eca677f8cf66d5a103";
in
classpath-bootstrap.overrideAttrs (oldAttrs: {
  version = "0.99-unstable-e7c13ee";
  src = fetchgit {
    url = "https://git.savannah.gnu.org/git/classpath.git";
    rev = srcRev;
    hash = "sha256-hEdXkMAcQDGK7uylusK48xk2Z1Ai6PFuFWJwbg7nWew=";
  };

  patches = [
    (fetchGuixPatch "classpath-aarch64-support.patch" "0m5ashj8lqhwpswabbi1yawh7vvbaxdg5dnm9p8r4m3bcsws1rq2")
  ];

  postPatch = ''
    # ECJ 3.2.2 rejects @Override on interface methods
    find java -name "*.java" -exec sed -i 's/@Override//g' {} +
  '';

  nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [
    autoreconfHook
    gettext
    libtool
    texinfo
  ];

  env = oldAttrs.env // {
    JAVAC = lib.getExe ecj-javac-wrapper;
    JAVA = lib.getExe jamvm-1-bootstrap;
    GCJ_JAVAC_TRUE = "no";
    ac_cv_prog_java_works = "yes";
  };

  configureFlags = [
    "--with-ecj-jar=${ecj-bootstrap}/share/java/ecj-bootstrap.jar"
    "--with-javac=${lib.getExe ecj-javac-wrapper}"
    "--with-javah=${lib.getExe' classpath "gjavah"}"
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

  preBuild = ''
    makeFlagsArray+=("JAVAC_MEM_OPT=-J-Xms512M -J-Xmx768M")
  '';

  postInstall = (oldAttrs.postInstall or "") + ''
    make install-data
  '';
})

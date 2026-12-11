{
  buildPecl,
  lib,
  php,
  pcre2,
}:

buildPecl {
  pname = "protobuf";

<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.36.2";
  sha256 = "sha256-8KF8Z94p3w+w5SFaOB35sVUSXhrOYlLdYXvxa0GU3Vs=";
=======
<<<<<<< HEAD
  version = "5.36.2";
  sha256 = "sha256-8KF8Z94p3w+w5SFaOB35sVUSXhrOYlLdYXvxa0GU3Vs=";
=======
  version = "5.37.0";
  sha256 = "sha256-4i8nEN1gu98Ag9Gc5+N34i7Qu29yCi9ojk6Uqyz+0DI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.37.0";
  sha256 = "sha256-4i8nEN1gu98Ag9Gc5+N34i7Qu29yCi9ojk6Uqyz+0DI=";
=======
  version = "5.36.2";
  sha256 = "sha256-8KF8Z94p3w+w5SFaOB35sVUSXhrOYlLdYXvxa0GU3Vs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  buildInputs = [ pcre2 ];

  meta = {
    broken = lib.versionAtLeast php.version "8.6";
    description = "Google's language-neutral, platform-neutral, extensible mechanism for serializing structured data";
    license = lib.licenses.bsd3;
    homepage = "https://developers.google.com/protocol-buffers/";
    teams = [ lib.teams.php ];
  };
}

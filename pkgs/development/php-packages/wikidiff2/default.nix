{
  lib,
  buildPecl,
  fetchFromGitHub,
  pkg-config,
  libthai,
}:

buildPecl (finalAttrs: {
  pname = "wikidiff2";
  version = "1.14.3";

  src = fetchFromGitHub {
    owner = "wikimedia";
    repo = "mediawiki-php-wikidiff2";
    tag = finalAttrs.version;
    hash = "sha256-/aZHLbTclFZ9uAzDh262nNDrivGSsA9qI1NrUGB34Qw=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ libthai ];

  meta = {
    description = "PHP extension which formats changes between two input texts, producing HTML or JSON";
    license = lib.licenses.gpl2;
    homepage = "https://www.mediawiki.org/wiki/Wikidiff2";
    maintainers = with lib.maintainers; [ georgyo ];
  };
})

{
  fetchFromGitHub,
  fetchpatch2,
  lib,
  libkrb5,
  mkNginxPlugin,
}:

mkNginxPlugin (finalAttrs: {
  pname = "spnego-http-auth";
  version = "1.1.4";

  src = fetchFromGitHub {
    owner = "stnoonan";
    repo = "spnego-http-auth-nginx-module";
    rev = "v${finalAttrs.version}";
    hash = "sha256-bcLsSLzItq2uwmtcVZ++n0wMgrkaxUDNqpYoJC3u8Ao=";
  };

  patches = [
    # Backport regressions in v1.1.4
    (fetchpatch2 {
      url = "https://github.com/stnoonan/spnego-http-auth-nginx-module/commit/86baff9ad39295d82adf5dfab86605637ed3d39d.patch?full_index=1";
      hash = "sha256-gtzu6YDMmJXtV8foM+iy/F+1Rm2dUd5OwWSn7JwfiW4=";
    })
  ];

  buildInputs = [ libkrb5 ];

  meta = {
    description = "SPNEGO HTTP Authentication Module";
    homepage = "https://github.com/stnoonan/spnego-http-auth-nginx-module";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [
      de11n
      despsyched
    ];
  };
})

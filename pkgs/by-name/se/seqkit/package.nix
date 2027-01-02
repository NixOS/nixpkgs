{
  lib,
  fetchFromGitHub,
  buildGoModule,
}:

buildGoModule (finalAttrs: {
  pname = "seqkit";
  version = "2.15.0";

  src = fetchFromGitHub {
    owner = "shenwei356";
    repo = "seqkit";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-G7q6xNeXcJ6/YCGWGgaO7KjLlyTLkuWu2Y4ksYPLJnE=";
  };

  vendorHash = "sha256-aVqGop4GbH1WQT/nf07BoMilvLn7iyI92MXDZOSwg6c=";

  meta = {
    description = "Cross-platform and ultrafast toolkit for FASTA/Q file manipulation";
    homepage = "https://github.com/shenwei356/seqkit";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ bzizou ];
  };
})

{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ejson";
  version = "1.7.0";

  src = fetchFromGitHub {
    owner = "Shopify";
    repo = "ejson";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-fLpzCVuTLwZ9QHIZpeMtmtmSScn8weD4YJr14epzCzQ=";
  };

  vendorHash = "sha256-JYuEr8bTZ06XnF/9I9XHmYB46F9OIYTjmeGIJ82OAzw=";

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "Small library to manage encrypted secrets using asymmetric encryption";
    mainProgram = "ejson";
    license = lib.licenses.mit;
    homepage = "https://github.com/Shopify/ejson";
  };
})

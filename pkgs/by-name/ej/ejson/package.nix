{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ejson";
  version = "1.7.2";

  src = fetchFromGitHub {
    owner = "Shopify";
    repo = "ejson";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-jQ9jGEPNE7cXiV/yvag8d4HtP5JK6rhVG1U+3nwoW8k=";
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

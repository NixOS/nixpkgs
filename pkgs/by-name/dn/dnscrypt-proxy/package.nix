{
  lib,
  buildGoModule,
  fetchFromGitHub,
  fetchpatch,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "dnscrypt-proxy";
  version = "2.1.22";

  __darwinAllowLocalNetworking = true;

  vendorHash = null;

  src = fetchFromGitHub {
    owner = "DNSCrypt";
    repo = "dnscrypt-proxy";
    rev = finalAttrs.version;
    hash = "sha256-3iW+DVsd4/BtahRaUsSJF9xEH6kPvxXxT6cPrwupUA4=";
  };

  patches = [
    (fetchpatch {
      url = "https://gitlab.archlinux.org/archlinux/packaging/packages/dnscrypt-proxy/-/raw/0589dd15bbc273b4f3340a9d4fa723dfa4b762f6/0001-Make-configuration-file-hierarchy-compliant.patch";
      hash = "sha256-acq1U6weRDgn5l4nfnOMWjlOBV0d80Dk07J9lQKpG0w=";
    })
  ];

  postInstall = ''
    mkdir -p $out/etc/dnscrypt-proxy
    cp dnscrypt-proxy/example-dnscrypt-proxy.toml $out/etc/dnscrypt-proxy/dnscrypt-proxy.toml
  '';

  passthru.tests = { inherit (nixosTests) dnscrypt-proxy; };

  meta = {
    changelog = "https://github.com/DNSCrypt/dnscrypt-proxy/blob/${finalAttrs.version}/ChangeLog";
    description = "Tool that provides secure DNS resolution";
    license = lib.licenses.isc;
    homepage = "https://dnscrypt.info/";
    maintainers = with lib.maintainers; [
      atemu
      magicquark
      waynr
    ];
    mainProgram = "dnscrypt-proxy";
    platforms = with lib.platforms; unix;
  };
})

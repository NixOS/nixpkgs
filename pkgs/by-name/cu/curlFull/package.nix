{
  curl,
  stdenv,
  ...
}@args:

curl.override (
  {
    c-aresSupport = true;
    ldapSupport = true;
    gsaslSupport = true;
    scpSupport = !stdenv.hostPlatform.isSunOS && !stdenv.hostPlatform.isCygwin;
  }
  // removeAttrs args [ "curl" ]
)

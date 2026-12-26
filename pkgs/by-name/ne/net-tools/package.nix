{
  stdenv,
  nettools,
  unixtools,
}:

# some platforms refer back to this from unixtools, so this is needed to
# break the cycle
if stdenv.hostPlatform.isLinux || stdenv.hostPlatform.isCygwin then
  nettools
else
  unixtools.net-tools

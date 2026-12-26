{
  lib,
  stdenv,
  fetchFromGitHub,
  netcdf,
  hdf5,
  curl,
  gfortran,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "netcdf-fortran";
  version = "4.4.5";

  src = fetchFromGitHub {
    owner = "Unidata";
    repo = "netcdf-fortran";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-nC93NcA4VJbrqaLwyhjP10j/t6rQSYcAzKBxclpZVe0=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ gfortran ];
  buildInputs = [
    netcdf
    hdf5
    curl
  ];

  doCheck = true;

  env = {
    FFLAGS = toString [ "-std=legacy" ];
    FCFLAGS = toString [ "-std=legacy" ];
  };

  # nf-config runs on the build platform
  postFixup = ''
    patchShebangs --build $out/bin/nf-config
  '';

  meta = {
    description = "Fortran API to manipulate netcdf files";
    mainProgram = "nf-config";
    homepage = "https://www.unidata.ucar.edu/software/netcdf/";
    license = lib.licenses.free;
    maintainers = [ lib.maintainers.bzizou ];
    platforms = lib.platforms.unix;
  };
})

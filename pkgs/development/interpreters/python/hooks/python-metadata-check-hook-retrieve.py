from importlib.metadata import PackageNotFoundError, distributions, version
from sys import argv, exit, stderr


pname = argv[1]
sitePackages = argv[2]

try:
    print(version(pname))
except PackageNotFoundError as e:
    print(e, file=stderr)
    installed = sorted(
        (dist.metadata.get("Name") or "<unnamed>", dist.version)
        for dist in distributions(path=[sitePackages])
    )

    if installed:
        print("The following distributions were installed instead:", file=stderr)
        for name, dist_version in installed:
            print(f"  {name} {dist_version}", file=stderr)

    print("This usually means that the derivation's pname does not correspond to the project name, as found on PyPI, in pyproject.toml, or in setup.{py,cfg}.", file=stderr)
    print("Use the normalized name for the derivation's pname and its attribute name in python3Packages.", file=stderr)
    print("See https://packaging.python.org/en/latest/specifications/name-normalization/.", file=stderr)
    exit(1)

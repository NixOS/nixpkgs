import re
import sys
import tarfile
from collections import defaultdict
from pathlib import Path, PurePosixPath


SOURCE_DIRECTORIES = {"applications", "modules", "src"}
SOURCE_SUFFIXES = {
    ".c", ".cc", ".cpp", ".cxx", ".cver",
    ".h", ".hh", ".hpp", ".hxx",
    ".i", ".inl",
    ".tcc", ".txx",
    ".l", ".y",
}
DIRECTORY_RENAMES = {
    name: f"Foam{name}"
    for name in (
        "BasicChemistryModel",
        "CombustionModel",
        "InterfaceCompositionModel",
        "LduMatrix",
        "LeastSquaresGrad",
        "PrimitivePatch",
        "Reactions",
        "Tensor2D",
    )
}

# The tensor tests also install executables whose names differ only by case.
TENSOR_TEST_RENAMES = {
    "Test-Tensor2D": "Test-FoamTensor2D",
    "Test-Tensor2D.C": "Test-FoamTensor2D.C",
}

# This case uses two distinct field names, B and b, at runtime as well.
UNSUPPORTED_TUTORIAL = PurePosixPath(
    "tutorials/combustion/PDRFoam/flamePropagationWithObstacles"
)


def find_file_renames(paths):
    # Clang searches several lnInclude directories. Case-only spellings can
    # shadow each other there even when they are in distinct source trees.
    spellings_by_name = defaultdict(set)
    for path in paths:
        if (
            not path.parts
            or path.parts[0] not in SOURCE_DIRECTORIES
            or path.suffix.casefold() not in SOURCE_SUFFIXES
        ):
            continue

        name = path.name
        spellings_by_name[name.casefold()].add(name)

    # The last spelling in sorted order keeps its original name.
    names_to_rename = []
    for spellings in spellings_by_name.values():
        sorted_spellings = sorted(spellings)
        names_to_rename.extend(sorted_spellings[:-1])

    file_renames = TENSOR_TEST_RENAMES.copy()
    used_names = set(spellings_by_name)

    for name in names_to_rename:
        new_name = file_renames.get(name, f"Foam{name}")
        folded_name = new_name.casefold()

        if folded_name in used_names:
            raise ValueError(f"Cannot rename {name}: {new_name} is already used")

        used_names.add(folded_name)
        file_renames[name] = new_name

    return file_renames


def rename_path(path, path_renames):
    return "/".join(path_renames.get(part, part) for part in path.split("/"))


def renamed_members(entries, path_renames):
    used_paths = set()
    for member, relative_path in entries:
        if (
            not relative_path.parts
            or relative_path.is_relative_to(UNSUPPORTED_TUTORIAL)
        ):
            continue

        name = rename_path(relative_path.as_posix(), path_renames)
        folded_name = name.casefold()

        if folded_name in used_paths:
            raise ValueError(f"Case-insensitive source path collision: {name}")
        used_paths.add(folded_name)

        link_target = rename_path(member.linkname, path_renames)
        if member.islnk():
            # Hard-link targets include the archive's top-level directory.
            link_target = link_target.split("/", 1)[1]
        yield member.replace(name=name, linkname=link_target)


def rewrite_references(source_files, file_renames, path_renames):
    file_pattern = "(?:" + "|".join(map(re.escape, file_renames)) + ")"
    directory_pattern = "(?:" + "|".join(map(re.escape, DIRECTORY_RENAMES)) + ")"
    name_character = r"[\w.+-]"

    reference_patterns = [
        # Match the entire token-pasted fragment, such as ## Cloud.H, to preserve it.
        rf"##(?:[ \t]|\\\r?\n)*{file_pattern}(?!{name_character})",

        # File names can stand alone, for example in #include directives.
        rf"(?<!{name_character}){file_pattern}(?!{name_character})",

        # A slash distinguishes directory names from ordinary C++ identifiers.
        rf"(?<!{name_character}){directory_pattern}(?=/)",
        rf"(?<=/){directory_pattern}(?!{name_character})",
    ]
    references = re.compile("|".join(reference_patterns).encode())
    replacements = {
        name.encode(): new_name.encode() for name, new_name in path_renames.items()
    }

    for path in source_files:
        original = path.read_bytes()
        if b"\0" in original:
            continue

        updated = references.sub(
            lambda match: replacements.get(match[0], match[0]), original
        )
        if updated != original:
            path.write_bytes(updated)


def unpack(archive_path, destination):
    with tarfile.open(archive_path, "r:gz") as archive:
        entries = []
        for member in archive.getmembers():
            # Strip the archive's top-level directory from each path.
            parts = PurePosixPath(member.name).parts
            entries.append((member, PurePosixPath(*parts[1:])))

        file_renames = find_file_renames(
            path for member, path in entries if not member.isdir()
        )
        path_renames = file_renames | DIRECTORY_RENAMES
        # Check for path collisions before writing any files.
        members = list(renamed_members(entries, path_renames))
        archive.extractall(destination, members, filter="data")

    source_files = (destination / member.name for member in members if member.isfile())
    rewrite_references(source_files, file_renames, path_renames)


if __name__ == "__main__":
    unpack(sys.argv[1], Path(sys.argv[2]))

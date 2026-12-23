"""Prepare checkout and generated artifact inputs for the Jekyll build."""

import os
import re
import shutil
from pathlib import Path


def directory_inside(root, value):
    """Resolve an existing directory relative to the checkout."""
    path = (root / value).resolve()
    if "\n" in str(path) or "\r" in str(path):
        raise SystemExit("A directory path cannot contain line breaks")
    if not path.is_relative_to(root) or not path.is_dir():
        raise SystemExit(f"Not a directory inside the checkout: {value!r}")
    return path


def configuration_paths(checkout, config_files):
    """Resolve the caller's Jekyll configuration files in their declared order."""
    paths = []
    for name in filter(None, map(str.strip, config_files.split(","))):
        if name.startswith("profile:"):
            profile = name.removeprefix("profile:")
            if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", profile):
                raise SystemExit(f"Invalid profile name: {profile!r}")
            path = Path(__file__).resolve().parents[1] / "profiles" / f"{profile}.yml"
            if not path.is_file() or path.is_symlink():
                raise SystemExit(f"Unknown Jackal profile: {profile!r}")
            paths.append(str(path))
            continue
        path = (checkout / name).resolve()
        if not path.is_relative_to(checkout) or not path.is_file() or "\n" in str(path) or "\r" in str(path):
            raise SystemExit(f"Not a config file inside the checkout: {name!r}")
        paths.append(str(path))
    return ",".join(paths)


def overlay_generated(source, generated):
    """Copy generated regular files into the site's source tree."""
    entries = list(generated.rglob("*"))
    for entry in entries:
        relative = entry.relative_to(generated)
        target = (source / relative).resolve()
        if entry.is_symlink() or not target.is_relative_to(source):
            raise SystemExit(f"Unsupported generated path: {relative}")
        target_parts = target.relative_to(source).parts
        if ".git" in relative.parts or ".git" in target_parts:
            raise SystemExit(f"Unsupported generated path: {relative}")
    shutil.copytree(generated, source, dirs_exist_ok=True)


def unpack_generated(generated, archive_name, destination):
    """Extract a supported archive from the root of the downloaded artifact."""
    if Path(archive_name).name != archive_name:
        raise SystemExit("extract_archive must be a filename")
    archive = generated / archive_name
    if not archive.is_file() or archive.is_symlink():
        raise SystemExit("Archive not found at the artifact root")
    if archive.suffix.lower() == ".zip":
        shutil.unpack_archive(archive, destination, format="zip")
    elif archive.name.endswith((".tar", ".tar.gz", ".tgz")):
        shutil.unpack_archive(archive, destination, filter="data")
    else:
        raise SystemExit("extract_archive must use ZIP, TAR or TAR.GZ")
    return destination


def main():
    """Validate paths and optionally unpack and overlay a same-run artifact."""
    checkout = (Path(os.environ["GITHUB_WORKSPACE"]) / "project").resolve()
    source = directory_inside(checkout, os.environ["SITE_SOURCE"])
    archive_name = os.environ["EXTRACT_ARCHIVE"]
    temp = Path(os.environ["RUNNER_TEMP"])

    if os.environ["SITE_ARTIFACT"]:
        generated = temp / "jackal-generated"
        if archive_name:
            generated = unpack_generated(generated, archive_name, temp / "jackal-extracted")
        overlay_generated(source, generated)
    elif archive_name:
        raise SystemExit("extract_archive requires site_artifact")

    config_files = configuration_paths(checkout, os.environ["CONFIG_FILES"])
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
        output.write(f"source_dir={source}\nconfig_files={config_files}\n")


if __name__ == "__main__":
    main()

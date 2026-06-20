import json
import os
import sys
import tomllib

import pyright


def main() -> int:
    # Real workspace root, passed by the sh_test after resolving the marker symlink.
    root = sys.argv[1]

    with open(os.path.join(root, "pyproject.toml"), "rb") as pyproject_file:
        config = tomllib.load(pyproject_file)["tool"]["pyright"]

    # pyright "include" must be relative to the project root; pass the real source
    # dir as a positional arg instead (absolute is allowed there).
    config.pop("include", None)
    base_extra_paths = [
        os.path.join(root, path) for path in config.get("extraPaths", [])
    ]
    # sys.path holds the bazel-provided dependency site-packages so pyright can
    # resolve third-party imports such as typer.
    config["extraPaths"] = list(
        dict.fromkeys(
            base_extra_paths + [p for p in sys.path if p and os.path.isdir(p)]
        )
    )

    config_path = os.path.abspath("pyrightconfig.generated.json")
    with open(config_path, "w", encoding="utf-8") as config_file:
        json.dump(config, config_file)

    return pyright.run("-p", config_path, os.path.join(root, "py")).returncode


if __name__ == "__main__":
    sys.exit(main())

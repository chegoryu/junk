import faulthandler
import pathlib
import signal
import sys

import pytest


def _prioritize_workspace_root() -> None:
    # rules_python orders pip site-packages before the workspace runfiles root, so a
    # pip module shadows a first-party package of the same name. pytest bundles a
    # legacy py.py shim that collides with our top-level py package, so move the
    # workspace root to the front of sys.path and drop the already-imported shim so
    # first-party packages win.
    for index, path in enumerate(sys.path):
        if path.endswith("/_main"):
            sys.path.insert(0, sys.path.pop(index))
            break

    for name in [
        module for module in sys.modules if module == "py" or module.startswith("py.")
    ]:
        del sys.modules[name]


class _ImportPlugin:
    def pytest_collect_directory(
        self, path: pathlib.Path, parent: pytest.Collector
    ) -> pytest.Collector:
        # Under bazel, pytest runs with the runfiles root as cwd and otherwise walks
        # up the tree importing __init__.py files from paths that drop the repo-root
        # prefix. This hook disables that directory-collection logic.
        return pytest.Dir.from_parent(parent, path=path)


def main() -> int:
    _prioritize_workspace_root()

    return pytest.main(sys.argv[1:], plugins=[_ImportPlugin()])


if __name__ == "__main__":
    faulthandler.enable()
    faulthandler.register(signal.SIGINT)

    raise SystemExit(main())

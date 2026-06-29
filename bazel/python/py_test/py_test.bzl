"""Wrapper around py_test that adds a pytest_main flag."""

load("@rules_python//python:defs.bzl", native_py_test = "py_test")

def py_test(name, pytest_main = False, **kwargs):
    """py_test with optional pytest runner support.

    Args:
        name: Target name.
        pytest_main: If true, runs the test sources through pytest.
        **kwargs: Passed through to the underlying py_test.
    """
    if not pytest_main:
        native_py_test(name = name, **kwargs)
        return

    data = kwargs.get("data", [])
    data.append(Label("//:pyproject.toml"))
    kwargs["data"] = data

    deps = kwargs.get("deps", [])
    deps.append(Label("@pypi//pytest"))
    kwargs["deps"] = deps

    runner = Label("//bazel/python/py_test:pytest_main.py")
    srcs = list(kwargs.get("srcs", []))
    if runner not in srcs:
        srcs.append(runner)
    kwargs["srcs"] = srcs
    kwargs["main"] = "pytest_main.py"

    native_py_test(name = name, **kwargs)

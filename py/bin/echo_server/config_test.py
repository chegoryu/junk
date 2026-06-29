import json
import tempfile

from py.bin.echo_server.config import load_config


def test_load_config() -> None:
    with tempfile.NamedTemporaryFile("w", suffix=".json") as config_file:
        json.dump({"port": 1234}, config_file)
        config_file.flush()

        config = load_config(config_file.name)

    assert config.port == 1234

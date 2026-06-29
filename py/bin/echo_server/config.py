import json
from dataclasses import dataclass


@dataclass
class Config:
    port: int


def load_config(config_path: str) -> Config:
    with open(config_path) as config_file:
        config_data = json.load(config_file)

    return Config(port=int(config_data["port"]))

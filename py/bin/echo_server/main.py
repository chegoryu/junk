from typing import Annotated

import typer
import uvicorn

from py.bin.echo_server.config import load_config
from py.bin.echo_server.handlers import create_app


def main(
    config: Annotated[str, typer.Option("--config", "-c")] = "config.json",
) -> None:
    loaded_config = load_config(config)
    uvicorn.run(create_app(), host="0.0.0.0", port=loaded_config.port)


if __name__ == "__main__":
    typer.run(main)

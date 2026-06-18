import typer

from py.bin.get_mult.get_mult import get_mult


def main(a: int, b: int) -> None:
    print(f"Mult: {get_mult(a, b)}")


if __name__ == "__main__":
    typer.run(main)

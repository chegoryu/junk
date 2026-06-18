import typer

from py.bin.get_sum.get_sum import get_sum


def main(a: int, b: int) -> None:
    print(f"Sum: {get_sum(a, b)}")


if __name__ == "__main__":
    typer.run(main)

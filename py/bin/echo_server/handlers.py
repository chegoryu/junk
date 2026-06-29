from fastapi import FastAPI, Request, Response

from py.lib.build_info.build_info import PROGRAM_VERSION


def format_headers(headers: list[tuple[str, str]]) -> str:
    sorted_headers = sorted(headers, key=lambda header: (header[0].lower(), header[1]))

    return "".join(f"{name.lower()}: {value}\n" for name, value in sorted_headers)


def create_app() -> FastAPI:
    app = FastAPI()

    @app.get("/ping")
    def ping() -> Response:
        return Response("pong\n", media_type="text/plain")

    @app.get("/version")
    def version() -> Response:
        return Response(f"{PROGRAM_VERSION}\n", media_type="text/plain")

    @app.get("/headers")
    def headers(request: Request) -> Response:
        return Response(
            format_headers(list(request.headers.items())), media_type="text/plain"
        )

    return app

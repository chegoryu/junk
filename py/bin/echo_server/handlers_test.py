import httpx
from fastapi.testclient import TestClient

from py.bin.echo_server.handlers import create_app, format_headers
from py.lib.build_info.build_info import PROGRAM_VERSION


def test_format_headers_empty() -> None:
    assert format_headers([]) == ""


def test_format_headers_single() -> None:
    assert format_headers([("Header", "Value")]) == "header: Value\n"


def test_format_headers_same_name_sorted_by_value() -> None:
    assert (
        format_headers(
            [("Header", "Value2"), ("Header", "Value1"), ("Header", "Value3")]
        )
        == "header: Value1\nheader: Value2\nheader: Value3\n"
    )


def test_format_headers_name_case_insensitive_then_value() -> None:
    assert format_headers(
        [
            ("Header2", "Header2Value2"),
            ("Header2", "Header2Value1"),
            ("Header2", "Header2Value3"),
            ("Header1", "Header1Value2"),
            ("Header1", "Header1Value1"),
            ("ZYXLastHeader", "AAFirstValue"),
            ("OtherHeader", "SomeValue"),
        ]
    ) == (
        "header1: Header1Value1\n"
        "header1: Header1Value2\n"
        "header2: Header2Value1\n"
        "header2: Header2Value2\n"
        "header2: Header2Value3\n"
        "otherheader: SomeValue\n"
        "zyxlastheader: AAFirstValue\n"
    )


def test_format_headers_host() -> None:
    assert (
        format_headers([("host", "somehost.com:1234")]) == "host: somehost.com:1234\n"
    )


def test_format_headers_same_name_values_byte_order() -> None:
    assert format_headers(
        [
            ("Header", "aHeaderValue"),
            ("Header", "BHeaderValue"),
            ("Header", "cHeaderValue"),
            ("Header", "DHeaderValue"),
        ]
    ) == (
        "header: BHeaderValue\nheader: DHeaderValue\nheader: aHeaderValue\nheader: cHeaderValue\n"
    )


def test_ping() -> None:
    response: httpx.Response = TestClient(create_app()).get("/ping")

    assert response.status_code == 200
    assert response.text == "pong\n"


def test_version() -> None:
    response: httpx.Response = TestClient(create_app()).get("/version")

    assert response.status_code == 200
    assert response.text == f"{PROGRAM_VERSION}\n"


def test_missing() -> None:
    response: httpx.Response = TestClient(create_app()).get("/nope")

    assert response.status_code == 404

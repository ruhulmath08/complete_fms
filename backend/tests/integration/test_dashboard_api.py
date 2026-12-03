from __future__ import annotations

import io
from datetime import UTC, date, datetime, timedelta
from decimal import Decimal
from zoneinfo import ZoneInfo

from fastapi.testclient import TestClient

from app.modules.dashboard.domain.rules import eggs_per_day
from tests.conftest import signup_owner


def _auth_headers(
    client: TestClient,
    sample_image: tuple[str, io.BytesIO, str],
) -> dict[str, str]:
    assert signup_owner(client, sample_image).status_code == 201
    tokens = client.post(
        "/api/v1/auth/signin",
        json={"email": "owner@example.com", "password": "Password1"},
    )
    assert tokens.status_code == 200
    return {"Authorization": f"Bearer {tokens.json()['access_token']}"}


def test_dashboard_aggregates_and_future_date_rejected(
    client: TestClient, sample_image: tuple[str, io.BytesIO, str]
) -> None:
    headers = _auth_headers(client, sample_image)
    today = date.today()
    week_start = today - timedelta(days=today.weekday())

    client.post(
        "/api/v1/ledger-entries",
        headers=headers,
        json={
            "entry_type": "income",
            "occurred_at": week_start.isoformat(),
            "category": "product_sale",
            "amount": "100.00",
        },
    )
    client.post(
        "/api/v1/ledger-entries",
        headers=headers,
        json={
            "entry_type": "expense",
            "occurred_at": week_start.isoformat(),
            "category": "utilities",
            "amount": "40.00",
        },
    )

    ok = client.get(
        "/api/v1/dashboard/aggregates",
        headers=headers,
        params={
            "from": week_start.isoformat(),
            "to": today.isoformat(),
            "grain": "week",
        },
    )
    assert ok.status_code == 200, ok.text
    body = ok.json()
    assert body["grain"] == "week"
    assert body["timezone"] == "Asia/Dhaka"
    assert "egg_production" in body["series"]
    assert "hen_headcount" not in body["series"]
    assert "milk" in body["series"]
    assert "cow_production" in body["series"]
    assert "expenses_cost" in body["series"]
    assert "income" in body["series"]
    egg_point = body["series"]["egg_production"][0]
    assert set(egg_point) == {"date", "hen_count", "egg_count"}
    assert egg_point["hen_count"] == 0
    assert egg_point["egg_count"] == 0
    assert body["series"]["income"][0]["value"] == "100.00"
    assert body["series"]["expenses_cost"][0]["value"] == "40.00"

    future = client.get(
        "/api/v1/dashboard/aggregates",
        headers=headers,
        params={
            "from": week_start.isoformat(),
            "to": (today + timedelta(days=1)).isoformat(),
            "grain": "day",
        },
    )
    assert future.status_code == 422
    assert future.json()["code"] == "FUTURE_DATE_NOT_ALLOWED"


def _create_group(
    client: TestClient,
    headers: dict[str, str],
    *,
    poultry_type: str,
    name: str,
    bird_count: int,
) -> dict:
    response = client.post(
        "/api/v1/poultry-groups",
        headers=headers,
        json={
            "poultry_type": poultry_type,
            "name": name,
            "bird_count": bird_count,
            "acquired_by": "born_on_farm",
        },
    )
    assert response.status_code == 201, response.text
    return response.json()


def test_dashboard_egg_graph_is_laying_bird_snapshot(
    client: TestClient, sample_image: tuple[str, io.BytesIO, str]
) -> None:
    headers = _auth_headers(client, sample_image)
    layer = _create_group(
        client, headers, poultry_type="layer", name="Layers", bird_count=40
    )
    _create_group(client, headers, poultry_type="local", name="Local", bird_count=10)
    _create_group(client, headers, poultry_type="duck", name="Ducks", bird_count=25)
    _create_group(
        client, headers, poultry_type="broiler", name="Broilers", bird_count=30
    )
    archived = _create_group(
        client, headers, poultry_type="layer", name="Old layers", bird_count=15
    )
    archived_response = client.post(
        f"/api/v1/poultry-groups/{archived['id']}/archive",
        headers=headers,
    )
    assert archived_response.status_code == 200, archived_response.text

    today = datetime.now(ZoneInfo("Asia/Dhaka")).date()
    yesterday = today - timedelta(days=1)
    produced_at = datetime(
        today.year, today.month, today.day, 8, 0, tzinfo=UTC
    ).isoformat()
    eggs = client.post(
        f"/api/v1/poultry-groups/{layer['id']}/egg-productions",
        headers=headers,
        json={
            "produced_at": produced_at,
            "quantity": "12",
            "unit": "pcs",
            "price_per_unit": "10.00",
        },
    )
    assert eggs.status_code == 201, eggs.text

    ok = client.get(
        "/api/v1/dashboard/aggregates",
        headers=headers,
        params={
            "from": yesterday.isoformat(),
            "to": today.isoformat(),
            "grain": "day",
        },
    )
    assert ok.status_code == 200, ok.text
    body = ok.json()
    series = body["series"]
    assert "hen_headcount" not in series
    for key in (
        "egg_production",
        "milk",
        "cow_production",
        "expenses_cost",
        "income",
    ):
        assert key in series
    eggs = series["egg_production"]
    assert len(eggs) == 2
    assert [point["hen_count"] for point in eggs] == [75, 75]
    eggs_by_day = {point["date"]: point["egg_count"] for point in eggs}
    assert eggs_by_day[today.isoformat()] == 12
    assert eggs_by_day[yesterday.isoformat()] == 0
    assert series["milk"][0]["bucket_start"]
    assert "value" in series["milk"][0]

    signed_up = signup_owner(
        client,
        sample_image,
        email="other@example.com",
        phone="+8801711111112",
    )
    assert signed_up.status_code == 201, signed_up.text
    other_tokens = client.post(
        "/api/v1/auth/signin",
        json={"email": "other@example.com", "password": "Password1"},
    )
    assert other_tokens.status_code == 200
    other = {"Authorization": f"Bearer {other_tokens.json()['access_token']}"}
    _create_group(
        client, other, poultry_type="broiler", name="Other broilers", bird_count=30
    )
    other_body = client.get(
        "/api/v1/dashboard/aggregates",
        headers=other,
        params={"from": today.isoformat(), "to": today.isoformat(), "grain": "day"},
    )
    assert other_body.status_code == 200, other_body.text
    other_series = other_body.json()["series"]
    assert "hen_headcount" not in other_series
    assert other_series["egg_production"][0]["hen_count"] == 0
    assert other_series["egg_production"][0]["egg_count"] == 0


def test_dashboard_month_bucket_is_daily_average(
    client: TestClient, sample_image: tuple[str, io.BytesIO, str]
) -> None:
    headers = _auth_headers(client, sample_image)
    layer = _create_group(
        client, headers, poultry_type="layer", name="Layers", bird_count=40
    )
    _create_group(client, headers, poultry_type="local", name="Local", bird_count=10)
    _create_group(client, headers, poultry_type="duck", name="Ducks", bird_count=25)
    _create_group(
        client, headers, poultry_type="broiler", name="Broilers", bird_count=30
    )
    today = datetime.now(ZoneInfo("Asia/Dhaka")).date()
    month_start = today.replace(day=1)
    produced_at = datetime(
        today.year, today.month, today.day, 8, 0, tzinfo=UTC
    ).isoformat()
    eggs = client.post(
        f"/api/v1/poultry-groups/{layer['id']}/egg-productions",
        headers=headers,
        json={
            "produced_at": produced_at,
            "quantity": "12",
            "unit": "pcs",
            "price_per_unit": "10.00",
        },
    )
    assert eggs.status_code == 201, eggs.text

    ok = client.get(
        "/api/v1/dashboard/aggregates",
        headers=headers,
        params={
            "from": month_start.isoformat(),
            "to": today.isoformat(),
            "grain": "month",
        },
    )
    assert ok.status_code == 200, ok.text
    points = ok.json()["series"]["egg_production"]
    assert len(points) == 1
    point = points[0]
    assert point["date"] == month_start.isoformat()
    assert point["hen_count"] == 75
    assert point["egg_count"] == eggs_per_day(Decimal("12"), today.day)
    if today.day > 1:
        assert point["egg_count"] != 12


def test_ledger_series_zero_filled(
    client: TestClient, sample_image: tuple[str, io.BytesIO, str]
) -> None:
    headers = _auth_headers(client, sample_image)
    today = date.today()
    start = today - timedelta(days=2)

    client.post(
        "/api/v1/ledger-entries",
        headers=headers,
        json={
            "entry_type": "income",
            "occurred_at": start.isoformat(),
            "category": "product_sale",
            "amount": "25.00",
        },
    )

    series = client.get(
        "/api/v1/ledger-entries/series",
        headers=headers,
        params={"from": start.isoformat(), "to": today.isoformat(), "grain": "day"},
    )
    assert series.status_code == 200, series.text
    body = series.json()
    assert body["grain"] == "day"
    assert len(body["points"]) == 3
    assert body["points"][0]["income"] == "25.00"
    assert body["points"][1]["income"] == "0.00"

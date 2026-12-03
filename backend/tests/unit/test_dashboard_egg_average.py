from datetime import date
from decimal import Decimal

from app.modules.dashboard.domain.rules import eggs_per_day, included_days


def test_day_bucket_is_that_days_eggs() -> None:
    assert eggs_per_day(Decimal("12"), 1) == 12
    assert eggs_per_day(Decimal("0"), 1) == 0


def test_month_average_rounds_half_up() -> None:
    assert eggs_per_day(Decimal("300"), 30) == 10
    assert eggs_per_day(Decimal("100"), 30) == 3
    assert eggs_per_day(Decimal("1"), 2) == 1
    assert eggs_per_day(Decimal("2"), 3) == 1
    assert eggs_per_day(Decimal("10"), 3) == 3
    assert eggs_per_day(Decimal("0"), 30) == 0
    assert eggs_per_day(Decimal("12"), 0) == 0


def test_partial_year_range_clips_month_buckets() -> None:
    start = date(2025, 12, 3)
    end = date(2026, 12, 3)

    december_2026 = included_days(date(2026, 12, 1), "month", start, end)
    assert december_2026[0] == date(2026, 12, 1)
    assert december_2026[-1] == date(2026, 12, 3)
    assert len(december_2026) == 3

    december_2025 = included_days(date(2025, 12, 1), "month", start, end)
    assert december_2025[0] == date(2025, 12, 3)
    assert december_2025[-1] == date(2025, 12, 31)
    assert len(december_2025) == 29

    january = included_days(date(2026, 1, 1), "month", start, end)
    assert len(january) == 31
    assert january[0] == date(2026, 1, 1)
    assert january[-1] == date(2026, 1, 31)


def test_day_bucket_includes_only_that_day() -> None:
    days = included_days(date(2026, 12, 3), "day", date(2026, 12, 2), date(2026, 12, 3))
    assert days == [date(2026, 12, 3)]

from __future__ import annotations

from datetime import date, timedelta
from decimal import ROUND_HALF_UP, Decimal

from app.core.farm_clock import bucket_for


def included_days(
    bucket_start: date,
    grain: str,
    from_date: date,
    to_date: date,
) -> list[date]:
    """Farm-local days of one bucket that also fall inside the selected range.

    Days with no egg records stay in the list. A bucket that does not overlap
    the range returns an empty list.
    """
    day = bucket_start if bucket_start > from_date else from_date
    days: list[date] = []
    while day <= to_date and bucket_for(day, grain) == bucket_start:
        days.append(day)
        day += timedelta(days=1)
    return days


def eggs_per_day(total: Decimal, day_count: int) -> int:
    """Average eggs per included day, rounded half up to an integer.

    A one-day bucket returns that day's eggs. A divisor of zero returns 0.
    """
    if day_count <= 0:
        return 0
    rounded = (total / Decimal(day_count)).quantize(
        Decimal("1"), rounding=ROUND_HALF_UP
    )
    return int(rounded)

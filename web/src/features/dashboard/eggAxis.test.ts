import { describe, expect, it } from "vitest";
import { axisMode, showXLabel, xAxisLabel, yAxisRange } from "./eggAxis";

describe("egg graph axes", () => {
  it("pads the shared axis by 10 and floors the minimum at 0", () => {
    expect(yAxisRange([100, 100])).toEqual({
      min: 90,
      max: 110,
      ticks: [90, 100, 110],
    });
    expect(yAxisRange([20, 100]).min).toBe(10);
    expect(yAxisRange([20, 100]).max).toBe(110);
    expect(yAxisRange([4, 8]).min).toBe(0);
    expect(yAxisRange([0, 0])).toEqual({ min: 0, max: 10, ticks: [0, 10] });
    expect(yAxisRange([100])).toEqual({
      min: 90,
      max: 110,
      ticks: [90, 100, 110],
    });
    for (const axis of [yAxisRange([100, 100]), yAxisRange([20, 100]), yAxisRange([0, 0])]) {
      expect(Number.isInteger(axis.min)).toBe(true);
      expect(Number.isInteger(axis.max)).toBe(true);
      for (const tick of axis.ticks) {
        expect(Number.isInteger(tick)).toBe(true);
      }
    }
  });

  it("labels day, month, and year buckets as specified", () => {
    expect(axisMode("week", "day")).toBe("calendar");
    expect(axisMode("month", "day")).toBe("day-of-month");
    expect(axisMode("year", "month")).toBe("month-name");
    expect(axisMode("custom", "month")).toBe("month-name");
    expect(xAxisLabel("2026-12-02", "calendar")).toBe("2 Dec");
    expect(xAxisLabel("2026-03-01", "month-name")).toBe("March");
    expect(xAxisLabel("2026-03-05", "day-of-month")).toBe("5");
    expect(showXLabel("day-of-month", 0)).toBe(true);
    expect(showXLabel("day-of-month", 1)).toBe(false);
  });
});

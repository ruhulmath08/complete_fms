import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter } from "react-router-dom";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "../../../shared/api/errors";
import { grainForRange, periodRange, todayIso } from "../../../shared/dates";
import { DashboardPage } from "./DashboardPage";

const getDashboardAggregates = vi.fn();

vi.mock("../api/dashboardApi", () => ({
  getDashboardAggregates: (...args: unknown[]) =>
    getDashboardAggregates(...args),
}));

function eggPoints() {
  return [
    { date: "2026-11-01", hen_count: 100, egg_count: 10 },
    { date: "2026-11-02", hen_count: 100, egg_count: 12 },
  ];
}

function points(values: string[]) {
  return values.map((value, i) => ({
    bucket_start: `2026-11-0${i + 1}`,
    value,
  }));
}

const aggregates = {
  from: "2026-11-09",
  to: "2026-11-13",
  grain: "day",
  timezone: "Asia/Dhaka",
  series: {
    egg_production: eggPoints(),
    milk: points(["5.5", "6.0"]),
    cow_production: points(["3", "4"]),
    expenses_cost: points(["40.00", "0.00"]),
    income: points(["100.00", "20.00"]),
  },
};

function renderPage() {
  const client = new QueryClient({
    defaultOptions: { queries: { retry: false } },
  });
  return render(
    <QueryClientProvider client={client}>
      <MemoryRouter>
        <DashboardPage />
      </MemoryRouter>
    </QueryClientProvider>,
  );
}

describe("DashboardPage", () => {
  beforeEach(() => {
    getDashboardAggregates.mockReset();
    getDashboardAggregates.mockResolvedValue(aggregates);
  });

  afterEach(() => {
    vi.useRealTimers();
  });

  it("loads the past 7 days by default and renders the egg graph plus four charts", async () => {
    renderPage();

    await waitFor(() => {
      expect(getDashboardAggregates).toHaveBeenCalledWith(periodRange("week"));
    });
    expect(screen.getByRole("button", { name: "Week" })).toHaveAttribute(
      "aria-pressed",
      "true",
    );

    for (const name of [
      "Egg production chart",
      "Milk chart",
      "Cow production chart",
      "Expenses cost chart",
      "Income chart",
    ]) {
      expect(await screen.findByRole("img", { name })).toBeInTheDocument();
    }
    expect(screen.queryByRole("img", { name: "Hen headcount chart" })).toBeNull();
    expect(screen.getByText("Quantity")).toBeInTheDocument();
    expect(screen.getByText("Eggs")).toBeInTheDocument();
    expect(screen.getByText("2 Nov")).toBeInTheDocument();
    expect(screen.getByText(/Asia\/Dhaka/)).toBeInTheDocument();

    const chart = screen.getByRole("img", { name: "Egg production chart" });
    const numericLabels = [...chart.querySelectorAll("text")]
      .map((node) => node.textContent ?? "")
      .filter((label) => /^-?\d+(\.\d+)?$/.test(label));
    expect(numericLabels.length).toBeGreaterThan(0);
    for (const label of numericLabels) {
      expect(Number.isInteger(Number(label))).toBe(true);
    }
  });

  it("caps date inputs at today", async () => {
    renderPage();
    await screen.findByRole("img", { name: "Income chart" });

    expect(screen.getByLabelText("From")).toHaveAttribute("max", todayIso());
    expect(screen.getByLabelText("To")).toHaveAttribute("max", todayIso());
  });

  it("switches period and refetches with the matching range and grain", async () => {
    const user = userEvent.setup();
    renderPage();
    await screen.findByRole("img", { name: "Income chart" });

    await user.click(screen.getByRole("button", { name: "Year" }));
    await waitFor(() => {
      expect(getDashboardAggregates).toHaveBeenLastCalledWith(periodRange("year"));
    });
    expect(screen.getByRole("button", { name: "Year" })).toHaveAttribute(
      "aria-pressed",
      "true",
    );

    await user.click(screen.getByRole("button", { name: "Month" }));
    await waitFor(() => {
      expect(getDashboardAggregates).toHaveBeenLastCalledWith(periodRange("month"));
    });

    await user.click(screen.getByRole("button", { name: "Day" }));
    await waitFor(() => {
      expect(getDashboardAggregates).toHaveBeenLastCalledWith({
        from: todayIso(),
        to: todayIso(),
        grain: "day",
      });
    });
  });

  it("clamps a custom range to today when applied", async () => {
    const user = userEvent.setup();
    renderPage();
    await screen.findByRole("img", { name: "Income chart" });

    const to = screen.getByLabelText("To");
    await user.clear(to);
    await user.type(to, "2999-12-31");
    await user.click(screen.getByRole("button", { name: "Apply date range" }));

    await waitFor(() => {
      const last = getDashboardAggregates.mock.calls.at(-1)?.[0] as {
        from: string;
        to: string;
        grain: string;
      };
      expect(last.to).toBe(todayIso());
      expect(last.grain).toBe(grainForRange(last.from, last.to));
    });
  });

  it("draws a zero egg count and shows the empty state when no egg points arrive", async () => {
    getDashboardAggregates.mockResolvedValue({
      ...aggregates,
      series: {
        ...aggregates.series,
        egg_production: [{ date: "2026-11-01", hen_count: 0, egg_count: 0 }],
      },
    });
    const { unmount } = renderPage();
    expect(
      await screen.findByRole("img", { name: "Egg production chart" }),
    ).toBeInTheDocument();

    unmount();
    getDashboardAggregates.mockResolvedValue({
      ...aggregates,
      series: { ...aggregates.series, egg_production: [] },
    });
    renderPage();
    expect(await screen.findByText("No data for this period.")).toBeInTheDocument();
    expect(screen.queryByRole("img", { name: "Egg production chart" })).toBeNull();
  });

  it("shows the API error message when loading fails", async () => {
    getDashboardAggregates.mockRejectedValue(
      new ApiError(422, {
        code: "FUTURE_DATE_NOT_ALLOWED",
        message: "Future dates are not allowed.",
      }),
    );
    renderPage();

    await waitFor(() => {
      expect(screen.getByRole("alert")).toHaveTextContent(
        "Future dates are not allowed.",
      );
    });
  });
});

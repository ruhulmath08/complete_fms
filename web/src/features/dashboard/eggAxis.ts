import type { PeriodKind } from "../../shared/dates";

export const QUANTITY_COLOR = "#3c9a45";
export const EGGS_COLOR = "#d15b5b";

const YEAR_MONTHS = [
  "Jan",
  "Feb",
  "March",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec",
];

const SHORT_MONTHS = [
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec",
];

export type AxisMode = "calendar" | "day-of-month" | "month-name";

export function axisMode(
  period: PeriodKind | "custom",
  grain: "day" | "week" | "month",
): AxisMode {
  if (period === "year" || (period === "custom" && grain === "month")) {
    return "month-name";
  }
  if (period === "month") return "day-of-month";
  return "calendar";
}

export function xAxisLabel(iso: string, mode: AxisMode): string {
  const [, month, day] = iso.split("-").map(Number);
  if (mode === "month-name") return YEAR_MONTHS[(month ?? 1) - 1] ?? iso;
  if (mode === "day-of-month") return String(day ?? "");
  return `${day ?? ""} ${SHORT_MONTHS[(month ?? 1) - 1] ?? ""}`.trim();
}

/** Whether an x label is drawn. Month view keeps every other day. */
export function showXLabel(mode: AxisMode, index: number): boolean {
  return mode !== "day-of-month" || index % 2 === 0;
}

export interface YAxis {
  min: number;
  max: number;
  ticks: number[];
}

function niceStep(span: number): number {
  const rough = span / 5;
  const magnitude = 10 ** Math.floor(Math.log10(rough));
  const residual = rough / magnitude;
  const nice = residual >= 5 ? 10 : residual >= 2 ? 5 : residual >= 1 ? 2 : 1;
  return nice * magnitude;
}

/** Shared Quantity axis: smallest plotted value − 10, floored at 0, up to largest + 10. */
export function yAxisRange(values: number[]): YAxis {
  if (values.length === 0) return { min: 0, max: 10, ticks: [0, 10] };
  const smallest = Math.min(...values);
  const largest = Math.max(...values);
  const min = Math.max(0, smallest - 10);
  const max = largest + 10;
  const span = max - min || 10;
  const step = span <= 40 ? 10 : niceStep(span);
  const ticks: number[] = [];
  for (let tick = min; tick <= max + step / 1000; tick += step) {
    const rounded = Math.round(tick * 1000) / 1000;
    ticks.push(rounded);
    if (ticks.length > 12) break;
  }
  if (ticks[ticks.length - 1] !== max) ticks.push(max);
  return { min, max, ticks };
}

export const CHART_SERIES_KEYS = [
  "milk",
  "cow_production",
  "expenses_cost",
  "income",
] as const;

export type ChartSeriesKey = (typeof CHART_SERIES_KEYS)[number];

export type DashboardSeriesPoint = {
  bucket_start: string;
  value: string;
};

export type EggGraphPoint = {
  date: string;
  hen_count: number;
  egg_count: number;
};

export type DashboardAggregates = {
  from?: string;
  to: string;
  grain: string;
  timezone: string;
  series: {
    egg_production: EggGraphPoint[];
  } & Record<ChartSeriesKey, DashboardSeriesPoint[]>;
};

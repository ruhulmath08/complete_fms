import type { PeriodKind } from "../../../shared/dates";
import {
  axisMode,
  EGGS_COLOR,
  QUANTITY_COLOR,
  showXLabel,
  xAxisLabel,
  yAxisRange,
} from "../eggAxis";

export interface EggPoint {
  x: string;
  y: number;
}

interface EggProductionChartProps {
  title: string;
  ariaLabel: string;
  quantityLabel: string;
  eggsLabel: string;
  emptyMessage: string;
  period: PeriodKind | "custom";
  grain: "day" | "week" | "month";
  quantity: EggPoint[];
  eggs: EggPoint[];
}

const WIDTH = 640;
const HEIGHT = 280;
const PAD = { top: 16, right: 16, bottom: 36, left: 44 };

export function EggProductionChart({
  title,
  ariaLabel,
  quantityLabel,
  eggsLabel,
  emptyMessage,
  period,
  grain,
  quantity,
  eggs,
}: EggProductionChartProps) {
  const buckets = quantity.length > 0 ? quantity : eggs;
  const mode = axisMode(period, grain);
  const values = [...quantity, ...eggs].map((point) => point.y);
  const axis = yAxisRange(values);
  const plotW = WIDTH - PAD.left - PAD.right;
  const plotH = HEIGHT - PAD.top - PAD.bottom;
  const span = axis.max - axis.min || 1;
  const yOf = (value: number) =>
    PAD.top + plotH - ((value - axis.min) / span) * plotH;
  const xOf = (index: number) =>
    buckets.length <= 1
      ? PAD.left + plotW / 2
      : PAD.left + (index / (buckets.length - 1)) * plotW;

  const quantityLine = quantity
    .map((point, index) => `${xOf(index)},${yOf(point.y)}`)
    .join(" ");
  const area =
    quantity.length > 0
      ? `M ${xOf(0)} ${yOf(axis.min)} L ${quantityLine.replaceAll(" ", " L ")} L ${xOf(quantity.length - 1)} ${yOf(axis.min)} Z`
      : "";
  const eggLine = eggs
    .map((point, index) => `${xOf(index)},${yOf(point.y)}`)
    .join(" ");

  return (
    <figure className="series-chart">
      <figcaption className="series-chart__title">{title}</figcaption>
      {buckets.length === 0 ? (
        <p className="muted">{emptyMessage}</p>
      ) : (
        <svg
          className="series-chart__svg"
          viewBox={`0 0 ${WIDTH} ${HEIGHT}`}
          role="img"
          aria-label={ariaLabel}
        >
          {axis.ticks.map((tick) => (
            <text
              key={`y-${tick}`}
              x={PAD.left - 8}
              y={yOf(tick) + 4}
              textAnchor="end"
              fontSize="11"
              fill="currentColor"
            >
              {tick}
            </text>
          ))}
          {buckets.map((point, index) => (
            <g key={`${point.x}-${index}`}>
              <line
                x1={xOf(index)}
                x2={xOf(index)}
                y1={PAD.top}
                y2={PAD.top + plotH}
                stroke="currentColor"
                strokeOpacity="0.25"
                strokeDasharray="3 4"
              />
              {showXLabel(mode, index) ? (
                <text
                  x={xOf(index)}
                  y={HEIGHT - 12}
                  textAnchor="middle"
                  fontSize="11"
                  fill="currentColor"
                >
                  {xAxisLabel(point.x, mode)}
                </text>
              ) : null}
            </g>
          ))}
          {area ? <path d={area} fill={QUANTITY_COLOR} fillOpacity="0.35" /> : null}
          {quantityLine ? (
            <polyline
              points={quantityLine}
              fill="none"
              stroke={QUANTITY_COLOR}
              strokeWidth="2"
            />
          ) : null}
          {eggLine ? (
            <polyline
              points={eggLine}
              fill="none"
              stroke={EGGS_COLOR}
              strokeWidth="2"
            />
          ) : null}
          {quantity.map((point, index) => (
            <circle
              key={`q-${point.x}`}
              cx={xOf(index)}
              cy={yOf(point.y)}
              r="3.5"
              fill={QUANTITY_COLOR}
            />
          ))}
          {eggs.map((point, index) => (
            <circle
              key={`e-${point.x}`}
              cx={xOf(index)}
              cy={yOf(point.y)}
              r="3.5"
              fill={EGGS_COLOR}
            />
          ))}
        </svg>
      )}
      <ul className="series-chart__legend">
        <li>
          <span className="series-chart__swatch" style={{ background: QUANTITY_COLOR }} />
          {quantityLabel}
        </li>
        <li>
          <span className="series-chart__swatch" style={{ background: EGGS_COLOR }} />
          {eggsLabel}
        </li>
      </ul>
    </figure>
  );
}

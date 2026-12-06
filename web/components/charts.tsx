"use client";

import { useState } from "react";

/** Single-series daily bar chart with a hover tooltip. */
export function DailyBars({ data }: { data: { day: string; n: number; high_risk: number }[] }) {
  const [hover, setHover] = useState<number | null>(null);
  const W = 640;
  const H = 200;
  const PAD = { l: 28, r: 8, t: 10, b: 24 };
  const max = Math.max(1, ...data.map((d) => d.n));
  const ticks = max <= 4 ? Array.from({ length: max + 1 }, (_, i) => i) : [0, Math.round(max / 2), max];
  const innerW = W - PAD.l - PAD.r;
  const innerH = H - PAD.t - PAD.b;
  const slot = innerW / Math.max(1, data.length);
  const barW = Math.max(3, Math.min(28, slot - 2));
  const y = (v: number) => PAD.t + innerH - (v / max) * innerH;
  const label = (iso: string) => new Date(iso).toLocaleDateString("en-IN", { day: "numeric", month: "short" });

  if (data.length === 0) return <div className="empty">No cases in this period.</div>;

  return (
    <div className="chart" onMouseLeave={() => setHover(null)}>
      <svg viewBox={`0 0 ${W} ${H}`} role="img" aria-label="Cases reported per day">
        {ticks.map((t) => (
          <g key={t}>
            <line x1={PAD.l} x2={W - PAD.r} y1={y(t)} y2={y(t)} stroke="#e2eaf8" strokeWidth={1} />
            <text x={PAD.l - 6} y={y(t) + 4} fontSize={10} textAnchor="end" fill="#3f493f">{t}</text>
          </g>
        ))}
        {data.map((d, i) => {
          const x = PAD.l + i * slot + (slot - barW) / 2;
          const h = Math.max(0, y(0) - y(d.n));
          const r = Math.min(4, barW / 2, h);
          return (
            <g key={d.day}>
              <path
                d={`M${x},${y(0)} V${y(d.n) + r} Q${x},${y(d.n)} ${x + r},${y(d.n)} H${x + barW - r} Q${x + barW},${y(d.n)} ${x + barW},${y(d.n) + r} V${y(0)} Z`}
                fill={hover === i ? "#00652c" : "#15803d"}
              />
              <rect x={PAD.l + i * slot} y={PAD.t} width={slot} height={innerH} fill="transparent" onMouseEnter={() => setHover(i)} />
            </g>
          );
        })}
        <text x={PAD.l} y={H - 6} fontSize={10} fill="#3f493f">{label(data[0].day)}</text>
        {data.length > 1 && (
          <text x={W - PAD.r} y={H - 6} fontSize={10} textAnchor="end" fill="#3f493f">{label(data[data.length - 1].day)}</text>
        )}
      </svg>
      {hover !== null && (
        <div
          className="chart-tip"
          style={{ left: `${((PAD.l + hover * slot + slot / 2) / W) * 100}%`, top: `${(y(data[hover].n) / H) * 100}%` }}
        >
          <strong>{label(data[hover].day)}</strong>: {data[hover].n} cases, {data[hover].high_risk} high or urgent
        </div>
      )}
    </div>
  );
}

/** Labelled horizontal bars; colour is never the only cue because every bar carries its label and value. */
export function LabelledBars({ rows }: { rows: { label: string; value: number; color: string }[] }) {
  const max = Math.max(1, ...rows.map((r) => r.value));
  if (rows.every((r) => r.value === 0)) return <div className="empty">No data.</div>;
  return (
    <div>
      {rows.map((r) => (
        <div key={r.label} className="hbar" title={`${r.label}: ${r.value}`}>
          <span>{r.label}</span>
          <div className="hbar-track">
            <div className="hbar-fill" style={{ width: `${(r.value / max) * 100}%`, background: r.color }} />
          </div>
          <span className="hbar-value">{r.value}</span>
        </div>
      ))}
    </div>
  );
}

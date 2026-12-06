"use client";

import Link from "next/link";
import { useCallback, useEffect, useState } from "react";
import { useAuth } from "@/components/AuthProvider";
import { DailyBars, LabelledBars } from "@/components/charts";
import { SurveillanceMap } from "@/components/maps";
import { Shell } from "@/components/Shell";
import { ErrorBox, Loading } from "@/components/ui";
import { api } from "@/lib/api";
import { diseaseName, fmtDate, RISK_COLOR, RISK_LABEL, RISK_ORDER, STATUS_LABEL } from "@/lib/format";
import type { Alert, CaseFeature, Cluster, Summary } from "@/lib/types";

const PERIODS = [7, 14, 30, 90];

function Surveillance() {
  const { diseases } = useAuth();
  const [days, setDays] = useState(30);
  const [disease, setDisease] = useState("");
  const [features, setFeatures] = useState<CaseFeature[] | null>(null);
  const [clusters, setClusters] = useState<Cluster[]>([]);
  const [alerts, setAlerts] = useState<Alert[]>([]);
  const [summary, setSummary] = useState<Summary | null>(null);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    setError(null);
    const q = new URLSearchParams({ days: String(days) });
    if (disease) q.set("disease", disease);
    const cq = new URLSearchParams({ days: String(Math.min(days, 90)) });
    if (disease) cq.set("disease", disease);
    try {
      const [fc, cl, al, sm] = await Promise.all([
        api<{ features: CaseFeature[] }>(`/surveillance/cases?${q}`),
        api<Cluster[]>(`/surveillance/clusters?${cq}&min_cases=2`),
        api<Alert[]>("/alerts"),
        api<Summary>(`/surveillance/summary?days=${days}`),
      ]);
      setFeatures(fc.features);
      setClusters(cl);
      setAlerts(al);
      setSummary(sm);
    } catch (e) {
      setError((e as Error).message);
      setFeatures([]);
    }
  }, [days, disease]);

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    load();
  }, [load]);

  const label = (code: string | null) => diseaseName(diseases, code);
  const total = summary?.by_status.reduce((s, r) => s + Number(r.n), 0) ?? 0;
  const highRisk = summary?.by_risk.filter((r) => r.risk_level === "high" || r.risk_level === "urgent").reduce((s, r) => s + Number(r.n), 0) ?? 0;
  const confirmed = summary?.by_status.find((r) => r.status === "confirmed")?.n ?? 0;
  const activeAlerts = alerts.filter((a) => a.active && (!a.expires_at || new Date(a.expires_at) > new Date())).length;

  return (
    <>
      <div className="page-head">
        <div>
          <h1>Disease surveillance</h1>
          <p className="muted">Geo-tagged cases, possible outbreak clusters (DBSCAN, 5 km) and active alerts.</p>
        </div>
        <div className="row gap wrap">
          <div className="tabs">
            {PERIODS.map((p) => (
              <button key={p} className={p === days ? "tab active" : "tab"} onClick={() => setDays(p)}>{p} days</button>
            ))}
          </div>
          <select value={disease} onChange={(e) => setDisease(e.target.value)} style={{ width: 200 }} aria-label="Disease filter">
            <option value="">All diseases</option>
            {diseases.map((d) => <option key={d.code} value={d.code}>{d.name_en}</option>)}
          </select>
        </div>
      </div>
      <ErrorBox message={error} />

      <div className="stats">
        <div className="stat"><div className="stat-value">{total}</div><div className="stat-label">Cases ({days} days)</div></div>
        <div className="stat"><div className="stat-value" style={{ color: "var(--high)" }}>{highRisk}</div><div className="stat-label">High or urgent risk</div></div>
        <div className="stat"><div className="stat-value" style={{ color: "var(--urgent)" }}>{confirmed}</div><div className="stat-label">Lab / vet confirmed</div></div>
        <div className="stat"><div className="stat-value">{clusters.length}</div><div className="stat-label">Possible clusters</div></div>
        <div className="stat"><div className="stat-value">{activeAlerts}</div><div className="stat-label">Active alerts</div></div>
      </div>

      <div className="grid grid-3">
        <div className="card">
          {features === null ? (
            <Loading />
          ) : (
            <>
              <SurveillanceMap features={features} clusters={clusters} alerts={alerts} diseaseLabel={label} />
              <div className="legend">
                {RISK_ORDER.map((r) => (
                  <span key={r}><i className="dot" style={{ background: RISK_COLOR[r] }} />{RISK_LABEL[r]} risk</span>
                ))}
                <span><i className="dot" style={{ border: "2px solid #b91c1c", background: "rgba(185,28,28,.15)" }} />Cluster</span>
                <span><i className="dot" style={{ border: "2px dashed #c2410c" }} />Alert area</span>
              </div>
              <p className="muted small" style={{ marginTop: 6 }}>{features.length} geo-tagged cases shown. Click a marker for details.</p>
            </>
          )}
        </div>
        <div className="stack">
          <div className="card">
            <div className="row">
              <h2 style={{ margin: 0 }}>Possible clusters</h2>
              <div className="spacer" />
              <Link href="/alerts" className="small" style={{ color: "var(--primary)", fontWeight: 700 }}>Issue alert →</Link>
            </div>
            {clusters.length === 0 ? (
              <p className="muted" style={{ marginTop: 10 }}>No groups of nearby high-risk cases.</p>
            ) : (
              clusters.map((c) => (
                <div key={c.cluster_id} className="timeline-item" style={{ borderColor: "#fca5a5", marginTop: 10 }}>
                  <strong>{(c.diseases ?? []).map(label).join(", ") || "Mixed signs"}</strong>
                  <div className="small">{c.case_count} cases • {c.confirmed_count} confirmed • ~{(c.radius_m / 1000).toFixed(1)} km</div>
                  <div className="muted small">{fmtDate(c.first_case_at)} – {fmtDate(c.last_case_at)} • {c.lat.toFixed(3)}, {c.lon.toFixed(3)}</div>
                  <Link
                    href={`/alerts?lat=${c.lat.toFixed(5)}&lon=${c.lon.toFixed(5)}&radius=${Math.max(5000, c.radius_m * 2)}${c.diseases?.[0] ? `&disease=${c.diseases[0]}` : ""}`}
                    className="small"
                    style={{ color: "var(--primary)", fontWeight: 700 }}
                  >
                    Alert farmers in this area
                  </Link>
                </div>
              ))
            )}
          </div>
          <div className="card">
            <h2>Risk levels</h2>
            <LabelledBars
              rows={RISK_ORDER.map((r) => ({
                label: RISK_LABEL[r],
                value: Number(summary?.by_risk.find((x) => x.risk_level === r)?.n ?? 0),
                color: RISK_COLOR[r],
              }))}
            />
          </div>
        </div>
      </div>

      <div className="grid grid-2" style={{ marginTop: 16 }}>
        <div className="card">
          <h2>Cases reported per day</h2>
          <DailyBars data={(summary?.per_day ?? []).map((d) => ({ ...d, n: Number(d.n), high_risk: Number(d.high_risk) }))} />
        </div>
        <div className="card">
          <h2>Case status</h2>
          <LabelledBars
            rows={["vet_review", "lab_pending", "confirmed", "screened", "closed"].map((s) => ({
              label: STATUS_LABEL[s],
              value: Number(summary?.by_status.find((x) => x.status === s)?.n ?? 0),
              color: "#15803d",
            }))}
          />
          <h3 style={{ marginTop: 16 }}>Confirmed diseases</h3>
          {summary?.by_disease.length ? (
            <LabelledBars rows={summary.by_disease.map((d) => ({ label: label(d.disease), value: Number(d.n), color: "#b91c1c" }))} />
          ) : (
            <p className="muted">None confirmed in this period.</p>
          )}
        </div>
      </div>
    </>
  );
}

export default function OfficerPage() {
  return (
    <Shell roles={["officer", "veterinarian"]}>
      <Surveillance />
    </Shell>
  );
}

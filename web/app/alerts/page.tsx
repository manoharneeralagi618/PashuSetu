"use client";

import { useSearchParams } from "next/navigation";
import { Suspense, useCallback, useEffect, useState } from "react";
import { useAuth, useProfile } from "@/components/AuthProvider";
import { SurveillanceMap } from "@/components/maps";
import { Shell } from "@/components/Shell";
import { Empty, ErrorBox, Loading } from "@/components/ui";
import { api } from "@/lib/api";
import { fmtDate } from "@/lib/format";
import type { Alert, CaseFeature } from "@/lib/types";

function Alerts() {
  const { diseases } = useAuth();
  const profile = useProfile();
  const params = useSearchParams();
  const canIssue = profile.role === "officer" || profile.role === "admin";

  const [alerts, setAlerts] = useState<Alert[] | null>(null);
  const [features, setFeatures] = useState<CaseFeature[]>([]);
  const [error, setError] = useState<string | null>(null);

  const [title, setTitle] = useState("");
  const [message, setMessage] = useState("");
  const [severity, setSeverity] = useState<"info" | "warning" | "critical">("warning");
  const [disease, setDisease] = useState(params.get("disease") ?? "");
  const [lat, setLat] = useState<number | null>(params.get("lat") ? Number(params.get("lat")) : null);
  const [lon, setLon] = useState<number | null>(params.get("lon") ? Number(params.get("lon")) : null);
  const [radiusKm, setRadiusKm] = useState(params.get("radius") ? Number(params.get("radius")) / 1000 : 10);
  const [expires, setExpires] = useState(14);
  const [busy, setBusy] = useState(false);

  const load = useCallback(async () => {
    try {
      const [al, fc] = await Promise.all([
        api<Alert[]>("/alerts"),
        api<{ features: CaseFeature[] }>("/surveillance/cases?days=30"),
      ]);
      setAlerts(al);
      setFeatures(fc.features);
    } catch (e) {
      setError((e as Error).message);
      setAlerts([]);
    }
  }, []);

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    load();
  }, [load]);

  useEffect(() => {
    if (!disease || title) return;
    const name = diseases.find((d) => d.code === disease)?.name_en;
    // eslint-disable-next-line react-hooks/set-state-in-effect
    if (name) setTitle(`${name} cases reported nearby`);
  }, [disease, diseases, title]);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (lat === null || lon === null) {
      setError("Click on the map to set the alert centre.");
      return;
    }
    setBusy(true);
    setError(null);
    try {
      await api("/alerts", {
        method: "POST",
        json: {
          title,
          message,
          severity,
          disease_code: disease || null,
          lat,
          lon,
          radius_m: Math.round(radiusKm * 1000),
          expires_in_days: expires,
        },
      });
      setTitle("");
      setMessage("");
      load();
    } catch (err) {
      setError((err as Error).message);
    } finally {
      setBusy(false);
    }
  };

  const toggle = async (a: Alert) => {
    try {
      await api(`/alerts/${a.id}`, { method: "PATCH", json: { active: !a.active } });
      load();
    } catch (e) {
      setError((e as Error).message);
    }
  };

  const isLive = (a: Alert) => a.active && (!a.expires_at || new Date(a.expires_at) > new Date());

  return (
    <>
      <div className="page-head">
        <div>
          <h1>Disease alerts</h1>
          <p className="muted">Alerts reach farmers in the PashuSetu app whose location falls inside the alert area.</p>
        </div>
      </div>
      <ErrorBox message={error} />
      <div className="grid grid-3">
        <div className="stack">
          <div className="card">
            <SurveillanceMap
              features={features}
              clusters={[]}
              alerts={alerts ?? []}
              diseaseLabel={(c) => diseases.find((d) => d.code === c)?.name_en ?? c ?? ""}
              onPick={canIssue ? (la, lo) => { setLat(la); setLon(lo); } : undefined}
              picked={lat !== null && lon !== null ? { lat, lon, radius_m: radiusKm * 1000 } : null}
              className="map"
            />
            {canIssue && <p className="muted small" style={{ marginTop: 8 }}>Click the map to place the centre of a new alert.</p>}
          </div>
          <div className="card table-card">
            {alerts === null ? (
              <Loading />
            ) : alerts.length === 0 ? (
              <Empty text="No alerts issued yet." />
            ) : (
              <table>
                <thead>
                  <tr><th>Alert</th><th>Severity</th><th>Area</th><th>Issued</th><th>Status</th>{canIssue && <th />}</tr>
                </thead>
                <tbody>
                  {alerts.map((a) => (
                    <tr key={a.id}>
                      <td>
                        <strong>{a.title}</strong>
                        <div className="muted small">{a.disease_name ?? ""}{a.disease_name ? " • " : ""}{a.message}</div>
                      </td>
                      <td>
                        <span className={`pill ${a.severity === "critical" ? "risk-urgent" : a.severity === "warning" ? "risk-high" : "status-vet_review"}`} style={{ textTransform: "capitalize" }}>
                          {a.severity}
                        </span>
                      </td>
                      <td className="small">{(a.radius_m / 1000).toFixed(1)} km</td>
                      <td className="muted small">{fmtDate(a.created_at)}<div>{a.created_by_name}</div></td>
                      <td className="small">
                        {isLive(a) ? <span className="pill risk-low">Active</span> : <span className="pill">{a.active ? "Expired" : "Withdrawn"}</span>}
                        {a.expires_at && isLive(a) && <div className="muted small">until {fmtDate(a.expires_at)}</div>}
                      </td>
                      {canIssue && (
                        <td>
                          <button className="btn ghost small-btn" style={{ marginTop: 0 }} onClick={() => toggle(a)}>
                            {a.active ? "Withdraw" : "Reactivate"}
                          </button>
                        </td>
                      )}
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </div>

        {canIssue ? (
          <form className="card" onSubmit={submit} style={{ alignSelf: "start" }}>
            <h2>Issue alert</h2>
            <div className="field">
              <label>Disease</label>
              <select value={disease} onChange={(e) => setDisease(e.target.value)}>
                <option value="">General / not specific</option>
                {diseases.map((d) => <option key={d.code} value={d.code}>{d.name_en}</option>)}
              </select>
            </div>
            <div className="field">
              <label>Title *</label>
              <input required minLength={3} maxLength={150} value={title} onChange={(e) => setTitle(e.target.value)} />
            </div>
            <div className="field">
              <label>Message to farmers *</label>
              <textarea
                required
                minLength={3}
                maxLength={2000}
                value={message}
                onChange={(e) => setMessage(e.target.value)}
                placeholder="What farmers should watch for and do: isolate sick animals, avoid moving cattle, contact the vet…"
              />
            </div>
            <div className="field">
              <label>Severity</label>
              <div className="tabs">
                {(["info", "warning", "critical"] as const).map((s) => (
                  <button type="button" key={s} className={s === severity ? "tab active" : "tab"} onClick={() => setSeverity(s)} style={{ textTransform: "capitalize" }}>{s}</button>
                ))}
              </div>
            </div>
            <div className="field-row">
              <div className="field">
                <label>Radius (km)</label>
                <input type="number" min={0.1} max={200} step={0.5} value={radiusKm} onChange={(e) => setRadiusKm(Number(e.target.value))} />
              </div>
              <div className="field">
                <label>Expires after (days)</label>
                <input type="number" min={1} max={180} value={expires} onChange={(e) => setExpires(Number(e.target.value))} />
              </div>
            </div>
            <div className="field">
              <label>Centre</label>
              <div className="small" style={{ fontWeight: 700 }}>
                {lat !== null && lon !== null ? `${lat.toFixed(4)}, ${lon.toFixed(4)}` : "Click the map to choose"}
              </div>
            </div>
            <button className="btn" style={{ width: "100%" }} disabled={busy || lat === null}>{busy ? "Issuing…" : "Issue alert"}</button>
          </form>
        ) : (
          <div className="card" style={{ alignSelf: "start" }}>
            <p className="muted">Alerts are issued by animal husbandry officers.</p>
          </div>
        )}
      </div>
    </>
  );
}

export default function AlertsPage() {
  return (
    <Shell roles={["officer", "veterinarian"]}>
      <Suspense fallback={<Loading />}>
        <Alerts />
      </Suspense>
    </Shell>
  );
}

"use client";

import { useRouter } from "next/navigation";
import { useCallback, useEffect, useState } from "react";
import { useAuth } from "@/components/AuthProvider";
import { Shell } from "@/components/Shell";
import { Empty, ErrorBox, Loading, RiskPill, StatusPill } from "@/components/ui";
import { api } from "@/lib/api";
import { animalLabel, diseaseName, fmtDateTime, place, SPECIES_LABEL } from "@/lib/format";
import type { CaseSummary } from "@/lib/types";

const FILTERS = [
  { key: "vet_review", label: "Awaiting review", scope: "mine" },
  { key: "lab_pending", label: "Lab pending", scope: "mine" },
  { key: "", label: "My cases", scope: "mine" },
  { key: "", label: "All cases", scope: "all" },
] as const;

function Queue() {
  const { diseases } = useAuth();
  const router = useRouter();
  const [filter, setFilter] = useState(0);
  const [cases, setCases] = useState<CaseSummary[] | null>(null);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    const f = FILTERS[filter];
    setCases(null);
    setError(null);
    const q = new URLSearchParams({ scope: f.scope, limit: "200" });
    if (f.key) q.set("status", f.key);
    try {
      setCases(await api<CaseSummary[]>(`/cases?${q}`));
    } catch (e) {
      setError((e as Error).message);
      setCases([]);
    }
  }, [filter]);

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    load();
  }, [load]);

  const highRisk = cases?.filter((c) => c.risk_level === "urgent" || c.risk_level === "high").length ?? 0;

  return (
    <>
      <div className="page-head">
        <div>
          <h1>Case queue</h1>
          <p className="muted">Highest risk first. Open a case to review it, prescribe treatment or request a lab test.</p>
        </div>
        <button className="btn ghost" onClick={load}>Refresh</button>
      </div>
      <div className="row gap wrap" style={{ marginBottom: 14 }}>
        <div className="tabs">
          {FILTERS.map((f, i) => (
            <button key={f.label} className={i === filter ? "tab active" : "tab"} onClick={() => setFilter(i)}>
              {f.label}
            </button>
          ))}
        </div>
        <div className="spacer" />
        {cases && (
          <span className="muted small">
            {cases.length} cases • {highRisk} high or urgent
          </span>
        )}
      </div>
      <ErrorBox message={error} />
      <div className="card table-card">
        {cases === null ? (
          <Loading />
        ) : cases.length === 0 ? (
          <Empty text="No cases here." />
        ) : (
          <table>
            <thead>
              <tr>
                <th>Risk</th>
                <th>Case</th>
                <th>Animal</th>
                <th>Farmer</th>
                <th>Likely condition</th>
                <th>Status</th>
                <th>Reported</th>
              </tr>
            </thead>
            <tbody>
              {cases.map((c) => (
                <tr key={c.id} className="clickable" onClick={() => router.push(`/cases/${c.id}`)}>
                  <td><RiskPill risk={c.risk_level} /></td>
                  <td style={{ fontWeight: 700 }}>{c.case_number}</td>
                  <td>
                    <div style={{ fontWeight: 700 }}>{animalLabel(c)}</div>
                    <div className="muted small">{[SPECIES_LABEL[c.species], c.breed].filter(Boolean).join(" • ")}</div>
                  </td>
                  <td>
                    <div>{c.farmer_name}</div>
                    <div className="muted small">{place(c)}</div>
                  </td>
                  <td>
                    {c.confirmed_disease ? (
                      <strong>{diseaseName(diseases, c.confirmed_disease)} (confirmed)</strong>
                    ) : c.suspected?.length ? (
                      <>
                        {diseaseName(diseases, c.suspected[0].disease)}{" "}
                        <span className="muted small">{Math.round(c.suspected[0].match * 100)}%</span>
                      </>
                    ) : (
                      <span className="muted">—</span>
                    )}
                  </td>
                  <td><StatusPill status={c.status} /></td>
                  <td className="muted small">{fmtDateTime(c.created_at)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>
    </>
  );
}

export default function VetPage() {
  return (
    <Shell roles={["veterinarian"]}>
      <Queue />
    </Shell>
  );
}

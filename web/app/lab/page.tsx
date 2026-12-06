"use client";

import Link from "next/link";
import { useCallback, useEffect, useState } from "react";
import { useAuth, useProfile } from "@/components/AuthProvider";
import { Shell } from "@/components/Shell";
import { Empty, ErrorBox, LabStatusPill, Loading } from "@/components/ui";
import { api } from "@/lib/api";
import { diseaseName, fmtDate, fmtDateTime, place, SPECIES_LABEL } from "@/lib/format";
import type { Disease, LabRequest } from "@/lib/types";

const TABS = [
  { key: "open", label: "Open" },
  { key: "completed", label: "Completed" },
  { key: "rejected", label: "Rejected" },
  { key: "", label: "All" },
];
const OPEN = ["requested", "sample_collected", "received", "testing"];
const NEXT_STATUS: Record<string, { status: string; label: string }> = {
  requested: { status: "sample_collected", label: "Mark sample collected" },
  sample_collected: { status: "received", label: "Mark received at lab" },
  received: { status: "testing", label: "Start testing" },
};

function LabQueue() {
  const { diseases } = useAuth();
  const profile = useProfile();
  const canEdit = profile.role === "lab" || profile.role === "admin";
  const [tab, setTab] = useState("open");
  const [rows, setRows] = useState<LabRequest[] | null>(null);
  const [selected, setSelected] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    setError(null);
    try {
      setRows(await api<LabRequest[]>("/lab/requests?limit=200"));
    } catch (e) {
      setError((e as Error).message);
      setRows([]);
    }
  }, []);

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    load();
  }, [load]);

  const shown = (rows ?? []).filter((r) => (tab === "open" ? OPEN.includes(r.status) : tab ? r.status === tab : true));
  const current = rows?.find((r) => r.id === selected) ?? null;
  const count = (s: string[]) => (rows ?? []).filter((r) => s.includes(r.status)).length;

  return (
    <>
      <div className="page-head">
        <div>
          <h1>Lab requests</h1>
          <p className="muted">Track samples from collection to result. Positive results confirm the case and feed outbreak surveillance.</p>
        </div>
        <button className="btn ghost" onClick={load}>Refresh</button>
      </div>
      <div className="stats">
        <div className="stat"><div className="stat-value">{count(["requested"])}</div><div className="stat-label">Awaiting sample</div></div>
        <div className="stat"><div className="stat-value">{count(["sample_collected", "received"])}</div><div className="stat-label">Sample in transit / received</div></div>
        <div className="stat"><div className="stat-value">{count(["testing"])}</div><div className="stat-label">Testing</div></div>
        <div className="stat"><div className="stat-value">{(rows ?? []).filter((r) => r.outcome === "positive").length}</div><div className="stat-label">Positive results</div></div>
      </div>
      <div className="tabs" style={{ marginBottom: 14 }}>
        {TABS.map((t) => (
          <button key={t.key} className={t.key === tab ? "tab active" : "tab"} onClick={() => setTab(t.key)}>{t.label}</button>
        ))}
      </div>
      <ErrorBox message={error} />
      <div className="grid grid-3">
        <div className="card table-card">
          {rows === null ? (
            <Loading />
          ) : shown.length === 0 ? (
            <Empty text="No requests here." />
          ) : (
            <table>
              <thead>
                <tr><th>Case</th><th>Test</th><th>Animal / place</th><th>Status</th><th>Requested</th></tr>
              </thead>
              <tbody>
                {shown.map((r) => (
                  <tr
                    key={r.id}
                    className="clickable"
                    onClick={() => setSelected(r.id)}
                    style={r.id === selected ? { outline: "2px solid var(--primary-2)", outlineOffset: -2 } : undefined}
                  >
                    <td style={{ fontWeight: 700 }}>{r.case_number}</td>
                    <td>
                      <div style={{ fontWeight: 700 }}>{r.test_type}</div>
                      <div className="muted small">{r.sample_type}{r.suspected_disease ? ` • ${diseaseName(diseases, r.suspected_disease)}` : ""}</div>
                    </td>
                    <td>
                      <div>{SPECIES_LABEL[r.species ?? ""] ?? r.species}{r.tag_number ? ` • ${r.tag_number}` : ""}</div>
                      <div className="muted small">{place(r)}</div>
                    </td>
                    <td>
                      <LabStatusPill status={r.status} />
                      {r.outcome && <div className="small" style={{ marginTop: 4, fontWeight: 700, textTransform: "capitalize" }}>{r.outcome}</div>}
                    </td>
                    <td className="muted small">{fmtDate(r.created_at)}<div>{r.requested_by_name}</div></td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
        <div>
          {current ? (
            <RequestPanel key={current.id} r={current} diseases={diseases} canEdit={canEdit} onDone={load} />
          ) : (
            <div className="card"><p className="muted">Select a request to see details{canEdit ? " and update it" : ""}.</p></div>
          )}
        </div>
      </div>
    </>
  );
}

function RequestPanel({ r, diseases, canEdit, onDone }: { r: LabRequest; diseases: Disease[]; canEdit: boolean; onDone: () => void }) {
  const [sampleId, setSampleId] = useState(r.sample_id ?? "");
  const [outcome, setOutcome] = useState<"positive" | "negative" | "inconclusive">("negative");
  const [disease, setDisease] = useState(r.suspected_disease ?? "");
  const [method, setMethod] = useState(r.test_type);
  const [details, setDetails] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const open = OPEN.includes(r.status);
  const next = NEXT_STATUS[r.status];

  const run = async (fn: () => Promise<unknown>) => {
    setBusy(true);
    setError(null);
    try {
      await fn();
      onDone();
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setBusy(false);
    }
  };

  const patch = (body: Record<string, unknown>) => run(() => api(`/lab/requests/${r.id}`, { method: "PATCH", json: body }));

  const submitResult = (e: React.FormEvent) => {
    e.preventDefault();
    run(() =>
      api(`/lab/requests/${r.id}/result`, {
        method: "POST",
        json: {
          outcome,
          disease_code: outcome === "positive" ? disease || null : null,
          method: method || null,
          details: details || null,
        },
      }),
    );
  };

  return (
    <div className="stack">
      <div className="card">
        <div className="row">
          <h2 style={{ margin: 0 }}>{r.case_number}</h2>
          <div className="spacer" />
          <LabStatusPill status={r.status} />
        </div>
        <dl className="kv" style={{ marginTop: 12 }}>
          <dt>Test</dt><dd>{r.test_type}</dd>
          <dt>Sample</dt><dd>{r.sample_type}</dd>
          <dt>Suspected</dt><dd>{diseaseName(diseases, r.suspected_disease)}</dd>
          <dt>Requested by</dt><dd>{r.requested_by_name} • {fmtDateTime(r.created_at)}</dd>
          <dt>Notes</dt><dd>{r.notes || "—"}</dd>
          {r.outcome && (
            <>
              <dt>Result</dt>
              <dd style={{ textTransform: "capitalize", fontWeight: 800 }}>
                {r.outcome}{r.result_disease ? ` • ${diseaseName(diseases, r.result_disease)}` : ""}
              </dd>
              <dt>Method</dt><dd>{r.method || "—"}</dd>
              <dt>Details</dt><dd>{r.details || "—"}</dd>
              <dt>Reported</dt><dd>{fmtDateTime(r.reported_at)}</dd>
            </>
          )}
        </dl>
        <p style={{ marginTop: 12 }}><Link href={`/cases/${r.case_id}`} className="small" style={{ color: "var(--primary)", fontWeight: 700 }}>Open case →</Link></p>
      </div>

      {canEdit && open && (
        <div className="card">
          <h3>Sample</h3>
          <ErrorBox message={error} />
          <div className="field">
            <label>Sample ID</label>
            <div className="row gap">
              <input value={sampleId} onChange={(e) => setSampleId(e.target.value)} placeholder="e.g. MDY-2026-0142" />
              <button className="btn ghost" disabled={busy || sampleId === (r.sample_id ?? "")} onClick={() => patch({ sample_id: sampleId })}>Save</button>
            </div>
          </div>
          <div className="row gap wrap">
            {next && <button className="btn" disabled={busy} onClick={() => patch({ status: next.status })}>{next.label}</button>}
            <button className="btn ghost" disabled={busy} onClick={() => patch({ status: "rejected" })}>Reject sample</button>
          </div>
        </div>
      )}

      {canEdit && open && (
        <form className="card" onSubmit={submitResult}>
          <h3>Enter result</h3>
          <div className="field">
            <label>Outcome</label>
            <div className="tabs">
              {(["negative", "positive", "inconclusive"] as const).map((o) => (
                <button type="button" key={o} className={o === outcome ? "tab active" : "tab"} onClick={() => setOutcome(o)} style={{ textTransform: "capitalize" }}>{o}</button>
              ))}
            </div>
          </div>
          {outcome === "positive" && (
            <div className="field">
              <label>Disease detected *</label>
              <select required value={disease} onChange={(e) => setDisease(e.target.value)}>
                <option value="">—</option>
                {diseases.map((d) => <option key={d.code} value={d.code}>{d.name_en}</option>)}
              </select>
            </div>
          )}
          <div className="field">
            <label>Method</label>
            <input value={method} onChange={(e) => setMethod(e.target.value)} />
          </div>
          <div className="field">
            <label>Details</label>
            <textarea value={details} onChange={(e) => setDetails(e.target.value)} />
          </div>
          {outcome === "positive" && <p className="muted small">A positive result marks the case as confirmed and it appears on the surveillance map.</p>}
          <button className="btn" disabled={busy || (outcome === "positive" && !disease)}>{busy ? "Saving…" : "Submit result"}</button>
        </form>
      )}
    </div>
  );
}

export default function LabPage() {
  return (
    <Shell roles={["lab", "veterinarian", "officer"]}>
      <LabQueue />
    </Shell>
  );
}

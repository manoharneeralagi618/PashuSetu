"use client";

import Link from "next/link";
import { useParams } from "next/navigation";
import { useCallback, useEffect, useState } from "react";
import { useAuth, useProfile } from "@/components/AuthProvider";
import { MiniMap } from "@/components/maps";
import { Shell } from "@/components/Shell";
import { ErrorBox, LabStatusPill, Loading, RiskPill, StatusPill } from "@/components/ui";
import { api } from "@/lib/api";
import { animalLabel, diseaseName, fmtDate, fmtDateTime, place, SPECIES_LABEL } from "@/lib/format";
import type { CaseDetail, Disease, PhotoFinding } from "@/lib/types";

function CaseView() {
  const { id } = useParams<{ id: string }>();
  const { diseases } = useAuth();
  const profile = useProfile();
  const [c, setCase] = useState<CaseDetail | null>(null);
  const [error, setError] = useState<string | null>(null);

  const load = useCallback(async () => {
    try {
      setCase(await api<CaseDetail>(`/cases/${id}`));
      setError(null);
    } catch (e) {
      setError((e as Error).message);
    }
  }, [id]);

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    load();
  }, [load]);

  if (!c) return error ? <ErrorBox message={error} /> : <Loading />;

  const ai = c.ai_result;
  const isVet = profile.role === "veterinarian" || profile.role === "admin";
  const open = c.status !== "closed";
  const nearby = ai?.symptom_findings.find((f) => "nearby_cases" in f)?.nearby_cases as number | undefined;
  const photoFindings: PhotoFinding[] = ai?.image_findings ?? [];
  const history = (ai?.symptom_findings ?? []).filter((f) => "history" in f) as { history: string; disease?: string; given_on?: string; count?: number }[];
  const voiceCodes = new Set(
    (ai?.symptom_findings ?? []).filter((f) => f.from_voice === true).map((f) => String(f.symptom)),
  );

  return (
    <>
      <div className="page-head">
        <div>
          <Link href={profile.role === "lab" ? "/lab" : "/vet"} className="muted small">← Back</Link>
          <h1>{c.case_number}</h1>
          <div className="row gap wrap">
            <RiskPill risk={c.risk_level} />
            <StatusPill status={c.status} />
            {c.confirmed_disease && (
              <span className="pill status-confirmed">{diseaseName(diseases, c.confirmed_disease)}</span>
            )}
            <span className="muted small">Reported {fmtDateTime(c.created_at)}</span>
          </div>
        </div>
        <button className="btn ghost" onClick={load}>Refresh</button>
      </div>
      <ErrorBox message={error} />

      <div className="grid grid-3">
        <div className="stack">
          <div className="card">
            <h2>Preliminary screening</h2>
            {ai ? (
              <>
                <div className="stats">
                  <div className="stat">
                    <div className="stat-value">{Math.round(Number(ai.risk_score))}</div>
                    <div className="stat-label">Risk score (0–100)</div>
                  </div>
                  <div className="stat">
                    <div className="stat-value">{Math.round(Number(ai.confidence) * 100)}%</div>
                    <div className="stat-label">Confidence</div>
                  </div>
                  <div className="stat">
                    <div className="stat-value">{nearby ?? 0}</div>
                    <div className="stat-label">Nearby cases (5 km, 14 days)</div>
                  </div>
                </div>
                <h3>Possible conditions</h3>
                {ai.suspected.length === 0 && <p className="muted">No clear disease pattern from the reported signs.</p>}
                {ai.suspected.map((s) => (
                  <div key={s.disease} className="match-row">
                    <div className="row">
                      <strong>{diseaseName(diseases, s.disease)}</strong>
                      <div className="spacer" />
                      <span className="muted">{Math.round(s.match * 100)}% match</span>
                    </div>
                    <div className="match-bar"><div style={{ width: `${Math.min(100, s.match * 100)}%` }} /></div>
                  </div>
                ))}
                {photoFindings.length > 0 && (
                  <>
                    <h3 style={{ marginTop: 14 }}>Photo analysis</h3>
                    <table>
                      <thead>
                        <tr><th>Area</th><th>Quality</th><th>Healthy</th><th>FMD</th><th>LSD</th></tr>
                      </thead>
                      <tbody>
                        {photoFindings.map((f, i) => (
                          <tr key={i}>
                            <td style={{ textTransform: "capitalize", fontWeight: 700 }}>{f.body_area}</td>
                            <td>{f.usable ? <span className="pill risk-low">Usable</span> : <span className="pill risk-moderate">{f.issues.join(", ").replaceAll("_", " ")}</span>}</td>
                            {(["healthy", "fmd", "lsd"] as const).map((k) => (
                              <td key={k} style={{ fontWeight: f.top === k ? 800 : 400 }}>
                                {f.probabilities ? `${Math.round((f.probabilities[k] ?? 0) * 100)}%` : "—"}
                              </td>
                            ))}
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </>
                )}
                {history.length > 0 && (
                  <>
                    <h3 style={{ marginTop: 14 }}>Health history used</h3>
                    <ul style={{ margin: "0 0 8px", paddingLeft: 18 }}>
                      {history.map((h, i) => (
                        <li key={i}>
                          {h.history === "vaccinated"
                            ? `Vaccinated against ${diseaseName(diseases, h.disease)} on ${fmtDate(h.given_on)} (match lowered)`
                            : `${h.count} serious check(s) for this animal in the last 30 days`}
                        </li>
                      ))}
                    </ul>
                  </>
                )}
                <p className="muted small">Model: {ai.model_version}{photoFindings.some((f) => f.probabilities && f.usable) ? "" : " • no usable photo analysis, symptoms only"}</p>
                <div className="disclaimer">{ai.disclaimer}</div>
              </>
            ) : (
              <p className="muted">Not screened yet.</p>
            )}
          </div>

          <div className="card">
            <h2>Reported by the farmer</h2>
            <div className="chips" style={{ marginBottom: 10 }}>
              {c.symptoms.map((s) => (
                <span key={s.code} className={s.is_red_flag ? "pill risk-urgent" : "pill"} title={voiceCodes.has(s.code) ? "Heard in the voice note" : undefined}>
                  {s.name_en}{voiceCodes.has(s.code) ? " (voice)" : ""}
                </span>
              ))}
              {c.symptoms.length === 0 && <span className="muted">No symptoms selected.</span>}
            </div>
            <dl className="kv">
              <dt>Since</dt>
              <dd>{c.symptom_duration ?? "—"}</dd>
              <dt>Notes</dt>
              <dd>{c.notes || "—"}</dd>
              {c.voice_transcript && (
                <>
                  <dt>Voice transcript</dt>
                  <dd>{c.voice_transcript}</dd>
                </>
              )}
            </dl>
            {c.voice_url && (
              <div style={{ marginTop: 12 }}>
                <label>Voice note</label>
                <audio controls src={c.voice_url} style={{ width: "100%" }} />
              </div>
            )}
            {c.photos.length > 0 && (
              <>
                <h3 style={{ marginTop: 16 }}>Photos</h3>
                <div className="photos">
                  {c.photos.map((p) => (
                    <figure key={p.id}>
                      {p.url ? (
                        <a href={p.url} target="_blank" rel="noreferrer">
                          {/* eslint-disable-next-line @next/next/no-img-element */}
                          <img src={p.url} alt={`${p.body_area} photo`} />
                        </a>
                      ) : null}
                      <figcaption>{p.body_area}</figcaption>
                    </figure>
                  ))}
                </div>
              </>
            )}
          </div>

          {(c.reviews.length > 0 || c.treatments.length > 0) && (
            <div className="card">
              <h2>Veterinary reviews</h2>
              {c.reviews.map((r) => (
                <div key={r.id} className="timeline-item">
                  <div className="muted small">{r.vet_name} • {fmtDateTime(r.created_at)}</div>
                  {r.diagnosis && <strong>{r.diagnosis}</strong>}
                  {r.disease_code && <span className="muted"> ({diseaseName(diseases, r.disease_code)})</span>}
                  <p>{r.observations}</p>
                  {r.advice && <p><strong>Advice:</strong> {r.advice}</p>}
                  {r.agrees_with_ai !== null && (
                    <p className="muted small">{r.agrees_with_ai ? "Agrees" : "Disagrees"} with the screening result</p>
                  )}
                </div>
              ))}
              {c.treatments.length > 0 && (
                <>
                  <h3>Treatments</h3>
                  <table>
                    <tbody>
                      {c.treatments.map((t) => (
                        <tr key={t.id}>
                          <td><strong>{t.medicine}</strong></td>
                          <td>{t.dosage ?? "—"}</td>
                          <td className="muted small">{fmtDate(t.start_date)} – {fmtDate(t.end_date)}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </>
              )}
            </div>
          )}

          {c.lab_requests.length > 0 && (
            <div className="card">
              <h2>Laboratory</h2>
              <table>
                <thead>
                  <tr><th>Test</th><th>Sample</th><th>Status</th><th>Result</th></tr>
                </thead>
                <tbody>
                  {c.lab_requests.map((l) => (
                    <tr key={l.id}>
                      <td><strong>{l.test_type}</strong><div className="muted small">{fmtDate(l.created_at)}</div></td>
                      <td>{l.sample_type}{l.sample_id && <div className="muted small">{l.sample_id}</div>}</td>
                      <td><LabStatusPill status={l.status} /></td>
                      <td>
                        {l.outcome ? (
                          <>
                            <strong style={{ textTransform: "capitalize" }}>{l.outcome}</strong>
                            {l.result_disease && <> • {diseaseName(diseases, l.result_disease)}</>}
                            {l.details && <div className="muted small">{l.details}</div>}
                          </>
                        ) : "—"}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}

          {isVet && open && <ReviewForm caseId={c.id} diseases={diseases} suggested={c.suspected?.[0]?.disease} onDone={load} />}
        </div>

        <div className="stack">
          <div className="card">
            <h2>Animal</h2>
            <dl className="kv">
              <dt>Name / tag</dt>
              <dd>{animalLabel(c)}{c.tag_number && c.animal_name ? ` • ${c.tag_number}` : ""}</dd>
              <dt>Species</dt>
              <dd>{SPECIES_LABEL[c.species] ?? c.species}{c.breed ? ` • ${c.breed}` : ""}</dd>
            </dl>
          </div>
          <div className="card">
            <h2>Farmer</h2>
            <dl className="kv">
              <dt>Name</dt>
              <dd>{c.farmer_name}</dd>
              <dt>Phone</dt>
              <dd>{c.farmer_phone ? <a href={`tel:${c.farmer_phone}`}>{c.farmer_phone}</a> : "—"}</dd>
              <dt>Place</dt>
              <dd>{place(c)}</dd>
              <dt>Assigned vet</dt>
              <dd>{c.assigned_vet_name ?? "Not assigned"}</dd>
            </dl>
            {c.lat !== null && c.lon !== null && (
              <div style={{ marginTop: 12 }}>
                <MiniMap lat={c.lat} lon={c.lon} risk={c.risk_level} />
              </div>
            )}
          </div>
          {isVet && open && <LabRequestForm caseId={c.id} diseases={diseases} suggested={c.suspected?.[0]?.disease} onDone={load} />}
        </div>
      </div>
    </>
  );
}

interface TreatmentRow {
  medicine: string;
  dosage: string;
  days: string;
}

function ReviewForm({ caseId, diseases, suggested, onDone }: { caseId: string; diseases: Disease[]; suggested?: string; onDone: () => void }) {
  const [observations, setObservations] = useState("");
  const [diagnosis, setDiagnosis] = useState("");
  const [disease, setDisease] = useState(suggested ?? "");
  const [advice, setAdvice] = useState("");
  const [agrees, setAgrees] = useState<"" | "yes" | "no">("");
  const [outcome, setOutcome] = useState<"keep_open" | "confirmed" | "closed">("keep_open");
  const [treatments, setTreatments] = useState<TreatmentRow[]>([]);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try {
      await api(`/cases/${caseId}/reviews`, {
        method: "POST",
        json: {
          observations,
          diagnosis: diagnosis || null,
          disease_code: disease || null,
          advice: advice || null,
          agrees_with_ai: agrees === "" ? null : agrees === "yes",
          outcome,
          treatments: treatments
            .filter((t) => t.medicine.trim())
            .map((t) => ({ medicine: t.medicine.trim(), dosage: t.dosage || null, days: t.days ? Number(t.days) : null })),
        },
      });
      setObservations("");
      setDiagnosis("");
      setAdvice("");
      setTreatments([]);
      onDone();
    } catch (err) {
      setError((err as Error).message);
    } finally {
      setBusy(false);
    }
  };

  const setRow = (i: number, patch: Partial<TreatmentRow>) =>
    setTreatments((rows) => rows.map((r, j) => (j === i ? { ...r, ...patch } : r)));

  return (
    <form className="card" onSubmit={submit}>
      <h2>Add review</h2>
      <ErrorBox message={error} />
      <div className="field">
        <label>Observations *</label>
        <textarea required minLength={3} value={observations} onChange={(e) => setObservations(e.target.value)} />
      </div>
      <div className="field-row">
        <div className="field">
          <label>Diagnosis</label>
          <input value={diagnosis} onChange={(e) => setDiagnosis(e.target.value)} placeholder="e.g. Suspected LSD" />
        </div>
        <div className="field">
          <label>Disease</label>
          <select value={disease} onChange={(e) => setDisease(e.target.value)}>
            <option value="">—</option>
            {diseases.map((d) => <option key={d.code} value={d.code}>{d.name_en}</option>)}
          </select>
        </div>
      </div>
      <div className="field">
        <label>Advice to the farmer</label>
        <textarea value={advice} onChange={(e) => setAdvice(e.target.value)} />
      </div>
      <div className="field">
        <label>Treatments</label>
        {treatments.map((t, i) => (
          <div key={i} className="treatment-row">
            <input placeholder="Medicine" value={t.medicine} onChange={(e) => setRow(i, { medicine: e.target.value })} />
            <input placeholder="Dosage" value={t.dosage} onChange={(e) => setRow(i, { dosage: e.target.value })} />
            <input placeholder="Days" type="number" min={1} max={365} value={t.days} onChange={(e) => setRow(i, { days: e.target.value })} />
            <button type="button" className="btn ghost" onClick={() => setTreatments((r) => r.filter((_, j) => j !== i))} aria-label="Remove">×</button>
          </div>
        ))}
        <button type="button" className="btn ghost" onClick={() => setTreatments((r) => [...r, { medicine: "", dosage: "", days: "" }])}>
          + Add medicine
        </button>
      </div>
      <div className="field-row">
        <div className="field">
          <label>Screening result</label>
          <select value={agrees} onChange={(e) => setAgrees(e.target.value as typeof agrees)}>
            <option value="">Not stated</option>
            <option value="yes">Agree</option>
            <option value="no">Disagree</option>
          </select>
        </div>
        <div className="field">
          <label>Case outcome</label>
          <select value={outcome} onChange={(e) => setOutcome(e.target.value as typeof outcome)}>
            <option value="keep_open">Keep open</option>
            <option value="confirmed">Confirm disease (clinical)</option>
            <option value="closed">Close case</option>
          </select>
        </div>
      </div>
      {outcome === "confirmed" && !disease && <p className="muted small">Choose the disease to confirm.</p>}
      <button className="btn" disabled={busy || (outcome === "confirmed" && !disease)}>{busy ? "Saving…" : "Save review"}</button>
    </form>
  );
}

function LabRequestForm({ caseId, diseases, suggested, onDone }: { caseId: string; diseases: Disease[]; suggested?: string; onDone: () => void }) {
  const [testType, setTestType] = useState("RT-PCR");
  const [sampleType, setSampleType] = useState("Blood");
  const [disease, setDisease] = useState(suggested ?? "");
  const [notes, setNotes] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try {
      await api(`/cases/${caseId}/lab-requests`, {
        method: "POST",
        json: { test_type: testType, sample_type: sampleType, suspected_disease: disease || null, notes: notes || null },
      });
      setNotes("");
      onDone();
    } catch (err) {
      setError((err as Error).message);
    } finally {
      setBusy(false);
    }
  };

  return (
    <form className="card" onSubmit={submit}>
      <h2>Request lab test</h2>
      <ErrorBox message={error} />
      <div className="field">
        <label>Test</label>
        <input list="tests" required value={testType} onChange={(e) => setTestType(e.target.value)} />
        <datalist id="tests">
          {["RT-PCR", "ELISA", "Blood smear", "Culture", "Rose Bengal test", "Milk CMT"].map((t) => <option key={t} value={t} />)}
        </datalist>
      </div>
      <div className="field">
        <label>Sample</label>
        <input list="samples" required value={sampleType} onChange={(e) => setSampleType(e.target.value)} />
        <datalist id="samples">
          {["Blood", "Serum", "Skin scab", "Nasal swab", "Vesicle fluid", "Milk", "Tissue"].map((t) => <option key={t} value={t} />)}
        </datalist>
      </div>
      <div className="field">
        <label>Suspected disease</label>
        <select value={disease} onChange={(e) => setDisease(e.target.value)}>
          <option value="">—</option>
          {diseases.map((d) => <option key={d.code} value={d.code}>{d.name_en}</option>)}
        </select>
      </div>
      <div className="field">
        <label>Notes for the lab</label>
        <textarea value={notes} onChange={(e) => setNotes(e.target.value)} />
      </div>
      <button className="btn" disabled={busy}>{busy ? "Sending…" : "Send request"}</button>
    </form>
  );
}

export default function CasePage() {
  return (
    <Shell roles={["veterinarian", "lab", "officer"]}>
      <CaseView />
    </Shell>
  );
}

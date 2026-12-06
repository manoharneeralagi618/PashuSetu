import type { Disease, Risk } from "./types";

export const RISK_ORDER: Risk[] = ["urgent", "high", "moderate", "low"];

export const RISK_LABEL: Record<Risk, string> = {
  urgent: "Urgent",
  high: "High",
  moderate: "Moderate",
  low: "Low",
};

/** Map and chart colour for each risk level (status colours, always shown with a text label). */
export const RISK_COLOR: Record<Risk, string> = {
  urgent: "#b91c1c",
  high: "#ea580c",
  moderate: "#ca8a04",
  low: "#15803d",
};

export const STATUS_LABEL: Record<string, string> = {
  submitted: "Submitted",
  screened: "Screened",
  vet_review: "Vet review",
  lab_pending: "Lab pending",
  confirmed: "Confirmed",
  closed: "Closed",
};

export const LAB_STATUS_LABEL: Record<string, string> = {
  requested: "Requested",
  sample_collected: "Sample collected",
  received: "Received",
  testing: "Testing",
  completed: "Completed",
  rejected: "Rejected",
};

export const SPECIES_LABEL: Record<string, string> = {
  cattle: "Cattle",
  buffalo: "Buffalo",
  goat: "Goat",
  sheep: "Sheep",
  other: "Other",
};

export function diseaseName(diseases: Disease[], code: string | null | undefined): string {
  if (!code) return "—";
  return diseases.find((d) => d.code === code)?.name_en ?? code;
}

export function fmtDate(iso: string | null | undefined): string {
  if (!iso) return "—";
  return new Date(iso).toLocaleDateString("en-IN", { day: "numeric", month: "short", year: "numeric" });
}

export function fmtDateTime(iso: string | null | undefined): string {
  if (!iso) return "—";
  return new Date(iso).toLocaleString("en-IN", {
    day: "numeric",
    month: "short",
    hour: "2-digit",
    minute: "2-digit",
  });
}

export function animalLabel(c: { animal_name?: string | null; tag_number?: string | null; species: string }): string {
  return c.animal_name || c.tag_number || SPECIES_LABEL[c.species] || c.species;
}

export function place(c: { village?: string | null; district?: string | null }): string {
  return [c.village, c.district].filter(Boolean).join(", ") || "—";
}

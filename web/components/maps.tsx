"use client";

import dynamic from "next/dynamic";
import type { Alert, CaseFeature, Cluster, Risk } from "@/lib/types";

function MapLoading() {
  return <div className="map small" style={{ background: "var(--surface-low)" }} />;
}

export const MiniMap = dynamic<{ lat: number; lon: number; risk: Risk | null }>(
  () => import("./leaflet-maps").then((m) => m.MiniMap),
  { ssr: false, loading: MapLoading },
);

export const SurveillanceMap = dynamic<{
  features: CaseFeature[];
  clusters: Cluster[];
  alerts: Alert[];
  diseaseLabel: (code: string | null) => string;
  onPick?: (lat: number, lon: number) => void;
  picked?: { lat: number; lon: number; radius_m: number } | null;
  className?: string;
}>(() => import("./leaflet-maps").then((m) => m.SurveillanceMap), { ssr: false, loading: MapLoading });

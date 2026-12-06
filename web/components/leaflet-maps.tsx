"use client";

import Link from "next/link";
import { useEffect } from "react";
import { Circle, CircleMarker, MapContainer, Popup, TileLayer, useMap, useMapEvents } from "react-leaflet";
import { fmtDate, RISK_COLOR, RISK_LABEL, STATUS_LABEL, SPECIES_LABEL } from "@/lib/format";
import type { Alert, CaseFeature, Cluster, Risk } from "@/lib/types";

const TILES = "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png";
const ATTRIBUTION = '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors';
// Haveri district, Karnataka (Haveri town, PIN 581110)
const DEFAULT_CENTER: [number, number] = [14.7937, 75.404];
const DEFAULT_ZOOM = 10;

const ALERT_COLOR = { info: "#004cca", warning: "#c2410c", critical: "#b91c1c" } as const;

function colorFor(risk: Risk | null) {
  return risk ? RISK_COLOR[risk] : "#6f7a6e";
}

export function MiniMap({ lat, lon, risk }: { lat: number; lon: number; risk: Risk | null }) {
  return (
    <MapContainer center={[lat, lon]} zoom={12} className="map small" scrollWheelZoom={false}>
      <TileLayer url={TILES} attribution={ATTRIBUTION} />
      <Circle center={[lat, lon]} radius={5000} pathOptions={{ color: "#15803d", weight: 1, fillOpacity: 0.05, dashArray: "4 4" }} />
      <CircleMarker center={[lat, lon]} radius={9} pathOptions={{ color: "#fff", weight: 2, fillColor: colorFor(risk), fillOpacity: 1 }} />
    </MapContainer>
  );
}

/** Zoom to the given points once they are known; stays on Haveri district when there are none. */
function FitToPoints({ points }: { points: [number, number][] }) {
  const map = useMap();
  const key = points.map((p) => p.join(",")).join(";");
  useEffect(() => {
    if (points.length === 0) return;
    if (points.length === 1) {
      map.setView(points[0], 12);
      return;
    }
    map.fitBounds(points, { padding: [40, 40], maxZoom: 12 });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [key, map]);
  return null;
}

function ClickPicker({ onPick }: { onPick: (lat: number, lon: number) => void }) {
  useMapEvents({ click: (e) => onPick(e.latlng.lat, e.latlng.lng) });
  return null;
}

export function SurveillanceMap({
  features,
  clusters,
  alerts,
  diseaseLabel,
  onPick,
  picked,
  className = "map",
}: {
  features: CaseFeature[];
  clusters: Cluster[];
  alerts: Alert[];
  diseaseLabel: (code: string | null) => string;
  onPick?: (lat: number, lon: number) => void;
  picked?: { lat: number; lon: number; radius_m: number } | null;
  className?: string;
}) {
  const points: [number, number][] = [
    ...features.map((f) => [f.geometry.coordinates[1], f.geometry.coordinates[0]] as [number, number]),
    ...alerts.filter((a) => a.active).map((a) => [a.lat, a.lon] as [number, number]),
  ];

  return (
    <MapContainer center={DEFAULT_CENTER} zoom={DEFAULT_ZOOM} className={className}>
      <TileLayer url={TILES} attribution={ATTRIBUTION} />
      <FitToPoints points={points} />
      {onPick && <ClickPicker onPick={onPick} />}

      {alerts.filter((a) => a.active).map((a) => (
        <Circle
          key={a.id}
          center={[a.lat, a.lon]}
          radius={a.radius_m}
          pathOptions={{ color: ALERT_COLOR[a.severity], weight: 1.5, fillOpacity: 0.04, dashArray: "6 6" }}
        >
          <Popup>
            <strong>{a.title}</strong>
            <br />
            {a.message}
            <br />
            <small>{(a.radius_m / 1000).toFixed(1)} km • {fmtDate(a.created_at)}</small>
          </Popup>
        </Circle>
      ))}

      {clusters.map((c) => (
        <Circle
          key={c.cluster_id}
          center={[c.lat, c.lon]}
          radius={c.radius_m + 800}
          pathOptions={{ color: "#b91c1c", weight: 2, fillColor: "#b91c1c", fillOpacity: 0.12 }}
        >
          <Popup>
            <strong>Possible outbreak cluster</strong>
            <br />
            {c.case_count} high-risk cases, {c.confirmed_count} confirmed
            <br />
            {(c.diseases ?? []).map((d) => diseaseLabel(d)).join(", ") || "Mixed"}
            <br />
            <small>{fmtDate(c.first_case_at)} – {fmtDate(c.last_case_at)}</small>
          </Popup>
        </Circle>
      ))}

      {features.map((f) => {
        const p = f.properties;
        const [lon, lat] = f.geometry.coordinates;
        return (
          <CircleMarker
            key={p.id}
            center={[lat, lon]}
            radius={p.status === "confirmed" ? 9 : 7}
            pathOptions={{ color: "#fff", weight: 2, fillColor: colorFor(p.risk_level), fillOpacity: 0.95 }}
          >
            <Popup>
              <strong>{p.case_number}</strong>
              <br />
              {p.risk_level ? `${RISK_LABEL[p.risk_level]} risk` : "Not screened"} • {STATUS_LABEL[p.status] ?? p.status}
              <br />
              {SPECIES_LABEL[p.species] ?? p.species} • {[p.village, p.district].filter(Boolean).join(", ")}
              <br />
              {p.confirmed_disease
                ? `Confirmed: ${diseaseLabel(p.confirmed_disease)}`
                : p.top_suspected
                  ? `Suspected: ${diseaseLabel(p.top_suspected)}`
                  : ""}
              <br />
              <small>{fmtDate(p.created_at)}</small> • <Link href={`/cases/${p.id}`}>Open case</Link>
            </Popup>
          </CircleMarker>
        );
      })}

      {picked && (
        <>
          <Circle center={[picked.lat, picked.lon]} radius={picked.radius_m} pathOptions={{ color: "#004cca", weight: 2, fillOpacity: 0.1 }} />
          <CircleMarker center={[picked.lat, picked.lon]} radius={6} pathOptions={{ color: "#fff", weight: 2, fillColor: "#004cca", fillOpacity: 1 }} />
        </>
      )}
    </MapContainer>
  );
}

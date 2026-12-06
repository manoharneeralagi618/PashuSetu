import type { Risk } from "@/lib/types";
import { LAB_STATUS_LABEL, RISK_LABEL, STATUS_LABEL } from "@/lib/format";

export function Emblem({ size = 44 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 48 48" aria-hidden="true">
      <rect width="48" height="48" rx="14" fill="#15803d" />
      <path
        d="M14 30c0-7 4.5-12 10-12s10 5 10 12"
        stroke="#fff"
        strokeWidth="3"
        fill="none"
        strokeLinecap="round"
      />
      <path d="M10 30h28" stroke="#fff" strokeWidth="3" strokeLinecap="round" />
      <path d="M24 18v-5M20.5 15.5h7" stroke="#bbf7d0" strokeWidth="2.5" strokeLinecap="round" />
    </svg>
  );
}

export function RiskPill({ risk }: { risk: Risk | null }) {
  if (!risk) return <span className="pill">Not screened</span>;
  return <span className={`pill risk-${risk}`}>{RISK_LABEL[risk]}</span>;
}

export function StatusPill({ status }: { status: string }) {
  return <span className={`pill status-${status}`}>{STATUS_LABEL[status] ?? status}</span>;
}

export function LabStatusPill({ status }: { status: string }) {
  return <span className={`pill lab-${status}`}>{LAB_STATUS_LABEL[status] ?? status}</span>;
}

export function ErrorBox({ message }: { message: string | null }) {
  if (!message) return null;
  return <div className="error-box">{message}</div>;
}

export function Loading() {
  return (
    <div className="loading">
      <div className="spinner" />
    </div>
  );
}

export function Empty({ text }: { text: string }) {
  return <div className="empty">{text}</div>;
}

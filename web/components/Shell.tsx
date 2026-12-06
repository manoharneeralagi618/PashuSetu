"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect } from "react";
import type { Role } from "@/lib/types";
import { useAuth } from "./AuthProvider";
import { Emblem } from "./ui";

const NAV: { href: string; label: string; roles: Role[] }[] = [
  { href: "/vet", label: "Case queue", roles: ["veterinarian", "admin"] },
  { href: "/lab", label: "Lab requests", roles: ["lab", "veterinarian", "officer", "admin"] },
  { href: "/officer", label: "Surveillance", roles: ["officer", "veterinarian", "admin"] },
  { href: "/alerts", label: "Alerts", roles: ["officer", "veterinarian", "admin"] },
];

const ROLE_LABEL: Record<Role, string> = {
  farmer: "Farmer",
  veterinarian: "Veterinarian",
  lab: "Laboratory",
  officer: "Animal husbandry officer",
  admin: "Administrator",
};

export function homeFor(role: Role): string {
  if (role === "veterinarian") return "/vet";
  if (role === "lab") return "/lab";
  return "/officer";
}

/** Page frame for signed-in professionals. Redirects to login when signed out. */
export function Shell({ roles, children }: { roles: Role[]; children: React.ReactNode }) {
  const { state, signOut, reload } = useAuth();
  const router = useRouter();
  const path = usePathname();

  useEffect(() => {
    if (state.status === "signedOut") router.replace("/");
  }, [state.status, router]);

  if (state.status === "loading" || state.status === "signedOut") {
    return <div className="center-screen"><div className="spinner" /></div>;
  }
  if (state.status === "error") {
    return (
      <div className="center-screen">
        <div className="card narrow">
          <h2>Something went wrong</h2>
          <p className="muted">{state.message}</p>
          <div className="row gap">
            <button className="btn" onClick={reload}>Retry</button>
            <button className="btn ghost" onClick={signOut}>Sign out</button>
          </div>
        </div>
      </div>
    );
  }

  const { profile } = state;
  if (profile.role === "farmer") {
    return (
      <div className="center-screen">
        <div className="card narrow">
          <Emblem />
          <h2>Use the mobile app</h2>
          <p className="muted">This dashboard is for veterinarians, laboratories and officers. Farmers use the PashuSetu Android app.</p>
          <button className="btn ghost" onClick={signOut}>Sign out</button>
        </div>
      </div>
    );
  }
  const allowed = roles.includes(profile.role) || profile.role === "admin";
  const nav = NAV.filter((n) => n.roles.includes(profile.role));

  return (
    <div className="layout">
      <aside className="sidebar">
        <Link href={homeFor(profile.role)} className="brand">
          <Emblem size={36} />
          <div>
            <div className="brand-name">PashuSetu</div>
            <div className="brand-sub">Livestock health</div>
          </div>
        </Link>
        <nav>
          {nav.map((n) => (
            <Link key={n.href} href={n.href} className={path.startsWith(n.href) ? "nav-item active" : "nav-item"}>
              {n.label}
            </Link>
          ))}
        </nav>
        <div className="sidebar-foot">
          <div className="who">{profile.full_name}</div>
          <div className="muted small">{ROLE_LABEL[profile.role]}</div>
          <div className="muted small">{profile.email}</div>
          <button className="btn ghost small-btn" onClick={signOut}>Sign out</button>
        </div>
      </aside>
      <main className="content">
        {allowed ? children : <div className="card"><p>Your role does not have access to this page.</p></div>}
      </main>
    </div>
  );
}

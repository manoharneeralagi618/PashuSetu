"use client";

import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { useAuth } from "@/components/AuthProvider";
import { homeFor } from "@/components/Shell";
import { Emblem, ErrorBox } from "@/components/ui";

export default function LoginPage() {
  const { state, signIn, signOut } = useAuth();
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (state.status === "signedIn" && state.profile.role !== "farmer") router.replace(homeFor(state.profile.role));
  }, [state, router]);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setError(null);
    const err = await signIn(email.trim(), password);
    if (err) setError(err);
    setBusy(false);
  };

  const farmerSignedIn = state.status === "signedIn" && state.profile.role === "farmer";

  return (
    <div className="login-wrap">
      <section className="login-side">
        <Emblem size={64} />
        <h1 style={{ marginTop: 20 }}>PashuSetu</h1>
        <p>
          Early livestock disease screening, veterinary review, laboratory confirmation and outbreak surveillance in one
          place.
        </p>
        <p className="small" style={{ marginTop: 24 }}>
          Dashboard for veterinarians, laboratories and animal husbandry officers.
        </p>
      </section>
      <section className="login-form">
        <form className="card" onSubmit={submit}>
          <h2>Sign in</h2>
          {farmerSignedIn && (
            <>
              <ErrorBox message="This is a farmer account. Farmers use the PashuSetu mobile app." />
              <button type="button" className="btn ghost" style={{ width: "100%", marginBottom: 12 }} onClick={signOut}>
                Sign out
              </button>
            </>
          )}
          {state.status === "error" && <ErrorBox message={state.message} />}
          <ErrorBox message={error} />
          <div className="field">
            <label htmlFor="email">Email</label>
            <input id="email" type="email" autoComplete="email" required value={email} onChange={(e) => setEmail(e.target.value)} />
          </div>
          <div className="field">
            <label htmlFor="password">Password</label>
            <input
              id="password"
              type="password"
              autoComplete="current-password"
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
            />
          </div>
          <button className="btn" style={{ width: "100%" }} disabled={busy || state.status === "loading"}>
            {busy ? "Signing in…" : "Sign in"}
          </button>
          <p className="muted small" style={{ marginTop: 14 }}>
            Professional accounts are created by the administrator.
          </p>
        </form>
      </section>
    </div>
  );
}

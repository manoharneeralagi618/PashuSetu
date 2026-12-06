"use client";

import { createContext, useCallback, useContext, useEffect, useState } from "react";
import { api } from "@/lib/api";
import { supabase } from "@/lib/supabase";
import type { Disease, Profile } from "@/lib/types";

type State =
  | { status: "loading" }
  | { status: "signedOut" }
  | { status: "error"; message: string }
  | { status: "signedIn"; profile: Profile };

interface AuthValue {
  state: State;
  diseases: Disease[];
  signIn: (email: string, password: string) => Promise<string | null>;
  signOut: () => Promise<void>;
  reload: () => Promise<void>;
}

const AuthContext = createContext<AuthValue | null>(null);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<State>({ status: "loading" });
  const [diseases, setDiseases] = useState<Disease[]>([]);

  const load = useCallback(async () => {
    const { data } = await supabase.auth.getSession();
    if (!data.session) {
      setState({ status: "signedOut" });
      return;
    }
    try {
      const [profile, ds] = await Promise.all([api<Profile>("/me"), api<Disease[]>("/diseases")]);
      setDiseases(ds);
      setState({ status: "signedIn", profile });
    } catch (e) {
      setState({ status: "error", message: e instanceof Error ? e.message : "Could not load your profile" });
    }
  }, []);

  useEffect(() => {
    // eslint-disable-next-line react-hooks/set-state-in-effect
    load();
    const { data } = supabase.auth.onAuthStateChange((event) => {
      if (event === "SIGNED_OUT") setState({ status: "signedOut" });
    });
    return () => data.subscription.unsubscribe();
  }, [load]);

  const signIn = async (email: string, password: string) => {
    const { error } = await supabase.auth.signInWithPassword({ email, password });
    if (error) return error.message;
    setState({ status: "loading" });
    await load();
    return null;
  };

  const signOut = async () => {
    await supabase.auth.signOut();
    setState({ status: "signedOut" });
  };

  return (
    <AuthContext.Provider value={{ state, diseases, signIn, signOut, reload: load }}>{children}</AuthContext.Provider>
  );
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth must be used inside AuthProvider");
  return ctx;
}

/** Profile of the signed-in user. Only call inside pages wrapped by Shell. */
export function useProfile(): Profile {
  const { state } = useAuth();
  if (state.status !== "signedIn") throw new Error("Not signed in");
  return state.profile;
}

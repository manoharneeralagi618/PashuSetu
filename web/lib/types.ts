export type Role = "farmer" | "veterinarian" | "lab" | "officer" | "admin";
export type Risk = "low" | "moderate" | "high" | "urgent";

export interface Profile {
  id: string;
  email: string;
  role: Role;
  full_name: string;
  phone: string | null;
  village: string | null;
  district: string | null;
}

export interface Disease {
  code: string;
  name_en: string;
  name_kn: string | null;
  name_hi: string | null;
  notifiable: boolean;
}

export interface Suspected {
  disease: string;
  match: number;
}

export interface CaseSummary {
  id: string;
  case_number: string;
  status: string;
  risk_level: Risk | null;
  risk_score: number | null;
  confirmed_disease: string | null;
  created_at: string;
  assigned_vet_id: string | null;
  assigned_vet_name: string | null;
  animal_id: string;
  animal_name: string | null;
  tag_number: string | null;
  species: string;
  breed: string | null;
  farmer_name: string;
  village: string | null;
  district: string | null;
  lat: number | null;
  lon: number | null;
  suspected: Suspected[] | null;
}

export interface PhotoFinding {
  body_area: string;
  usable: boolean;
  issues: string[];
  probabilities?: Record<string, number>;
  top?: string;
  model?: string;
}

export interface AiResult {
  model_version: string;
  risk_level: Risk;
  risk_score: number;
  confidence: number;
  suspected: Suspected[];
  image_findings: PhotoFinding[];
  symptom_findings: Record<string, unknown>[];
  advice: string | null;
  disclaimer: string;
  created_at: string;
}

export interface LabRequest {
  id: string;
  case_id?: string;
  case_number?: string;
  test_type: string;
  sample_type: string;
  suspected_disease: string | null;
  status: string;
  sample_id: string | null;
  notes: string | null;
  created_at: string;
  requested_by_name?: string;
  species?: string;
  breed?: string | null;
  tag_number?: string | null;
  village?: string | null;
  district?: string | null;
  outcome: string | null;
  result_disease: string | null;
  method: string | null;
  details: string | null;
  reported_at: string | null;
}

export interface CaseDetail extends CaseSummary {
  symptom_duration: string | null;
  notes: string | null;
  voice_transcript: string | null;
  farmer_phone?: string | null;
  photos: { id: string; body_area: string; url: string | null }[];
  voice_url: string | null;
  symptoms: { code: string; name_en: string; is_red_flag: boolean }[];
  ai_result: AiResult | null;
  reviews: {
    id: string;
    observations: string;
    diagnosis: string | null;
    disease_code: string | null;
    advice: string | null;
    agrees_with_ai: boolean | null;
    created_at: string;
    vet_name: string;
  }[];
  treatments: { id: string; medicine: string; dosage: string | null; start_date: string | null; end_date: string | null; notes: string | null }[];
  lab_requests: LabRequest[];
}

export interface Alert {
  id: string;
  title: string;
  message: string;
  severity: "info" | "warning" | "critical";
  disease_code: string | null;
  disease_name: string | null;
  radius_m: number;
  active: boolean;
  created_at: string;
  expires_at: string | null;
  created_by_name: string;
  lat: number;
  lon: number;
}

export interface Cluster {
  cluster_id: number;
  case_count: number;
  confirmed_count: number;
  first_case_at: string;
  last_case_at: string;
  case_ids: string[];
  diseases: string[] | null;
  lat: number;
  lon: number;
  radius_m: number;
}

export interface CaseFeature {
  type: "Feature";
  geometry: { type: "Point"; coordinates: [number, number] };
  properties: {
    id: string;
    case_number: string;
    status: string;
    risk_level: Risk | null;
    risk_score: number | null;
    confirmed_disease: string | null;
    created_at: string;
    species: string;
    village: string | null;
    district: string | null;
    top_suspected: string | null;
  };
}

export interface Summary {
  by_status: { status: string; n: number }[];
  by_risk: { risk_level: Risk; n: number }[];
  by_disease: { disease: string; n: number }[];
  per_day: { day: string; n: number; high_risk: number }[];
}

import type { NextConfig } from "next";

const nextConfig = {
  agentRules: false,
  experimental: {
    agentUpgrade: false,
  },
} as NextConfig;

export default nextConfig;

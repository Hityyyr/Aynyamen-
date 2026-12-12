import type { NextConfig } from "next";

const csp = [
  "default-src 'self'",
  "img-src 'self' data: blob: https://tile.openstreetmap.org https://*.tile.openstreetmap.org",
  "script-src 'self' 'unsafe-inline'",
  "style-src 'self' 'unsafe-inline'",
  "connect-src 'self' https://nominatim.openstreetmap.org",
  "font-src 'self'",
  // Arena displays the app in a cross-origin iframe. Keep an explicit allowlist
  // rather than blocking the preview or allowing arbitrary websites to frame it.
  "frame-ancestors 'self' https://arena.ai https://*.arena.ai",
  "base-uri 'self'",
  "form-action 'self'",
  "object-src 'none'",
].join("; ");

const nextConfig: NextConfig = {
  turbopack: { root: process.cwd() },
  outputFileTracingExcludes: { "/*": [".private/**/*", "uploads/**/*", "backups/**/*", "artifacts/**/*", ".env", "public/downloads/**/*"] },
  async headers() {
    return [
      {
        source: "/:path*",
        headers: [
          // CSP frame-ancestors above enforces the trusted embedding origins.
          // DENY/SAMEORIGIN here would conflict with Arena's cross-origin preview.
          { key: "X-Content-Type-Options", value: "nosniff" },
          { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
          {
            key: "Permissions-Policy",
            value: "geolocation=(self), camera=(), microphone=()",
          },
          { key: "Content-Security-Policy", value: csp },
          {
            key: "Strict-Transport-Security",
            value: "max-age=63072000; includeSubDomains; preload",
          },
        ],
      },
    ];
  },
};

export default nextConfig;

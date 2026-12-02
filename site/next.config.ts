import type { NextConfig } from "next";

// Audio and screenshots never change in place (a new file gets a new name),
// so browsers may keep them for a year.
const IMMUTABLE = [{ key: "Cache-Control", value: "public, max-age=31536000, immutable" }];

const SECURITY = [
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  { key: "X-Frame-Options", value: "DENY" },
  { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=(), interest-cohort=()" },
  { key: "Strict-Transport-Security", value: "max-age=63072000; includeSubDomains; preload" },
  // Report-only first: it logs violations in the console without blocking
  // anything, so it can be tightened once it's been quiet for a while.
  {
    key: "Content-Security-Policy-Report-Only",
    value:
      "default-src 'self'; script-src 'self' 'unsafe-inline' https://open.spotify.com; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; media-src 'self'; font-src 'self'; connect-src 'self'; frame-src https://open.spotify.com; frame-ancestors 'none'; base-uri 'self'; form-action 'self'",
  },
];

const nextConfig: NextConfig = {
  poweredByHeader: false,
  // The whole Tailwind stylesheet is ~12 KB, so inlining it in <head> saves a
  // render-blocking request for first-time visitors (most of this site's
  // traffic). See node_modules/next/dist/docs/.../inlineCss.md.
  experimental: { inlineCss: true },
  // No 3840w variants: the widest image slot is ~1100px, so 2x is enough.
  images: { deviceSizes: [640, 750, 828, 1080, 1200, 1920, 2048] },
  async headers() {
    return [
      { source: "/:path*", headers: SECURITY },
      { source: "/audio/:path*", headers: IMMUTABLE },
      { source: "/screens/:path*", headers: IMMUTABLE },
    ];
  },
};

export default nextConfig;

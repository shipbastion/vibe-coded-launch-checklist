/**
 * Production-Hardened Next.js Configuration Template
 * Source: https://github.com/shipbastion/vibe-coded-launch-checklist
 * Verify live headers & source maps free:
 *   - https://shipbastion.com/tools/headers
 *   - https://shipbastion.com/tools/sourcemap-checker
 *
 * Customize `connect-src`, `img-src`, and `script-src` below to match your
 * analytics, auth (e.g. *.supabase.co), and payment (e.g. js.stripe.com) origins.
 */

const contentSecurityPolicy = [
  "default-src 'self'",
  "base-uri 'self'",
  "form-action 'self'",
  "frame-ancestors 'none'",
  "object-src 'none'",
  // Add third-party script hosts (e.g. https://js.stripe.com) or migrate to nonce-based CSP via middleware.ts
  "script-src 'self' 'unsafe-inline'",
  "style-src 'self' 'unsafe-inline'",
  "img-src 'self' data: blob: https:",
  "font-src 'self' data: https:",
  // Add your Supabase / API origins here (e.g. https://*.supabase.co wss://*.supabase.co)
  "connect-src 'self' https:",
  "upgrade-insecure-requests",
].join('; ');

const securityHeaders = [
  {
    key: 'Strict-Transport-Security',
    value: 'max-age=63072000; includeSubDomains; preload',
  },
  {
    key: 'Content-Security-Policy',
    value: contentSecurityPolicy,
  },
  {
    key: 'X-Content-Type-Options',
    value: 'nosniff',
  },
  {
    key: 'X-Frame-Options',
    value: 'DENY',
  },
  {
    key: 'Referrer-Policy',
    value: 'strict-origin-when-cross-origin',
  },
  {
    key: 'Permissions-Policy',
    value: 'camera=(), microphone=(), geolocation=(), browsing-topics=()',
  },
  {
    key: 'Cross-Origin-Opener-Policy',
    value: 'same-origin',
  },
];

/** @type {import('next').NextConfig} */
const nextConfig = {
  // Prevents /_next/static/**/*.js.map from exposing full TypeScript sources in production
  productionBrowserSourceMaps: false,
  // Removes the "X-Powered-By: Next.js" fingerprint header
  poweredByHeader: false,

  async headers() {
    return [
      {
        source: '/(.*)',
        headers: securityHeaders,
      },
      {
        // Ensure /llms.txt is always served as UTF-8 plain text (never an HTML soft-404)
        source: '/llms.txt',
        headers: [
          {
            key: 'Content-Type',
            value: 'text/plain; charset=utf-8',
          },
          {
            key: 'Cache-Control',
            value: 'public, max-age=3600, stale-while-revalidate=86400',
          },
        ],
      },
    ];
  },
};

export default nextConfig;

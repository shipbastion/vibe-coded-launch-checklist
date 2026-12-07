# 2026 Vibe-Coded & Indie SaaS Pre-Launch Security, DMARC & AI Search Checklist

[![Live Interactive Companion](https://img.shields.io/badge/Live_Guide-GitHub_Pages-4f46e5?logo=githubpages&logoColor=white)](https://shipbastion.github.io/vibe-coded-launch-checklist/)
[![100-App Benchmark](https://img.shields.io/badge/Empirical_Study-N%3D100_Apps-0f172a)](https://shipbastion.com/benchmarks/100-indie-apps)
[![ShipBastion Live Grade](https://shipbastion.com/api/badge.svg?url=shipbastion.com)](https://shipbastion.com/?scan=shipbastion.com)
[![License: MIT](https://img.shields.io/badge/Code_License-MIT-10b981.svg)](./LICENSE)
[![Dataset: CC BY 4.0](https://img.shields.io/badge/Dataset-CC_BY_4.0-2563eb.svg)](./data/benchmark-n100-summary.json)
[![Watch Walkthroughs](https://img.shields.io/badge/YouTube-%40ShipBastion-ef4444?logo=youtube&logoColor=white)](https://www.youtube.com/@ShipBastion)

> **ShipBastion — Passive pre-launch security, Supabase RLS, DMARC & AI search (`llms.txt`) audit for indie SaaS & AI-built apps.**  
> Built for teams shipping fast with **Next.js, Vite, Cursor, Lovable, Bolt, v0, Claude Code, and Supabase** — copy-pasteable configs, Cursor rules, GitHub Actions CI gates, and zero-signup passive checks.  
> Native **8-language support**: `EN · FR · ES · PT · 日本語 · 한국어 · 繁體中文 · 简体中文`

---

## Why This Checklist Exists: The 2026 N=100 Empirical Benchmark

In December 2026, ShipBastion ran passive, read-only audits across **100 live newly launched indie SaaS & AI-built web apps** ([full interactive study & methodology](https://shipbastion.com/benchmarks/100-indie-apps)):

| Launch Hygiene Metric (N = 100 Apps) | Cohort Result | Production Risk |
| :--- | :---: | :--- |
| **Fail enforcing DMARC** (`_dmarc` missing or stuck on `p=none`) | **77%** | Signup OTPs, magic links & invoices land in Gmail/Yahoo spam; domain spoofable |
| **Lack `/llms.txt` & AI search signals** (incl. 8% SPA HTML soft-404s) | **61%** | Invisible or hallucinated in ChatGPT Search, Perplexity & Claude |
| **Ship `0/5` core HTTP security headers** | **40%** | Zero HSTS, CSP, clickjacking defense, MIME-sniffing lock, or Referrer-Policy |
| **Legacy TLS / missing HSTS preload** | **34%** | Transport downgrade exposure & inconsistent HTTPS canonicalization |
| **Expose public `.js.map` or client bundle leaks** | **29%** | Full client TypeScript source trees & leaked `NEXT_PUBLIC_`/`VITE_` credentials |
| **Pass all 4 launch pillars together (`92+/100`)** | **3%** | Indie median composite score is **`51/100`** vs Top 3% **`92+/100`** |

The anonymized summary dataset is published in this repository under **CC BY 4.0**:
- JSON: [`data/benchmark-n100-summary.json`](./data/benchmark-n100-summary.json)
- CSV: [`data/benchmark-n100-summary.csv`](./data/benchmark-n100-summary.csv)
- Dedicated Open Dataset Repository & Explorer: **[`shipbastion/indie-saas-security-dataset`](https://github.com/shipbastion/indie-saas-security-dataset)** ([Interactive Explorer](https://shipbastion.github.io/indie-saas-security-dataset/))
- Canonical Study & Live Domain Comparison: **[https://shipbastion.com/benchmarks/100-indie-apps](https://shipbastion.com/benchmarks/100-indie-apps)**

---

## 60-Second Drop-In Hardening Pack (Copy Into Your Repo)

Every file in this repository is **MIT-licensed** and ready to paste straight into production:

| File | Drop Destination | What It Fixes |
| :--- | :--- | :--- |
| [`.cursor/rules/shipbastion-prelaunch.mdc`](./.cursor/rules/shipbastion-prelaunch.mdc) | `.cursor/rules/` | Stops AI coding agents from leaking API keys, shipping `.js.map`, skipping Supabase RLS, omitting security headers, or forgetting `/llms.txt` |
| [`workflows/shipbastion-prelaunch.yml`](./workflows/shipbastion-prelaunch.yml) | `.github/workflows/shipbastion-prelaunch.yml` | Automated PR & weekly drift gate via [`shipbastion/shipbastion-action@v1`](https://github.com/shipbastion/shipbastion-action) |
| [`templates/next.config.mjs`](./templates/next.config.mjs) | Project root | Disables `productionBrowserSourceMaps` & `poweredByHeader`, ships full security headers & UTF-8 `/llms.txt` MIME type |
| [`templates/vercel.json`](./templates/vercel.json) | Project root | Hardens Vercel edge headers (`HSTS`, `CSP`, `XFO`, `XCTO`, `Referrer-Policy`) and prevents SPA soft-404s on `/llms.txt` & `/robots.txt` |
| [`templates/supabase-rls-lockdown.sql`](./templates/supabase-rls-lockdown.sql) | Supabase SQL / migrations | Audits unprotected `public.*` tables, revokes unintended `anon` grants, and locks RLS with `(select auth.uid())` |
| [`templates/llms.txt`](./templates/llms.txt) | `public/llms.txt` | Spec-compliant [`llmstxt.org`](https://llmstxt.org) map for ChatGPT, Perplexity & Claude citations |

---

## The 4-Pillar Pre-Launch Checklist

### Pillar 1: Web Security, JS Bundle Secrets, SourceMaps & Supabase RLS
*(Indie median: **54/100** → Top 3%: **94/100** · +40 pt gap)*

- [ ] **Disable public production source maps**: set `productionBrowserSourceMaps: false` in [`next.config.mjs`](./templates/next.config.mjs) or `build.sourcemap: false` in Vite (`/_next/static/**/*.js.map` returns `404`).
- [ ] **Audit client bundles for leaked secrets**: verify zero `SUPABASE_SERVICE_ROLE_KEY`, Stripe `sk_live_`/`rk_live_`, OpenAI `sk-`, Anthropic `sk-ant-`, Resend/Postmark keys, or DB URLs appear in `NEXT_PUBLIC_*` / `VITE_*` bundles.
- [ ] **Lock down Supabase Row-Level Security (RLS)**: run the audit queries in [`templates/supabase-rls-lockdown.sql`](./templates/supabase-rls-lockdown.sql) so zero `public.*` tables lack RLS and private tables revoke `anon` access.
- [ ] **Ship all 5 core HTTP security headers**: `Strict-Transport-Security` (`max-age=63072000; includeSubDomains; preload`), `Content-Security-Policy` (with `frame-ancestors 'none'` and `object-src 'none'`), `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, and `Referrer-Policy: strict-origin-when-cross-origin`.
- [ ] **Block dotfiles & debug leaks**: ensure `/.env`, `/.git/config`, `/.DS_Store`, and backup dumps return `404`/`403` and `X-Powered-By` is stripped.
- [ ] **Verify free (zero signup)**: [Vibe App Pre-Launch Audit](https://shipbastion.com/tools/vibe-app-audit) · [Supabase RLS Checker](https://shipbastion.com/tools/supabase-rls-checker) · [Firebase Rules Checker](https://shipbastion.com/tools/firebase-rules-checker) · [SourceMap & JS Leak Checker](https://shipbastion.com/tools/sourcemap-checker) · [Next.js CSP Builder](https://shipbastion.com/tools/nextjs-csp-builder) · [HTTP Security Headers Checker](https://shipbastion.com/tools/headers)

---

### Pillar 2: Email Deliverability (`SPF`, `DKIM`, `DMARC` & DNSBL)
*(Indie median: **38/100** → Top 3%: **96/100** · +58 pt gap — **#1 launch blind spot**)*

- [ ] **Keep SPF under the 10-DNS-lookup ceiling (RFC 7208)**: avoid silent `PermError` when combining Google Workspace + Resend/Postmark + HubSpot/Stripe. Flatten excess includes via [SPF 10-Lookup Flattener](https://shipbastion.com/tools/spf-flattener).
- [ ] **Publish a single SPF TXT record** ending in `~all` (during rollout) or `-all` (strict) — never publish two `v=spf1` records on the same domain.
- [ ] **Authenticate DKIM for every active sender** (transactional ESP + workspace email + billing) with 2048-bit keys where supported.
- [ ] **Move `_dmarc` off `p=none` to enforcement**:
  ```dns
  ; _dmarc.yourdomain.com TXT (TTL 300)
  ; Monitor RUA XML reports for 14 days, then upgrade p=quarantine -> p=reject
  v=DMARC1; p=quarantine; sp=quarantine; pct=100; adkim=r; aspf=r; rua=mailto:dmarc@yourdomain.com
  ```
- [ ] **Protect non-sending domains** with null SPF (`v=spf1 -all`) and `v=DMARC1; p=reject; sp=reject;` so attackers cannot spoof your apex or parked brand domains.
- [ ] **Inspect real delivered email headers & aggregate RUA XML reports** before launching marketing or onboarding drips.
- [ ] **Verify free (zero signup)**: [DMARC RUA XML Report Analyzer](https://shipbastion.com/tools/dmarc-analyzer) · [SPF 10-Lookup Flattener](https://shipbastion.com/tools/spf-flattener) · [Email Header Analyzer](https://shipbastion.com/tools/header-analyzer)

---

### Pillar 3: AI Search & GEO Readiness (`/llms.txt`, AI Crawlers & JSON-LD)
*(Indie median: **44/100** → Top 3%: **91/100** · +47 pt gap)*

- [ ] **Publish a clean `/llms.txt` at your root**: start from [`templates/llms.txt`](./templates/llms.txt) and confirm `curl -i https://yourdomain.com/llms.txt` returns `HTTP/2 200` with `Content-Type: text/plain` or `text/markdown` — **never** an SPA `index.html` soft-404 (8% of audited indie apps hit this trap).
- [ ] **Check `robots.txt` & WAF rules for AI search crawlers**: ensure `OAI-SearchBot`, `PerplexityBot`, `ClaudeBot`, and `GPTBot` are not unintentionally blocked by Cloudflare managed bot defaults or wildcard `Disallow` rules.
- [ ] **Declare `Sitemap:` inside `/robots.txt`** and verify `/sitemap.xml` returns valid XML (`200 OK`, no HTML fallback).
- [ ] **Ship valid Schema.org JSON-LD** (`SoftwareApplication`, `Organization`, `WebSite`, `FAQPage`) plus complete Open Graph (`og:title`, `og:description`, `og:image`) and `<link rel="canonical">`.
- [ ] **Verify free (zero signup)**: [AI Crawler & `/llms.txt` Checker](https://shipbastion.com/tools/ai-crawler-check) · [`/llms.txt` Generator](https://shipbastion.com/tools/llms-txt-generator)

---

### Pillar 4: TLS 1.3, Transport Hygiene, CI Gates & AI Editor Guardrails
*(Indie median: **68/100** → Top 3%: **95/100** · +27 pt gap)*

- [ ] **Force permanent `301`/`308` HTTP → HTTPS redirects** on port 80 (15% of audited launches still answer plaintext `HTTP 200`).
- [ ] **Verify TLS 1.2/1.3 certificate chain & HSTS preload readiness** (`max-age=63072000; includeSubDomains; preload`) with clean apex ↔ `www` canonicalization.
- [ ] **Check for dangling CNAME records** on unused preview/docs/marketing subdomains before deleting third-party PaaS projects.
- [ ] **Install `.cursor/rules/shipbastion-prelaunch.mdc`** in your repo so every new AI-generated PR enforces these defaults automatically.
- [ ] **Add a 5-line CI gate** using [`shipbastion/shipbastion-action@v1`](https://github.com/shipbastion/shipbastion-action) (ready-to-drop template: [`workflows/shipbastion-prelaunch.yml`](./workflows/shipbastion-prelaunch.yml) → `.github/workflows/shipbastion-prelaunch.yml`).
- [ ] **Connect the Remote MCP server in your AI editor** (`https://api.shipbastion.com/mcp` via [`shipbastion/shipbastion-mcp`](https://github.com/shipbastion/shipbastion-mcp)) to audit staging/production directly from Cursor, Claude Code, Windsurf, VS Code, or Antigravity.

---

## 11 Free Zero-Signup ShipBastion Developer Tools & Playbooks

Run any passive check in seconds — no account, no SDK, no intrusive payloads — available natively in **8 languages (`EN · FR · ES · PT · 日本語 · 한국어 · 繁體中文 · 简体中文`)**:

| Free Tool | What It Checks | Direct Link |
| :--- | :--- | :--- |
| **Vibe App Pre-Launch Audit** | End-to-end launch scan tailored for Cursor, Lovable, Bolt, v0 & Next.js apps | [shipbastion.com/tools/vibe-app-audit](https://shipbastion.com/tools/vibe-app-audit) |
| **Supabase RLS Checker** | Passive `anon` key detection, exposed PostgREST schemas & open table risk | [shipbastion.com/tools/supabase-rls-checker](https://shipbastion.com/tools/supabase-rls-checker) |
| **Firebase Rules Checker** | Passive audit of public Firestore & Realtime Database read/write rules | [shipbastion.com/tools/firebase-rules-checker](https://shipbastion.com/tools/firebase-rules-checker) |
| **SourceMap & JS Leak Checker** | Public `.js.map` source maps & leaked client-bundle secrets | [shipbastion.com/tools/sourcemap-checker](https://shipbastion.com/tools/sourcemap-checker) |
| **Next.js CSP Builder** | Generates hardened, non-breaking Content-Security-Policy configs for `next.config.mjs` | [shipbastion.com/tools/nextjs-csp-builder](https://shipbastion.com/tools/nextjs-csp-builder) |
| **Security Headers Checker** | HSTS, CSP AST, XFO, XCTO, Referrer-Policy, Permissions-Policy & TLS 443 | [shipbastion.com/tools/headers](https://shipbastion.com/tools/headers) |
| **AI Crawler & `/llms.txt` Check** | `/llms.txt` validation (catches SPA soft-404s) & AI search bot access | [shipbastion.com/tools/ai-crawler-check](https://shipbastion.com/tools/ai-crawler-check) |
| **`/llms.txt` Generator** | Generates spec-compliant `llmstxt.org` Markdown maps for ChatGPT, Perplexity & Claude | [shipbastion.com/tools/llms-txt-generator](https://shipbastion.com/tools/llms-txt-generator) |
| **SPF 10-Lookup Flattener** | Recursive SPF lookup counter (`PermError` detection) & clean CIDR flattening | [shipbastion.com/tools/spf-flattener](https://shipbastion.com/tools/spf-flattener) |
| **DMARC RUA Report Analyzer** | Parses DMARC XML reports for pass rates, failing IPs & rollout plan | [shipbastion.com/tools/dmarc-analyzer](https://shipbastion.com/tools/dmarc-analyzer) |
| **Email Header Analyzer** | Traces SMTP hops, sending IP, SPF/DKIM/DMARC alignment & DNSBLs | [shipbastion.com/tools/header-analyzer](https://shipbastion.com/tools/header-analyzer) |
| **Copy-Paste Fix Playbooks** | Remediation snippets across web security, BaaS RLS, DMARC & GEO | [shipbastion.com/fix](https://shipbastion.com/fix) |
| **Scanner Alternatives** | Feature & pricing comparisons across pre-launch security & DMARC scanners | [shipbastion.com/alternatives](https://shipbastion.com/alternatives) |
| **Full 4-Pillar Launch Audit** | Complete 30-second passive score + 100-App Benchmark comparison | [shipbastion.com/benchmarks/100-indie-apps](https://shipbastion.com/benchmarks/100-indie-apps) |

### Sibling ShipBastion Open-Source Repositories

- **[`shipbastion/indie-saas-security-dataset`](https://github.com/shipbastion/indie-saas-security-dataset)** ([Interactive Explorer](https://shipbastion.github.io/indie-saas-security-dataset/)) — Anonymized CC BY 4.0 `N=100` security, DMARC & AI search dataset + verification CLI
- **[`shipbastion/cartverdict-gmc-500px-checklist`](https://github.com/shipbastion/cartverdict-gmc-500px-checklist)** ([Interactive Guide](https://shipbastion.github.io/cartverdict-gmc-500px-checklist/)) — 2026–2027 Google Merchant Center `500x500px` product image & 18-point misrepresentation checklist (Shopify Liquid JSON-LD + zero-dep Node image auditor for [CartVerdict](https://cartverdict.shipbastion.com))
- **[`shipbastion/shipbastion-mcp`](https://github.com/shipbastion/shipbastion-mcp)** — Zero-dependency MCP server & CLI (`https://api.shipbastion.com/mcp`)
- **[`shipbastion/shipbastion-action`](https://github.com/shipbastion/shipbastion-action)** — Official GitHub Action CI gate (`shipbastion/shipbastion-action@v1`)

---

## Automate This Checklist in CI & Your AI Editor

### 1. GitHub Actions CI Gate (`shipbastion/shipbastion-action@v1`)

```yaml
- name: ShipBastion Launch Audit
  uses: shipbastion/shipbastion-action@v1
  with:
    url: https://yourapp.com
    fail-below-grade: C
```

Full repo & inputs: **[shipbastion/shipbastion-action](https://github.com/shipbastion/shipbastion-action)**

### 2. MCP Server for Cursor, Claude Code, Windsurf & VS Code (`shipbastion/shipbastion-mcp`)

Add the zero-install Streamable HTTP endpoint (`https://api.shipbastion.com/mcp`) to `.cursor/mcp.json`:

```json
{
  "mcpServers": {
    "shipbastion": {
      "url": "https://api.shipbastion.com/mcp"
    }
  }
}
```

Or run the zero-dependency CLI directly:

```bash
npx -y github:shipbastion/shipbastion-mcp scan https://yourapp.com --fail-under 80
```

Full repo & tools: **[shipbastion/shipbastion-mcp](https://github.com/shipbastion/shipbastion-mcp)**

---

## Video Walkthroughs — [@ShipBastion on YouTube](https://www.youtube.com/@ShipBastion)

- **60-Second Live Demo:** [ShipBastion Pre-Launch Audit in Action (YouTube Short)](https://youtube.com/shorts/E04E_xEnZP0)
- **Part 1 (Security & RLS):** [Cursor & Lovable Apps Leak API Keys — 4 Pre-Launch Fixes (4:12)](https://www.youtube.com/watch?v=_JVPpd24szI)
- **Part 2 (Email Deliverability):** [Why SaaS Emails Land in Gmail Spam — 3-Min DMARC, SPF & DKIM Fix (3:20)](https://www.youtube.com/watch?v=6ALu1-PxCC8)
- **Part 3 (AI Search / GEO):** [Write llms.txt & Unblock ChatGPT / Perplexity Crawlers (3:00)](https://www.youtube.com/watch?v=R2EB_D9RQXY)

---

## License & Citation

- **Code, rules, workflows & config templates**: [MIT License](./LICENSE) © 2026 [ShipBastion](https://shipbastion.com)
- **Anonymized N=100 benchmark dataset (`data/benchmark-n100-summary.json` & `.csv`)**: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) — please attribute **[ShipBastion 2026 100-App Benchmark](https://shipbastion.com/benchmarks/100-indie-apps)** when citing or republishing statistics.
- **Interactive Web Companion**: [https://shipbastion.github.io/vibe-coded-launch-checklist/](https://shipbastion.github.io/vibe-coded-launch-checklist/)

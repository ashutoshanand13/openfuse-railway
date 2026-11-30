# Test results: 29 Nov 2026

Railway project `openfuse-template-test` (new project; no other project touched). All three services were built from upstream commit `34007f1`. A **placeholder** `CPK_INTELLIGENCE_API_KEY` and no model key were used, so chat was not tested.

| Check | Result |
| --- | --- |
| `openfuse-browser` build and start | ✅ "OpenFuse browser worker listening on port 8790" on the private network, with no public domain. |
| `openfuse-web` build | ✅ Expo export served by Caddy, 200, page title "OpenFuse — a little room for everything". The bundle contains `openfuse-api-production.up.railway.app`, so the build-time API URL from the Railway reference variable works. |
| `openfuse-api` start | ✅ "generated TOKEN_ENCRYPTION_KEY on the volume", then "OpenFuse live API ready". The placeholder CopilotKit key is enough to start, because the key is only used when a chat thread opens. |
| `/api/health` | ✅ `{"ok":true,"mode":"live","agentConfigured":false,"browserConfigured":true}`. `agentConfigured` is false because no model key was set. |
| API without signing in | ✅ 401 "Sign in to OpenFuse". |
| Wrong access key | ✅ 401 "Access key is incorrect". |
| Right access key | ✅ 200 with a session token. `Access-Control-Allow-Origin` is the web app's domain. |
| CORS from a foreign origin | ✅ The preflight is refused (403, no allow-origin header). |
| Browser over the private network | ✅ The API opened `https://example.com/` in the Chromium worker (201, title "Example Domain", 0.9–2.8 s) and read its text (200), then closed it. |
| Survives restart | ✅ After a redeploy, no new key was generated (the one on the volume was reused), and a session token issued before the restart still worked. |
| Resources | Running: API about 380 MB, browser about 460 MB, web about 24 MB, so about 860 MB in total with low idle CPU. That is roughly US$9–11 a month at Railway's list prices. |

Not tested: chat and background tasks. They need a real CopilotKit Intelligence key (free; `npx copilotkit@latest login`, then `project select`) and a model key. Every real user has to do that sign-in, so it is the main setup step this template asks of people.

## Deploy from the template (30 Nov 2026)

Template `VXzhET` (unpublished) was created in the composer with all 4 Template Guidelines passing: service icons, health checks (`/api/health` on the API, `/` on the web app), descriptions on all 16 variables, and private networking.
- Services: `openfuse-api` (public on 8787, volume `/data`), `openfuse-browser` (private, volume `/data`) and `openfuse-web` (public on 8080).
- `CPK_TELEMETRY_ID` is optional. `CPK_INTELLIGENCE_API_KEY` and `OPENAI_API_KEY` are filled in by the user.

A deploy from the template into a fresh project (`distinguished-grace`), with placeholder CopilotKit and OpenAI values, came up with no manual fixes:
- The 32-character access key was generated.
- `PUBLIC_API_URL`, `ALLOWED_ORIGINS`, `BROWSER_WORKER_URL`, `WORKER_TOKEN` and the web app's `EXPO_PUBLIC_API_URL` all resolved to the new project's domains. The web bundle contains the new API domain.
- `/api/health` returned 200 and `browserConfigured:true`. With a placeholder OpenAI key, `agentConfigured` also reads true.
- 401 without signing in and for a wrong key; 200 with the right key. CORS allows only the new web domain, and a foreign-origin preflight was refused.
- The private browser opened and read `https://example.com/` (201 in 1.1 s, then 200).

Still not tested: chat and tasks (they need a real CopilotKit key and a model key).

Published to the Railway marketplace on 30 Nov 2026 as "OpenFuse" (AI/ML): https://railway.com/deploy/openfuse

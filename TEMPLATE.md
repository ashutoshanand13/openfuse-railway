# Railway template composer settings

Three services, all from GitHub repo `https://github.com/ashutoshanand13/openfuse-railway` (branch `main`). Template created 30 Nov 2026, private code `VXzhET` (https://railway.com/deploy/VXzhET). Icon `icon.png` from this repo on all three services. Each picks its Dockerfile with `RAILWAY_DOCKERFILE_PATH`. Nothing here is applied automatically.

## Service: `openfuse-api`

- **Public networking:** HTTP, target port `8787`.
- **Health check path:** `/api/health`, timeout 300 s.
- **Volume:** mount path `/data`.

| Name | Value in the template | Notes |
| --- | --- | --- |
| `RAILWAY_DOCKERFILE_PATH` | `api/Dockerfile` | |
| `PORT` | `8787` | |
| `OPENFUSE_ACCESS_KEY` | `${{secret(32, "abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789")}}` | Sign-in key. |
| `PUBLIC_API_URL` | `https://${{RAILWAY_PUBLIC_DOMAIN}}` | |
| `ALLOWED_ORIGINS` | `https://${{openfuse-web.RAILWAY_PUBLIC_DOMAIN}}` | CORS for the web app. |
| `BROWSER_WORKER_URL` | `http://${{openfuse-browser.RAILWAY_PRIVATE_DOMAIN}}:8790` | |
| `WORKER_TOKEN` | `${{openfuse-browser.WORKER_TOKEN}}` | |
| `MODEL` | `openai/gpt-5` | Editable. |
| `CPK_INTELLIGENCE_API_KEY` | *(required, user fills)* | Description: "Free. Run `npx copilotkit@latest login` then `npx copilotkit@latest project select`, and copy it from the .env file." |
| `CPK_TELEMETRY_ID` | *(optional)* | Description: "From the same .env file." |
| `OPENAI_API_KEY` | *(required, user fills)* | Description: "For the default openai/gpt-5. Change MODEL to use another provider." |

## Service: `openfuse-browser`

- **Public networking:** none (private only).
- **Volume:** mount path `/data`.

| Name | Value | Notes |
| --- | --- | --- |
| `RAILWAY_DOCKERFILE_PATH` | `browser/Dockerfile` | |
| `WORKER_TOKEN` | `${{secret(40)}}` | Shared with the API. |

## Service: `openfuse-web`

- **Public networking:** HTTP, target port `8080`.
- **Health check path:** `/`.

| Name | Value | Notes |
| --- | --- | --- |
| `RAILWAY_DOCKERFILE_PATH` | `web/Dockerfile` | |
| `PORT` | `8080` | |
| `EXPO_PUBLIC_API_URL` | `https://${{openfuse-api.RAILWAY_PUBLIC_DOMAIN}}` | Used at build time. |

## Marketplace listing

- **Name:** OpenFuse
- **Short description:** CopilotKit's personal AI agent with its own browser, always on. (63 characters)
- **Category:** AI/ML
- **Overview:** paste `README.md` from "Deploy and Host OpenFuse on Railway" down to the end.

## Before publishing

- Own work: no OpenFuse template on the marketplace (checked 2026-11-29 against all 8,479 templates).
- Tested: deployed from the template with no manual fixes, signed in, one chat answered, one page read through the browser worker. Needs a CopilotKit Intelligence key and a model key.
- Maintained: bump `OPENFUSE_REF` in all three Dockerfiles after re-testing a newer upstream commit.

# [lexcalli.gitrus.dev](https://lexcalli.gitrus.dev/)

Landing page for [Lexcalli](https://github.com/gitrus/lexcalli), an iPhone app
for learning vocabulary, collocations and expressions with spaced repetition.

Static HTML and CSS in `public/`, with a small JavaScript flashcard demo and no build step. It is
served by a Cloudflare Worker (`lexcalli-site`) that has static assets only
and no Worker code.

| File | Purpose |
|---|---|
| `public/` | The site: `index.html`, `404.html`, `style.css`, icons |
| `public/_headers` | Security headers (strict CSP, nosniff, referrer and permissions policy). Cloudflare applies it and does not serve it. |
| `wrangler.jsonc` | Worker config: custom domain `lexcalli.gitrus.dev`, `workers.dev` and preview URLs off, custom 404 |
| `.github/workflows/deploy.yml` | On push to `main` or a manual run: deploy, then smoke test |
| `scripts/smoke-test.sh` | curl checks for pages, the 404 status and the headers |

## Local development

```bash
npx wrangler@4.177.0 dev --port 8788                 # serves public/ like production
scripts/smoke-test.sh http://localhost:8788          # in another terminal
npx wrangler@4.177.0 deploy --dry-run                # validates wrangler.jsonc, no login
```

The app icons are copied from the Lexcalli repo
(`Lexcalli/Assets.xcassets/AppIcon.appiconset/AppIcon-light.png`) and resized.
Colors come from the app's asset catalog (`Paper`, `PaperGroupedBackground`).

## Deployment setup (one time)

The `gitrus.dev` zone is on Cloudflare. On the first deploy, Wrangler creates
the Worker and the custom domain, including its DNS record and certificate.
`lexcalli.gitrus.dev` must not already have a DNS record.

1. Create an **Account API token** for this repo only, separate from the blog's
   token:
   - Account: **Workers → Admin**, needed to create the Worker. After the
     first deploy it can be narrowed to **Editor** for `lexcalli-site`.
   - Zone `gitrus.dev`: **Workers Routes → Edit**, needed for the custom
     domain. If the deploy still reports a permission error, also add
     **DNS → Edit** for the zone.
2. In GitHub, go to Settings → Secrets and variables → Actions:
   - Secret `CLOUDFLARE_API_TOKEN`: the token
   - Variable `CLOUDFLARE_ACCOUNT_ID`: the Cloudflare account ID
3. Push to `main`, or go to Actions → Deploy → Run workflow.

## Rollback

- Bad content: revert on `main`, or run `npx wrangler@4.177.0 rollback`.
- Take the site down: `npx wrangler@4.177.0 delete`. This also removes the
  custom domain and its DNS record.

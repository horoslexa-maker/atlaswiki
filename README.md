# AtlasWiki — Cloudflare Pages + Supabase (no Node.js)

This build runs as a static website. Cloudflare Pages hosts the files; Supabase provides authentication and the database. You do not need Node.js or a terminal on your device.

## 1. Create a Supabase project
In your Supabase dashboard, create a new project. Wait for it to finish provisioning.

## 2. Create the database tables
Open **SQL Editor → New query** in Supabase. Open `supabase-schema.sql` from this package, copy all of it into the editor, and click **Run**.

## 3. Connect the website
In Supabase, open **Project Settings → API** (or **Data API / API Keys**, depending on the dashboard layout). Copy:
- Project URL
- `anon` / publishable public key

Open `config.js` in this folder and replace the two `YOUR_...` values. Do not use the `service_role` or secret key in a browser website.

## 4. Deploy on Cloudflare Pages
1. Sign in to Cloudflare.
2. Open **Workers & Pages → Create → Pages → Upload assets** (Direct Upload).
3. Upload the contents of this folder (not the ZIP file itself; extract it first).
4. Give the project a name such as `atlaswiki`.
5. Deploy.

No build command is needed. The output directory is the folder containing `index.html`, `app.js`, `styles.css`, and `config.js`.

## 5. Configure Supabase Auth
In Supabase, open **Authentication → URL Configuration**.
- Set Site URL to your Cloudflare Pages URL (for example `https://atlaswiki.pages.dev`).
- Add that same URL to Redirect URLs.
- Later, when the custom domain is connected, add `https://atlaswiki.org` and `https://www.atlaswiki.org` to Redirect URLs and set your preferred primary URL.

For initial testing, you may temporarily turn off email confirmation under **Authentication → Providers → Email**. For a public launch, keep email confirmation enabled and configure SMTP.

## Included in this browser-hosted foundation
- Fandom-inspired responsive homepage and navigation
- Supabase email/password registration and login
- Public wiki discovery and search
- Create wikis
- Create and edit articles
- Community comments
- Row Level Security policies for the included tables

## Important
This is a functional starter foundation, not a pixel-perfect copy of Fandom or a production-scale clone. It uses original AtlasWiki branding and styling. Before a public launch, add moderation/admin roles, abuse reporting, image upload/storage policies, password recovery UX, rate limiting, backups, audit/revision history, and stronger article edit permissions. The browser anon/publishable key is designed to be public; the database policies in `supabase-schema.sql` are essential. Never publish a service-role key.

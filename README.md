# CaribRent
Standalone vanilla JavaScript MVP (no build tools or Drupal). TTD currency.

## GitHub Pages demo
Extract the ZIP. Upload the contents of the caribrent folder to your repository root, including .github/workflows/deploy.yml. In Settings > Pages choose GitHub Actions. Push to main or run Deploy demo in Actions. The demo stores records in browser localStorage; use fictional data only. No sample data is preloaded. Add properties, units, tenants, leases, charges, then payments in that order. Receipts use browser Print / Save PDF.

## Optional backend development
Create a Supabase project, run supabase/schema.sql once in SQL Editor, create a confirmed test user in Authentication, then use Connect account with the project URL and public anon key. Never enter a service-role key. Test on localhost (python -m http.server 8000) or a suitable development host, not GitHub Pages with real credentials. Sessions are memory-only and expire; no refresh implementation. Local records are not migrated to the backend. Backend access is owner-scoped by RLS.

## Limitations / production gates
This is a starter MVP, not a production-ready SaaS. Vanilla JS was selected for zero-build deployment instead of the previously proposed React stack. Backend uses generic JSON records; relational constraints, server-side financial validation, immutable audit trails, payment concurrency controls, robust authentication UI, registration/recovery, tenant portal, billing, automated charges/reminders, private uploads, backups and security/integration tests are not implemented. Client validation is not a security boundary. No real payment processing. Do not collect real tenant data until these gates are completed. GitHub Pages is for demonstration, not commercial SaaS hosting. No deployment or live Supabase test has been performed.

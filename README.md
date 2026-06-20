# WhenWorks PWA with Supabase Auth

This version removes the hardcoded admin password from the HTML.

## What changed
- Admin login now uses Supabase Auth email/password.
- Poll creation adds `owner_id` using the signed-in Supabase user id.
- Includes `supabase-rls-setup.sql` for Row Level Security.
- Includes PWA manifest, service worker, and icons.

## Supabase setup steps
1. In Supabase, go to Authentication → Users.
2. Create your admin user with email and password.
3. Open SQL Editor.
4. Paste and run `supabase-rls-setup.sql`.
5. Upload these unzipped files to GitHub Pages, Netlify, or Vercel.

## Important security note
This still allows anonymous voting by code. That is normal for simple scheduling polls.
For stricter security, participants would also need accounts or one-time signed invite links.

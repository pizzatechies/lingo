# Publish Lugha Zetu on Google Play — step by step

You need: a Google account, a phone for verification, and the one-time **US$25** Google Play developer fee.

1. **Create the developer account** at https://play.google.com/console/signup
   - Choose **Organization** (Pizza Technologies) or **Personal**, pay the fee and complete identity verification
     (Google may take a few days to verify).
2. **Create the app**: Play Console → *Create app*
   - App name: `Lugha Zetu: Kenyan Languages` · Default language: English · App · Free · accept the declarations.
3. **Fill in "Set up your app"** (the checklist on the Dashboard) — copy answers from `play-console-answers.md`:
   - Privacy policy URL (add your contact email to PRIVACY.md first) · App access (no login needed to use the app)
   - Ads: **No** · Content rating questionnaire · Target audience · Data safety · Government app: No
4. **Store listing** (Grow → Store presence → Main store listing):
   - Short and full description from `listing.md`
   - App icon: `icon-512.png` · Feature graphic: `feature-graphic-1024x500.png` · Phone screenshots: `screenshots/` (2–8)
5. **Upload the app** (Test and release → Testing → **Internal testing** → Create new release):
   - Keep **Play App Signing** on (Google creates and keeps the final signing key).
   - Upload the latest `LughaZetu-<version>.aab` (currently `LughaZetu-2.1.aab`). Add your own email as a tester and install it from the link Google gives you.
6. **Go public**: new personal accounts must run a **closed test with at least 12 testers for 14 days** before production
   access. Organization accounts can usually go straight to Production → Create new release → upload the same AAB.

**Updates later:** every new AAB must have a higher version code and be signed with the same upload key
(`pizza-technologies-upload.jks`). If you ever lose the upload key, request an upload-key reset in
Play Console → Test and release → Setup → App signing.

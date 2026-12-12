# Play Console answers (Data safety & content rating)

## App signing
Use **Play App Signing** (the default for new apps). Upload the latest `LughaZetu-<version>.aab` (currently `LughaZetu-2.1.aab`); it is signed with the
**Pizza Technologies upload key**. Google generates and keeps the final app-signing key.

## Data safety form
- Does your app collect or share user data? **Yes** (only if the user creates an optional account).
- Is all data encrypted in transit? **Yes** (HTTPS) — once the server is deployed.
- Can users request deletion? **Yes** (via the contact email in the privacy policy).

| Data type | Collected | Shared | Purpose | Optional? |
|---|---|---|---|---|
| Personal info → Name (display name), User IDs (username) | Yes | No | Account management, App functionality | Optional (account) |
| App activity → In-app actions (progress, XP) | Yes | No | App functionality | Optional (account) |
| App activity → Other user-generated content (posts, translations) | Yes | No | App functionality | Optional |
| Audio → Voice or sound recordings | Yes | No | App functionality (community pronunciations) | Optional |

Not collected: location, contacts, photos, financial info, health, device IDs for ads.

## Content rating (IARC questionnaire)
- Category: **Reference, News, or Educational**
- Violence / sexual content / profanity / drugs / gambling: **No**
- Users can interact or exchange content: **Yes** (community posts; moderated, with reporting)
- Shares user location: **No** · Digital purchases: **No**

## Target audience
13+ recommended because of the community feed (or "All ages" with the feed treated as moderated user content).

## Ads
**No, my app does not contain ads.**

## Privacy policy URL
https://github.com/pizzatechies/lingo/blob/claude/peaceful-shannon-y0svzh/PRIVACY.md
(add your contact email in PRIVACY.md first)

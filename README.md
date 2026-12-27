# Trident IPA (unsigned) — build on GitHub, sign with KSign

This is a small native iPad/iPhone app shell: it opens the live Trident site
(https://claudebutbetter.apps.bot-hosting.cloud) full-screen in a WKWebView.
Your chats, keys and settings all live on the server, so reinstalling or
re-signing never deletes them.

## Build the unsigned IPA (no computer needed)

1. Create a free GitHub account at github.com
2. Create a new repository (name it anything, e.g. `trident-ipa`, Public is fine —
   this project contains no secrets), do NOT add a README/license when creating
3. In the repo: **Add file → Upload files**, select EVERYTHING from this folder
   (including the hidden `.github` folder), then **Commit changes**
4. Open the repo's **Actions** tab — "Build IPA" starts by itself. Wait for the
   green check (~5 minutes). If it shows red, open the failed run and screenshot it.
5. Open the finished run → **Artifacts** → download `Trident-unsigned-ipa`,
   unzip it in the Files app → you get `Trident-unsigned.ipa`

## Install with KSign (on your iPad)

1. Open KSign, import `Trident-unsigned.ipa` from Files
2. Sign it with your Apple ID inside KSign (free signing)
3. Install — Trident appears on your home screen like a real app

Notes:
- Free Apple ID signing expires every **7 days**. When the app stops opening,
  open KSign and sign/install the same IPA again. Don't delete the app first.
- If KSign complains the bundle ID is taken, change it slightly during signing
  (e.g. `com.trident.app2`).
- Only ever enter your Apple ID password inside the KSign app itself.
- To change the site URL later, edit it in `Trident/ContentView.swift` and push.

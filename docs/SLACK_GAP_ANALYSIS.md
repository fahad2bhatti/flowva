# Flowva vs Slack — Feature Gap Analysis (Phase 5, 2026-12-05)

Slack's core, checked against Flowva's codebase screen by screen.

## Already in Flowva
- Workspaces/servers → **Groups** (create/join, invite codes, roles)
- Channels → group chat channels (general / announcements / random)
- Direct messages + DM list, read receipts, typing indicators
- Message reactions, quote-replies, @mentions with mention highlighting
- Posts/feed per group, pinned post, tasks + assignments, dashboard
- Notifications (in-app + FCM service), user search, profiles, statuses
- AI assistant + daily standup (beyond Slack's base tier)

## Added in Phase 5 (this patch)
- **Message actions in group chat** — long-press menu: Reply, Copy,
  Edit (own), Pin/Unpin, Save, Delete (own); "edited" label on edited
  messages (DM already had Copy/Delete; DM gains Edit too)
- **Pinned message bar** in group chat (latest pinned message, tap to
  jump is not included — bar shows text + unpin for the pinner/owner)
- **Saved messages** — save any group-chat message; new Saved screen
  (route `/saved`, entry from Profile) lists them and opens the chat
- **Custom channels** — create channels per group (stored on the group
  doc's `channels` array); channel chips are dynamic, defaults remain
- **Presence** — app sets `isOnline`/`lastActive` on the user doc from
  Home (resume/pause lifecycle); green online dot on member tiles
- **Search everything** — Search now covers Users, Groups and Messages
  (recent messages, client-side text match), not just usernames

## Deliberately not cloned from Slack
- **File/image sharing in chat** — removed earlier at the user's
  direction (WhatsApp-style text composer); not re-added
- **Huddles / voice-video calls** — needs a media backend (e.g. Agora/
  LiveKit) and billing; out of scope for this codebase today
- **Full thread view** — quote-replies exist; a separate thread pane is
  a larger data/UI change, candidate for a future phase
- **Scheduled messages & message reminders** — need a reliable
  background scheduler (server functions); Saved covers the common
  "keep this for later" case for now
- **Workflows/apps integrations** — Slack's ecosystem play; Flowva's
  differentiator is built-in tasks + AI instead

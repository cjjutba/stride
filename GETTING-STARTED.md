# Stride — Getting Started (do this on your end)

Stride is a **native iOS** app, so the loop is different from Cue/Sift: a Claude
Code session writes Swift and drives Xcode through **XcodeBuildMCP**, while you
handle device signing and real-world GPS testing.

## Prerequisites (you already have most of these)

- [x] **Mac + Xcode 26.3** — installed ✓
- [x] **XcodeBuildMCP** — installed at user scope ✓
- [x] **xcodebuildmcp skill** — installed ✓
- [ ] **Apple ID** (free) — to run on your own iPhone. A paid Apple Developer
      Program ($99/yr) is **only** needed for TestFlight / App Store, which is
      out of scope until you want it.
- [ ] **Apple Intelligence enabled** on your test iPhone (A17 Pro / M-series) —
      needed only for the Phase 5 on-device AI insight. The app works fully
      without it (the insight degrades gracefully).

## ⚠️ One required step before the build session works

XcodeBuildMCP's 113 tools load at **session start**. They are **not** in any
session that was open before the install. So:

1. **Quit and relaunch Claude Code**, then open a session **inside this folder**.
2. Verify with `claude mcp list` (you should see XcodeBuildMCP connected).

## Launch the build

```bash
cd ~/Projects/stride
# start your (restarted) Claude Code session here, then:
#   1) paste the full contents of prompts/00-master.md
#   2) tell it: "begin prompts/01-phase-foundation.md"
```

After Task 1.1 scaffolds the Xcode project, optionally lock a default
scheme/simulator:

```bash
! npx -y xcodebuildmcp@latest setup
```

## What only you can do

- **Real-device GPS testing.** The simulator replays a GPX route (good for
  logic/UI), but actual outdoor accuracy, background tracking, and screen-lock
  behavior need your iPhone. The playbook flags exactly which tasks need this.
- **On-device checks** for Live Activity / Dynamic Island, Apple Health writes,
  and the Apple Intelligence insight — these don't fully work in the simulator.
- **Signing** — pick your Apple ID + device in Xcode to run on your phone.

The build session will pause and ask you for these on-device confirmations
before marking those tasks done.

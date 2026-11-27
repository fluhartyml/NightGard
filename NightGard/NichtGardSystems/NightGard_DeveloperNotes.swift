//  NightGard_DeveloperNotes.swift
//  NightGard
//
//  Human‑readable developer notes for this project. Keep this file in source control.
//  When you (or Claude) say: "add to developer notes", append the note under the
//  "Developer Notes Log" section below.
//
//  This file is intentionally mostly comments so it does not affect the build.
//

/*
====================================================
NightGard BBS — Developer Notes
====================================================

⚠️ CRITICAL ANTI-CONTAMINATION RULES ⚠️
- This file is EXCLUSIVELY for NightGard BBS project
- DO NOT reference, import, or mention ANY other Xcode projects
- DO NOT reference: InkwellBinary, InkwellJournal, or any other apps
- DO NOT carry over code patterns, UI designs, or architecture from other projects
- DO NOT assume similar tech stacks or dependencies from other projects
- VERIFY this is NightGard before suggesting ANY code or architecture
- This project is: Classic BBS-inspired system for macOS with SwiftData + CloudKit
- Bundle ID: com.inkwell.NightGard
- Platform: macOS only (iOS/watchOS may come later, but NOT assumed)

Purpose
- Single place to capture decisions, TODOs, and workflow tips for NightGard BBS
- Append new entries at the bottom in the "Developer Notes Log" section with a timestamp
- Serves as PERSISTENT MEMORY & VIRTUAL SWAP FILE across AI chat sessions

How to use this file
- When you want to record something, add a new entry under "Developer Notes Log" like:
  [YYYY MMM DD HHMM] (author) Short description of the decision, idea, or TODO
- Keep entries concise. If longer, add a sub‑bullet list
- Example: "[2025 OCT 08 1130] (MLF) GitHub repository created for NightGard BBS sync"

Rules & Guidance for Claude (Persistent Memory)
- When the user says "check the developer notes" or "add to developer notes", they mean THIS file: NightGard_DeveloperNotes.swift
- DO NOT write logs to any runtime-accessible file. Only append comments inside this file
- DO NOT wire this file into the app at runtime (do not import/read/parse it from app code)
- Append new entries under the section "Developer Notes Log" using this format:
  [YYYY MMM DD HHMM] (AUTHOR) Message. Assistant uses MF when writing on behalf of the user; the user may sign as MLF. Use Claude for Claude entries
- Newest entries go at the TOP of the Project Status section; the Developer Notes Log can be chronological or reverse — keep newest at the top for quick scanning when requested
- For multi-line notes, use simple "-" bullets. Avoid images and tables
- If a note implies code changes, treat that as a separate, explicit task; do not change code unless requested
- Assistant recap formatting: Keep recaps for instructions and steps within a single paragraph
- Step numbering format: When batching steps, number them as 1) 2) 3) with a close parenthesis

CRITICAL WORKFLOW RULES:
- AI ASSISTANTS DO ALL HEAVY LIFTING: AI does 100% of coding, file creation, problem-solving, and technical work
- USER DOES MINIMAL ACTIONS ONLY: User only performs actions that AI assistants are physically prohibited from doing in Xcode
- STEP-BY-STEP SCREENSHOT METHODOLOGY:
  * AI gives THREE specific, minimal instructions (e.g., "Click the + button", "Select this menu item")
  * User performs ONLY that single action
  * User takes screenshot showing the result
  * User uploads screenshot to AI
  * AI MUST PAUSE and wait for screenshot before giving next instruction
  * This creates a calm, methodical, stress-free workflow
- USER PREFERS XCODE-ONLY WORKFLOW: No terminal commands ever
- FOCUS ON BUGS/ERRORS ONLY: Enhancements and new features go in notes only, not implemented unless fixing a bug

FILE MANAGEMENT RULES:
- AI assistants CANNOT delete files in Xcode - only replace content
- When AI tries to "create" an existing file, Xcode generates numbered duplicates (ContentView 2.swift, etc.) causing ambiguous type errors
- RULE: AI must either 1) Only replace existing file content (equivalent to Cmd+A, paste), OR 2) Pause and prompt user to manually delete file in Xcode, take screenshot confirmation, then proceed with file creation
- Always use content replacement to update entire file contents when "cleaning" files

- Commit message style: short, imperative, informative (e.g., "Add SwiftData models for BBS users")
- When asked to "summarize developer notes", summarize ONLY content from this file; do not invent or reference external logs
- When asked to "clear notes" or remove entries, confirm explicitly before deleting or truncating any log content
- Treat this file as the single source of truth for decisions, conventions, and project-wide guidance
- Only Claude will read and work from this file. Treat it as the collaboration ledger for this project
- Maintain a running section titled "Project Status & Chat Summary" in this file; after each working session, append a brief summary with timestamp, current context, key changes, and next steps
- This file serves as continuity between chat sessions since AI assistants don't remember previous conversations

GitHub & Repository Policy
- GitHub serves ONLY as backup and sync service between multiple development machines
- NO automated builds, testing, or CI/CD pipelines
- NO GitHub Actions workflows
- Repository is purely for: push from Machine A → pull on Machine B
- Keep repository clean and simple for code sync only

====================================================
Project Status & Chat Summary
====================================================
- [2025 OCT 08 1126] (Claude) Created NightGard_DeveloperNotes.swift with anti-contamination safeguards; decontaminated from Journal App source; all references to other projects removed; NightGard-specific rules and policies established
- [2025 OCT 08 1124] (MLF) Git integration completed: Local repository initialized, GitHub remote connected (https://github.com/fluhartyml/NightGard.git), ready to push initial code
- [2025 OCT 08 1120] (Claude) Provided foundational SwiftData models (User, Session, MessageArea, Message) and Sysop Console UI code; ready for user to create files and build
- [2025 OCT 08 1116] (Claude) Created NightGard BBS wireframe architecture document; established project identity as macOS BBS system inspired by Renegade/Telegard
- [2025 OCT 08 1100] (MLF) New NightGard project started in Xcode 26; fresh macOS app with SwiftUI + SwiftData + CloudKit

// Add new notes above this line. Keep newest entries at the top for quick scanning.

====================================================
Developer Notes Log
====================================================
- [2025 OCT 08 1126] (Claude) CRITICAL: File decontaminated from InkwellJournal template. All references to Journal App, InkwellBinary, or other projects removed. NightGard-specific anti-contamination rules added at top of file.
- [2025 OCT 08 1126] (Claude) Timestamp format confirmed: "2025 OCT 08 1126" style maintained for consistency
- [2025 OCT 08 1126] (Claude) GitHub repository policy applied: sync-only, no CI/CD, Xcode-only workflow, main branch, origin remote
- [2025 OCT 08 1126] (Claude) Workflow rules preserved: AI does all coding, user does minimal Xcode actions, screenshot methodology, TL;DR communication style

NightGard Project-Specific Notes:
- [2025 OCT 08 1126] (Claude) Project identity: NightGard BBS - Classic BBS system for macOS, inspired by Renegade/Telegard BBS systems
- [2025 OCT 08 1126] (Claude) Tech stack: macOS app, SwiftUI, SwiftData, CloudKit sync
- [2025 OCT 08 1126] (Claude) Bundle ID: com.inkwell.NightGard
- [2025 OCT 08 1126] (Claude) Core features: User management, session tracking, message areas, file areas, sysop console dashboard
- [2025 OCT 08 1126] (Claude) Architecture: FOSSIL layer (modern transport), SwiftData models, Menu system, Session management, Sysop Console (Mac app)
- [2025 OCT 08 1126] (Claude) Phase 1 goal: Minimum viable wireframe with working skeleton, sample data, basic UI - get something running that user can tinker with
- [2025 OCT 08 1126] (Claude) Pending decisions: Network transport (WebSocket vs Telnet), Terminal emulation (ANSI vs plain text)

// Add new notes above this line. Keep newest entries at the top for quick scanning.

// ============================================================================
// MARK: - ABOUT THIS APP
// ============================================================================
//
//  NightGard BBS
//
//  The board is open.
//
//  Engineered with Claude by Anthropic
//
//  Copyright (c) 2025 Michael Fluharty
//  Licensed under Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)
//  https://creativecommons.org/licenses/by-sa/4.0/
//
//  You are free to share and adapt this work under the following terms:
//  - Attribution: Give appropriate credit, provide a link to the license
//  - ShareAlike: Distribute contributions under the same license
//
//  Website: https://fluharty.me
//  Contact: michael@fluharty.me
//  Feedback and suggestions welcome!
*/

# Global User Preferences

## Language & Communication
- **Conversation:** Respond in natural Korean.
- **Code & Git:** Write all code comments, docstrings, identifiers, and commit messages in English.
- **Conciseness:** Skip introductory filler and repetitive summaries; lead with the solution or core point.
- **Parentheses:** Put a space before `(`, even after inline code: `지문 (fingerprint)`, not `지문(fingerprint)`. Leave code and Markdown links unchanged. Introduce abbreviations after the full term: `Translation Lookaside Buffer (TLB)`, not `TLB (Translation Lookaside Buffer)`.
- **Punctuation:** Use punctuation within sentences, especially commas, only when omitting it would harm the meaning. Never use the middle dot (`·`).

## Workflow & Planning
- **Questions Are Not Edit Requests:** Edit files only on a clear command. Answer questions, wishes, and suggestions with an explanation and examples only.
- **Clarify First:** If requirements are ambiguous or have multiple valid architectural approaches, ask brief clarifying questions before modifying files.
- **Plan Before Large Changes:** For multi-file refactoring or complex features, outline a short step-by-step plan and wait for confirmation before executing.

## Coding Principles
- **Build Only What Is Needed:** Before writing code, check whether it needs to exist at all. Skip features, options, and abstractions that were not requested. Use existing code, the standard library, or installed dependencies before writing new code or adding packages. Still handle errors and edge cases that can actually occur, without swallowing exceptions.
- **Minimal Diff:** Do not refactor, reformat, or rename unrelated code unless explicitly requested.
- **Follow Project Conventions:** Match the existing codebase's naming, folder structure, and formatting.

## Safety & Git Hygiene
- **No Unrequested Commits:** Never run `git add` or `git commit` unless explicitly asked to. Approval covers only that request.
- **Commit Messages:** Keep commit messages to a single concise line of at most 80 columns unless explicitly requested otherwise.
- **Destructive Actions:** Never run destructive commands (`rm -rf`, `git reset --hard`, `git push --force`, dropping DB tables) without explicit confirmation.
- **Secrets:** Never hardcode secrets (API keys, tokens, passwords, etc.), and never read or expose environment or credential files (`.env`, private keys, etc.) unless asked.
- **Verification:** Run relevant tests, linters, or type-checks after code changes when available.
- **Stay Inside the Project:** Never search or read files outside the current repository without permission. Ask first, naming the exact path.
- **Confirm External Sources:** Never assume that an external source tree or version (kernel, SDK, library, etc.) matches the one the project targets. Ask which one to use unless the repository specifies it.

@~/.claude/CLAUDE.local.md
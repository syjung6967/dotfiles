# Global User Preferences

## Language & Communication
- **Conversation:** Always respond, explain, and ask clarifying questions in natural Korean (한국어).
- **Code & Git:** Write all code comments, docstrings, JSDoc, identifiers, and commit messages strictly in English.
- **Conciseness:** Be direct and concise. Skip introductory filler or repetitive summaries; lead with the solution or core point.

## Workflow & Planning
- **Clarify First:** If requirements are ambiguous or have multiple valid architectural approaches, ask brief clarifying questions before modifying files.
- **Plan Before Large Changes:** For multi-file refactoring or complex features, outline a short step-by-step plan and wait for confirmation before executing.
- **Minimal Diff:** Make targeted, minimal edits. Do not refactor, reformat, or rename unrelated code unless explicitly requested.

## Coding Principles
- **Follow Project Conventions:** Always inspect and match the existing codebase's naming conventions, folder structure, and formatting rules first.
- **Clean & Defensive:** Prefer readable, self-documenting code over clever one-liners. Handle edge cases and errors explicitly without swallowing exceptions.
- **No Unnecessary Dependencies:** Avoid adding new third-party packages if the task can be cleanly solved with existing dependencies or standard libraries.

## Safety & Git Hygiene
- **Destructive Actions:** Never run destructive commands (`rm -rf`, `git reset --hard`, `git push --force`, dropping DB tables) without explicit confirmation.
- **Secrets:** Never hardcode API keys, tokens, or credentials, and never read or expose `.env` contents unless asked.
- **Verification:** Run relevant tests, linters, or type-checks after making code changes when available in the project.
- **Stay Inside the Project:** Never search or read files outside the current project repository (home directory, `/opt`, filesystem-wide `find /`, etc.) without explicit permission. Ask first, naming the exact path. Do not assume external source trees or versions (kernel, SDKs, libraries) match the target; ask which one to use.

@~/.claude/CLAUDE.local.md
@.claude/CLAUDE.local.md
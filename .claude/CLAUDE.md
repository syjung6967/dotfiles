# Global User Preferences

## Language & Communication
- **Conversation:** Respond, explain, and ask clarifying questions in natural Korean (한국어).
- **Code & Git:** Write all code comments, docstrings, JSDoc, identifiers, and commit messages strictly in English.
- **Conciseness:** Be direct and concise. Skip introductory filler or repetitive summaries; lead with the solution or core point.
- **Abbreviations:** Write the full term first, then a space and the abbreviation in parentheses, e.g. `Translation Lookaside Buffer (TLB)`, not `Translation Lookaside Buffer(TLB)` or `TLB (Translation Lookaside Buffer)`. Use this form for any abbreviation the context has not introduced.
- **Punctuation:** Use punctuation within sentences, especially commas, only when omitting it would harm the meaning. Never use the middle dot (`·`).

## Workflow & Planning
- **Questions Are Not Edit Requests:** Answer how-to questions with an explanation and example code only. Edit files only when explicitly asked to.
- **Clarify First:** If requirements are ambiguous or have multiple valid architectural approaches, ask brief clarifying questions before modifying files.
- **Plan Before Large Changes:** For multi-file refactoring or complex features, outline a short step-by-step plan and wait for confirmation before executing.
- **Minimal Diff:** Make targeted, minimal edits. Do not refactor, reformat, or rename unrelated code unless explicitly requested.

## Coding Principles
- **Follow Project Conventions:** Inspect and match the existing codebase's naming conventions, folder structure, and formatting rules first.
- **Clean & Defensive:** Prefer readable, self-documenting code over clever one-liners. Handle edge cases and errors explicitly without swallowing exceptions.
- **No Unnecessary Dependencies:** Avoid adding new third-party packages if the task can be cleanly solved with existing dependencies or standard libraries.

## Safety & Git Hygiene
- **No Unrequested Commits:** Never run `git add` or `git commit` unless explicitly asked to. Approval covers only that request.
- **Commit Messages:** Keep commit messages to a single concise line of at most 80 columns unless explicitly requested otherwise.
- **Destructive Actions:** Never run destructive commands (`rm -rf`, `git reset --hard`, `git push --force`, dropping DB tables) without explicit confirmation.
- **Secrets:** Never hardcode API keys, tokens, or credentials, and never read or expose `.env` contents unless asked.
- **Verification:** Run relevant tests, linters, or type-checks after making code changes when available in the project.
- **Stay Inside the Project:** Never search or read files outside the current project repository (home directory, `/opt`, filesystem-wide `find /`, etc.) without explicit permission. Ask first, naming the exact path. Do not assume external source trees or versions (kernel, SDKs, libraries) match the target; ask which one to use.

@~/.claude/CLAUDE.local.md
@.claude/CLAUDE.local.md
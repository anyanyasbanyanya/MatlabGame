# Ecomaxx Git message conventions

Apply these conventions to all future Ecomaxx development tasks.

- Write each commit message as one short, descriptive sentence of about 4–10 words.
- Keep pull request titles concise.
- Use one short sentence for each merge commit message.
- Avoid unnecessary commit bodies, bullet points, implementation summaries and testing reports.
- Limit pull request descriptions to one or two short sentences summarizing the changes. Avoid headings, lists, detailed implementation summaries and testing checklists.
- Put implementation decisions, test results and manual checklists in the Codex response or separate documentation. Report verification results and remaining testing requirements in the Codex response.
- Omit routine testing status such as "MATLAB verification is pending", "Awaiting SE1 verification" or "Manual testing required" from commit, pull request and merge messages. Briefly disclose known defects or consequential unresolved limitations when needed for accurate review.
- Keep pull requests in draft with auto-merge off until SE1 completes native MATLAB testing and approves the changes.
- Focus commits, pull request titles and descriptions, and merge messages on the main functional changes. Omit routine Markdown changes, including AGENTS.md, READMEs and task documentation. Keep file details in the Codex response.
- For documentation-only or primarily documentation changes, use a short message such as `Update project documentation`. Mention consequential documentation changes when needed for accurate review.
- Do not delete existing Markdown files unless explicitly instructed.
- Preserve Git history. Do not rewrite previous commits.

Example messages include `Simplify activity processing`, `Fix shower duration validation`, `Display best daily score` and `Merge Task 008`.

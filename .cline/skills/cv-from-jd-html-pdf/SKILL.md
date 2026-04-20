---
name: cv-from-jd-html-pdf
description: Tailor a CV to a provided Job Description (JD), generate a polished CV HTML, then export it to PDF. Use when the user asks to adapt CV/resume for a specific JD, create resume HTML, or produce PDF from the generated CV. Reads source CV data from docs/*.md and writes outputs to docs/output/.
---

# CV from JD → HTML → PDF

Generate a job-targeted CV from existing CV markdown files in `docs/`, then produce both HTML and PDF outputs.

## When to use this skill

Use this skill when the user asks to:
- customize/tailor CV for a job description (JD)
- create CV/resume HTML from existing profile data
- export final CV as PDF

## Expected inputs

1. CV source files in `docs/` (typically `*.md`)
2. A JD provided by the user in chat (text, markdown, or pasted link content)
3. Optional preferences:
   - output language (`vi` or `en`)
   - style tone (concise, technical, leadership, etc.)
   - target filename

If JD is missing, ask for it before generating output.

## Source discovery rules

1. Scan `docs/` and prioritize markdown CV sources:
   - `*.en.md` for English JD/output
   - `*.vi.md` for Vietnamese JD/output
2. If both exist and language is not explicit, infer from JD language.
3. Never invent experience, tools, projects, or metrics not present in source CV/JD context.
4. If critical info is missing, ask user a follow-up question.

## Output contract

Write outputs to `docs/output/`:
- HTML: `docs/output/<slug>.html`
- PDF: `docs/output/<slug>.pdf`

Slug format recommendation:
`<candidate-name>-<target-role>-cv`

Example:
- `docs/output/nguyen-quoc-luc-backend-engineer-cv.html`
- `docs/output/nguyen-quoc-luc-backend-engineer-cv.pdf`

## Workflow

1. **Read inputs**
   - Read CV markdown file(s) from `docs/`
   - Parse JD from user message
2. **Extract requirements from JD**
   - Required skills/stack
   - Seniority expectations
   - Domain/business context
   - Key responsibilities
3. **Map CV evidence to JD**
   - Reorder and rewrite bullets to prioritize relevant accomplishments
   - Emphasize matching technologies and project outcomes
4. **Generate tailored HTML CV**
   - Use `templates/cv-template.html` as structure/style baseline
   - Ensure print-friendly A4 layout
   - Keep formatting ATS-friendly and readable
5. **Export HTML to PDF**
   - Ensure dependencies are installed:

```bash
bash .cline/skills/cv-from-jd-html-pdf/scripts/install-html-to-pdf-deps.sh
```

   - Run:

```bash
bash .cline/skills/cv-from-jd-html-pdf/scripts/html-to-pdf.sh "docs/output/<slug>.html" "docs/output/<slug>.pdf"
```

6. **Verify outputs**
   - Confirm both files exist
   - Ensure PDF is non-empty and generated successfully
   - Summarize key tailoring decisions to the user

## Writing guidelines

- Keep claims factual and grounded in source CV
- Favor impact-oriented bullets (what was built, scale, outcomes)
- Keep concise and high signal; avoid fluff
- Preserve contact info unless user asks to redact
- Keep language consistent with selected output language

## Core CV quality criteria (must apply)

Use these principles when generating or revising CV content:

1. **Concise, professional, role-focused**
   - Target **1 page** by default (unless user explicitly requests longer and has extensive experience).
   - Include only information directly relevant to the target role/JD.
   - Keep wording direct and recruiter-friendly.

2. **Clean formatting and readability**
   - Use standard, readable fonts and clear section hierarchy.
   - Keep ATS-friendly structure (simple headings, consistent chronology).
   - Ensure no spelling/grammar issues in the output language.

3. **Accurate contact identity**
   - Include full name, target title, phone, email, and location.
   - Prefer professional-looking email format when available.
   - Keep contact details exactly as provided by source unless user requests changes.

4. **Evidence over generic statements**
   - Emphasize experience/achievements that show business or product value.
   - Prefer bullets with action + technical scope + outcome.
   - **Do not fabricate metrics**; if metrics are missing, ask user or use factual non-numeric impact wording.

## Required information structure

Ensure final CV includes these sections (names can vary by language):

1. **Personal Information**
   - Name, target role/title, and contact channels.
   - If user requires local-market format (e.g., Vietnam), include additional fields such as date of birth.

2. **Career Objective / Professional Summary**
   - A short 2–3 sentence role-targeted summary.

3. **Work Experience (reverse chronological)**
   - Most recent role first.
   - For each role, prioritize responsibilities and accomplishments aligned to JD.

4. **Education**
   - School, major, date range.
   - Include GPA only if useful/competitive or if user requests it.

## Developer-specific requirements

When target role is software/developer-related, ensure:

- A clear **Core Technical Skills** section (languages, frameworks, databases, APIs, tooling).
- **Project entries** include role, team context (if available), stack, and concrete contributions.
- Add credibility links when available (GitHub, portfolio, technical docs/blogs, product links).
- Highlight relevant engineering practices from source/JD (testing, CI/CD, reliability, maintainability, security, performance) without inventing claims.

## Quality checklist (before final response)

- JD requirements are clearly reflected in summary + experience bullets
- Most relevant stack appears in Skills/Experience sections
- CV is concise and typically fits one page
- Required structure is present (personal info, summary/objective, reverse-chronological experience, education)
- Developer CV includes technical skills + project role/stack/contribution + relevant links (if available)
- Wording is professional, error-free, and factual (no invented experience/metrics)
- HTML renders cleanly and prints to A4
- PDF successfully generated from the exact HTML output
- Output paths are reported back to user

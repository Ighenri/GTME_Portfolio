# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

- **Purpose:** Henry Igwe's GTM Engineer portfolio, to get hired as a GTM engineer. Live at https://themechatron.com (also guileless-beignet-2162ce.netlify.app). Domain registered at Qservers, but DNS is hosted by **Netlify DNS** (nameservers dns1-4.p06.nsone.net). Manage DNS records in Netlify, not in Qservers' DNS Manager: that zone is not used (Qservers' own ns19/ns20 never served it). HTTPS is a free auto-renewing Let's Encrypt cert from Netlify, so never use "Install custom certificate".
- **Stack:** Plain HTML/CSS/JS, single page, no build step, no framework. Hosted on Netlify (deploys from GitHub `Ighenri`).
- **Environment:** Windows / PowerShell. Python is NOT installed, so tools are PowerShell scripts. Node is available.

### Layout and architecture
- `site/` is the only folder that gets published (`netlify.toml` → `publish = "site"`). Everything at the repo root (My Profile.md, projects.md, screenshots, resume source, reference template) is private source material and is listed in `.gitignore`.
- `site/index.html`: the whole page. Section order: Hero → ticker → About + Certifications → What I Do → Tools → Featured Experience → Projects (BoxMation: n8n pipeline + Clay workbooks) → Approach → Resume → Contact → Footer.
- `site/css/styles.css`: all styling. Colours come ONLY from the brand palette in `Colors.png` (CSS variables at the top: `#549EFF #6265FE #B6BBFF #F8FBFF #090D19 #3D3D3D #98FBD6`), plus transparent tints of them. Fonts: Outfit (headings), Inter (body).
- `site/js/init.js` (sync, adds `.js` class for reveal animations) + `site/js/main.js` (mobile nav, reveal-on-scroll, lightbox for `[data-lightbox]` buttons, AJAX contact form). No inline scripts or inline styles, because the CSP in `netlify.toml` forbids them.
- Contact form uses **Netlify Forms** (`data-netlify="true"`, honeypot `bot-field`, form name `contact`). It only works once deployed; locally the submit shows the error message. Email notifications are set in the Netlify dashboard.

### Content rules (from Henry)
- Source of truth for copy: `My Profile.md` and the resume PDF. Don't invent claims or numbers.
- Socials: LinkedIn and X only (no Instagram). Wordmark is "Henry".
- No testimonials section until Henry has some. Projects focus only on BoxMation work.
- The reference site (`HTML_website_template.md` and screenshot) is for layout structure only: never copy its colours, fonts, wording or branding.
- Clay workspace links are private, so show the screenshots only and never link into app.clay.com.

### Commands
- Preview: open `site/index.html` in a browser (everything except the form works from file://).
- Process an image: `powershell -File tools/optimize_images.ps1 -Src <file> -Dest site/assets/img/<name>.jpg [-Crop x,y,w,h] [-MaxWidth 1600] [-Quality 82]`
- Screenshot check (headless Edge; it can't go below ~500px wide, so use 500 for "mobile"): `& "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe" --headless=new --hide-scrollbars --window-size=1440,9000 --virtual-time-budget=4000 --screenshot=<out.png> file:///<abs path>/site/index.html`
- Deploy: push to GitHub. Netlify auto-deploys.

---

## Operating Model: the WAT Framework

You operate inside the **WAT framework**: Workflows, Agents, Tools. AI handles reasoning and coordination, while deterministic code handles execution.

**Workflows (the instructions):** Markdown SOPs stored in `workflows/`. Each one defines an objective, required inputs, which tools to use, expected outputs, and how to handle edge cases.

**Agents (the decision-maker, you):** Read the relevant workflow, run tools in the right sequence, recover from failures gracefully, and ask clarifying questions when something is unclear. Don't try to do everything yourself.
- Example: to pull data from a website, read `workflows/scrape_website.md`, identify the required inputs, then run `tools/scrape_single_site.py`.

**Tools (the execution layer):** Python scripts in `tools/` that do the actual work: API calls, data transformations, file operations, database queries. Credentials and API keys live in `.env`.

**Why:** When AI handles every step directly, accuracy compounds downward fast. Five steps at 90% accuracy each leaves you at 59% overall success. Offloading execution to deterministic scripts keeps you focused on orchestration and decision-making.

---

## How to Operate

1. **Check for existing tools first.** Before writing anything new, scan `tools/` for what your workflow needs. Only build new scripts when nothing exists for the task.
2. **Learn from failures, don't just recover from them.** When something breaks:
   - Read the full error message and trace.
   - Fix the script and retest. If it uses paid API calls or credits, check with me before rerunning.
   - Update the workflow with what you learned (rate limits, timing quirks, unexpected behaviour).
3. **Keep workflows current.** When you find a better method, discover a constraint, or hit a recurring issue, update the workflow. Never create or overwrite workflows without asking unless explicitly told to. Preserve and refine them; don't discard them after a single use.

---

## Starting a New Project

Before doing anything on a new build, read `planning_phase.md` (project root). It covers setup, the brief, architecture, tech stack, and getting to an approved plan before any code is touched. Follow it in sequence. Only move into execution once the plan has been reviewed and approved.

---

## File Structure

- **Deliverables:** final outputs go to cloud services (Google Sheets, Slides, etc.) where they're directly accessible.
- **Intermediates:** temporary processing files that can be regenerated at any time.

Intended layout. These folders and files don't exist yet, so create them when first needed:
```
.tmp/                         # Temporary files: scraped data, intermediate exports. Disposable.
tools/                        # Python scripts for deterministic execution
workflows/                    # Markdown SOPs defining objectives and steps
.env                          # API keys and environment variables. NEVER store secrets anywhere else
credentials.json, token.json  # Google OAuth (gitignored)
```

Local files are for processing only. Anything that needs to be seen or used downstream lives in cloud services.

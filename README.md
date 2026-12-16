# Automating a 52-Card Deck with a Repurposed Pi Coding Agent

Canva's Bulk Create sits behind a paid subscription, and generating 52 visually consistent playing cards by hand is tedious. Instead of paying for a template tool or manually prompting an image generator 52 times, I took a sandboxed terminal coding agent (`@earendil-works/pi-coding-agent`), rewrote its system prompt to turn it into a **playing-card design agent**, and let it build and run an automated generation pipeline—all under a strict **$5 OpenRouter budget**.

![Sample Reference vs Generated Cards](./assets/showcase-grid.png)
*(Replace with a side-by-side grid of your reference card and 3–4 generated cards)*

---

## Architecture: The Two-Model Split

Running a single flagship model for both agentic file/terminal work and image generation burns through a small budget fast. Instead, both steps share one `$5`-capped OpenRouter key across two specialized models:

| Role | Model | Purpose |
| :--- | :--- | :--- |
| **The Brain (Pi Agent)** | `z-ai/glm-5.3-flash` | Inspects the reference card and JSON dataset, writes the zero-dependency Node.js script, and iterates on layout prompts. |
| **The Artist (Batch Script)** | `bytedance-seed/seedream-5-5` | Called programmatically by the Node script with the base64 reference card to render all 52 cards in a consistent style. |

---

## Step 1: OpenRouter Setup & the $5 Guardrail

Before touching any agent loop, I put a hard spend limit on the API key so a runaway script couldn't drain my account:

1. Create an account on [OpenRouter](https://openrouter.ai/) and add **$5** in credits.
2. Go to **Keys → Create Key**.
3. Set a **Credit Limit** of `$5.00` directly on the key.
4. Copy the key. (never paste it into the agent chat or commit it to Git).

---

## Step 2: Deploying the Sandboxed Pi Container

The agent runs inside an unprivileged Docker container (`pi-designbox`) with two named volumes—one for project files (`/workspace`) and one for Pi's persistent config/state (`/home/agent/.pi`):

```bash
# 1. Build the container image using Dockerfile
docker build -t pi-designbox .

# 2. Run the container with persistent volumes and your .env file
docker run --rm -it \
  -v pi-design-agent-work:/workspace \
  -v pi-design-agent-state:/home/agent/.pi \
  pi-designbox
```

Copy your character dataset and reference card into `/workspace`:
```bash
docker cp ./data/characters.json <container_name>:/workspace/
docker cp ./assets/reference-card.png <container_name>:/workspace/
```
(character.json is the file that contains all the details about all the characters. reference-card.png is the first card that I created using gemini-neon.)
---

## Step 3: Turning a Coding Agent into a Design Agent

By default, `pi-coding-agent` uses a minimal system prompt built for inspecting and editing code. Dropping a custom `SYSTEM.md` into `/workspace/.pi/SYSTEM.md` overrides that preamble while preserving Pi's core tools (`read`, `bash`, `edit`, `write`).

I kept the exact tool instructions intact and swapped only the role definition from *coding assistant* to *playing-card design assistant*:

```markdown
You are a playing-card design assistant running inside pi, an agent harness.
Help users inspect reference assets and data files, run commands/scripts, and
design, generate, and refine print-ready playing cards with consistent visual
style, layout, and typography.
```

See the full prompt in [`./SYSTEM.md`](./SYSTEM.md).

---

## Step 4: Writing & Running the Batch Pipeline

Inside the container, I launched `pi` with **`z-ai/glm-5.3-flash`** selected via `/model`.

1. **Zero-dependency pivot:** The slim Node container didn't have Python installed, so instead of rebuilding the image, I had GLM-5.3-Flash write a pure Node.js script using only built-in `fetch` and `fs`.
2. **One-card sanity check:** Before running all 52 characters, the script generated a single test card (Maharana Pratap) against the Shivaji reference image to verify layout, typography, and stat chips.
3. **Full 52-card run:** Once the single-card output matched the reference style, I ran the batch script for the full deck:
   ```bash
   node /workspace/generate_cards.mjs
   ```
   The full batch took **~30–40 minutes** to complete and stayed within the **$5** cap. *(Final spend: `$X.XX` — update with your actual OpenRouter usage.)*

---

## Lessons Learned & Gotchas

* **Keep API keys out of agent chat:** Authenticate Pi with `/login` or pass `OPENROUTER_API_KEY` via `--env-file` / `docker exec -e` so secrets never enter the conversation history.
* **Test 1 card before scaling to 52:** Catching a layout or stat-field mismatch on card #1 saves almost your entire budget.
* **Skip Python if Node is already there:** Native `fetch` + `fs` in modern Node handles base64 image encoding, REST calls, and file writes with zero `npm install` overhead.

---

## Credits & License

* Code, `Dockerfile`, and prompt configuration are licensed under MIT.
* *(Optional: Add a note here if your 52-card artwork and character roster are all-rights-reserved.)*

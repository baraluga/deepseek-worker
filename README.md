# deepseek-worker

Route I/O-heavy tasks to DeepSeek so Claude (or any expensive AI coding tool) only handles reasoning.

**The rule: Thinking → Claude. I/O → DeepSeek.**

Inspired by [this pattern](https://medium.com/@kunalbhardwaj598/i-was-burning-through-claude-codes-weekly-limit-in-3-days-here-s-how-i-fixed-it-0344c555abda).

---

## What's in the box

| Tool | What it does |
|---|---|
| `ask-deepseek` | Reads one or more files, answers a question — Claude gets the summary instead of reading the files itself |
| `deepseek-write` | Generates boilerplate files (tests, configs, docs) — Claude reviews and edits the 5% that needs real reasoning |
| `extract-chat` | Strips a Claude Code JSONL session transcript down to readable dialogue, for use with `ask-deepseek` |

---

## Setup (one-time, per machine)

**1. Clone and run setup**

```bash
git clone <your-private-repo-url> ~/repos/deepseek-worker
cd ~/repos/deepseek-worker
chmod +x setup.sh
./setup.sh
```

The script will:
- Create a Python venv and install `openai`
- Symlink all three tools into `~/bin/`
- Prompt you to paste your DeepSeek API key and save it to your shell rc

**2. Get a DeepSeek API key**

Sign up and create a key at https://platform.deepseek.com/api-keys

**3. Add `~/bin` to your PATH** (if not already)

```bash
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

**4. Integrate into a project**

Append the routing rules to your project's `CLAUDE.md`:

```bash
cat CLAUDE.md.snippet >> /path/to/your/project/CLAUDE.md
```

That's it. Claude will self-route from that point on.

---

## Usage

### `ask-deepseek`

Ask a question about one or more files without burning Claude context tokens:

```bash
ask-deepseek --paths src/main.py src/config.py \
             --question "What environment variables does this app require?"
```

### `deepseek-write`

Generate a boilerplate file from a spec and optional reference files:

```bash
deepseek-write --spec "pytest test file for the auth module" \
               --context src/auth.py \
               --target tests/test_auth.py
```

### `extract-chat`

Strip a Claude Code session transcript to plain dialogue:

```bash
# Find your session files
ls ~/.claude/projects/

# Extract
extract-chat ~/.claude/projects/<project-slug>/session.jsonl -o /tmp/chat.txt

# Then use with ask-deepseek to update docs
ask-deepseek --paths /tmp/chat.txt docs/architecture.md \
             --question "What updates are needed? Give exact edits."
```

---

## How token savings work

| Task | Before | After |
|---|---|---|
| Read 3 × 400-line files to answer 1 question | ~8,000 tokens | ~400 tokens |
| Generate a 200-line test file | ~4,000 output tokens | ~200 tokens (review only) |
| Update docs after a feature session | ~5,000 tokens | ~200 tokens |

---

## Model

Default model: `deepseek-v4-flash`

Override per-call with `--model`:

```bash
ask-deepseek --model deepseek-v3 --paths file.py --question "..."
```

---

## Works with any project

This repo is intentionally project-agnostic. One clone, many projects:

```
~/repos/deepseek-worker/   ← clone once
~/repos/project-a/CLAUDE.md  ← append snippet
~/repos/project-b/CLAUDE.md  ← append snippet
~/repos/project-c/CLAUDE.md  ← append snippet
```

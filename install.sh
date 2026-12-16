#!/usr/bin/env bash
# Installs the 20 Claude Code tools from the @techit160 TikTok post.
# Run on your own computer (macOS or Linux) with Claude Code, Node.js (npx) and git installed.
# The MCP tools need API keys: export them before running, or the script skips them.
#   export PERPLEXITY_API_KEY=...  FIRECRAWL_API_KEY=...  ELEVENLABS_API_KEY=...
set -u

ok()   { printf '\033[32m✔ %s\033[0m\n' "$1"; }
warn() { printf '\033[33m! %s\033[0m\n' "$1"; }
run()  { echo "→ $*"; "$@" || warn "failed: $*"; }

command -v claude >/dev/null || { echo "Claude Code (claude) is not installed"; exit 1; }
command -v npx    >/dev/null || { echo "Node.js (npx) is not installed"; exit 1; }

plugin() { # $1 = owner/repo marketplace, $2 = plugin@marketplace
  run claude plugin marketplace add "$1"
  run claude plugin install "$2"
}

echo "== Build =="
# 01 gstack (needs Bun; the setup script installs it with --yes)
if [ ! -d "$HOME/.claude/skills/gstack" ]; then
  run git clone --single-branch --depth 1 https://github.com/garrytan/gstack.git "$HOME/.claude/skills/gstack"
  (cd "$HOME/.claude/skills/gstack" && ./setup --yes) || warn "gstack setup failed"
else ok "gstack already installed"; fi
# 02 Superpowers
plugin obra/superpowers-marketplace superpowers@superpowers-marketplace
# 03 agent-skills (Addy Osmani, Google)
plugin addyosmani/agent-skills agent-skills@addy-agent-skills
# 04 Playwright MCP (Microsoft)
run claude mcp add --scope user playwright -- npx -y @playwright/mcp@latest

echo "== Design =="
# 05 impeccable
plugin pbakaus/impeccable impeccable@impeccable
# 06 frontend-design (Anthropic)
plugin anthropics/skills example-skills@anthropic-agent-skills
# 07 HyperFrames
plugin heygen-com/hyperframes hyperframes@hyperframes
# 08 Remotion skills
run npx -y skills add remotion-dev/skills -g -a claude-code -y

echo "== Research =="
# 09 Perplexity MCP
if [ -n "${PERPLEXITY_API_KEY:-}" ]; then
  run claude mcp add --scope user perplexity -e PERPLEXITY_API_KEY="$PERPLEXITY_API_KEY" -- npx -y @perplexity-ai/mcp-server
else warn "Perplexity skipped: set PERPLEXITY_API_KEY"; fi
# 10 Firecrawl MCP
if [ -n "${FIRECRAWL_API_KEY:-}" ]; then
  run claude mcp add --scope user firecrawl -e FIRECRAWL_API_KEY="$FIRECRAWL_API_KEY" -- npx -y firecrawl-mcp
else warn "Firecrawl skipped: set FIRECRAWL_API_KEY"; fi
# 11 find-skills (Vercel)
run npx -y skills add vercel-labs/skills --skill find-skills -g -a claude-code -y
# 12 graphify
plugin Graphify-Labs/graphify graphify@graphify

echo "== Make =="
# 13 ElevenLabs MCP (needs uv: https://docs.astral.sh/uv/)
if [ -n "${ELEVENLABS_API_KEY:-}" ]; then
  run claude mcp add --scope user elevenlabs -e ELEVENLABS_API_KEY="$ELEVENLABS_API_KEY" -- uvx elevenlabs-mcp
else warn "ElevenLabs skipped: set ELEVENLABS_API_KEY"; fi
# 14 Hypit
run npx -y skills add hypit-ai/hypit -g -a claude-code -y
# 15 Humanizer
plugin blader/humanizer humanizer@humanizer
# 16 LinkedIn Agent (11 skills)
plugin Jakeschincariol/linkedin-agent-skill linkedin-agent@linkedin-agent-skill

echo "== Run =="
# 17 Composio: get your personal MCP URL from https://dashboard.composio.dev, then:
#   claude mcp add --scope user --transport http composio <YOUR_COMPOSIO_MCP_URL>
warn "Composio: add it by hand with the URL from your Composio dashboard (see README)"
# 18 claude-mem (opens a browser page to finish setup)
run npx -y claude-mem install
# 19 OmniRoute: optional, not installed automatically (see README)
warn "OmniRoute: optional, see README before using it"
# 20 SkillSpector (NVIDIA): CLI + its Claude skill
if command -v uv >/dev/null; then run uv tool install skillspector; else run python3 -m pip install --user skillspector; fi
run npx -y skills add NVIDIA/SkillSpector --skill skill-inspector -g -a claude-code -y

ok "Done. Restart Claude Code, then run /plugin and /mcp to check everything loaded."

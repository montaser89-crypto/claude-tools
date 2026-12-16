# الـ 20 أداة من منشور @techit160: طريقة التثبيت

## التثبيت على جهازك (أمر واحد)

1. لازم يكون عندك Claude Code و Node.js و git.
2. أدوات الـ MCP تحتاج مفاتيح API. حطها قبل التشغيل، والسكربت يتخطى أي أداة ما لقى مفتاحها:

```bash
export PERPLEXITY_API_KEY=...   # perplexity.ai/settings/api
export FIRECRAWL_API_KEY=...    # firecrawl.dev
export ELEVENLABS_API_KEY=...   # elevenlabs.io
```

3. شغّل السكربت:

```bash
bash install.sh
```

4. أعد تشغيل Claude Code، وبعدها اكتب `/plugin` و `/mcp` وتأكد إن كل شي اشتغل.

## وش يثبّت السكربت

| # | الأداة | طريقة التثبيت | ملاحظة |
|---|---|---|---|
| 01 | gstack | `git clone` + `./setup` | يثبّت Bun لو مو موجود |
| 02 | Superpowers | plugin | |
| 03 | agent-skills (Addy Osmani) | plugin | 26 سكل |
| 04 | Playwright | MCP | |
| 05 | impeccable | plugin | |
| 06 | frontend-design | plugin (Anthropic) | |
| 07 | HyperFrames | plugin | |
| 08 | Remotion skills | `npx skills` | |
| 09 | Perplexity | MCP | يحتاج مفتاح |
| 10 | Firecrawl | MCP | يحتاج مفتاح |
| 11 | find-skills | `npx skills` | |
| 12 | graphify | plugin | الـ CLI حقه: `uv tool install graphifyy` |
| 13 | ElevenLabs | MCP | يحتاج مفتاح و `uv` |
| 14 | Hypit | `npx skills` | |
| 15 | Humanizer | plugin | |
| 16 | LinkedIn Agent | plugin | 11 سكل |
| 17 | Composio | **يدوي** | تحت |
| 18 | claude-mem | `npx claude-mem install` | يفتح صفحة في المتصفح تكمّل فيها الإعداد |
| 19 | OmniRoute | **ما ينثبّت تلقائي** | تحت |
| 20 | SkillSpector | CLI + سكل | |

### Composio (يدوي)
سجّل في dashboard.composio.dev وانسخ رابط الـ MCP حقك، وبعدها:

```bash
claude mcp add --scope user --transport http composio <رابط_الـMCP_حقك>
```

### OmniRoute (اختياري)
هذا مو سكل. هو بروكسي يمرّر طلبات Claude لمزوّدين ثانيين لما يخلص حدّك. يعني كودك ومحادثاتك بتروح لجهات ثانية غير Anthropic. لو تبيه:

```bash
npx omniroute
```

واتبع تعليماته في github.com/cheaper-inference/OmniRoute.

## نتيجة فحص SkillSpector

فحصت كل السكلز بـ SkillSpector (فحص ثابت بدون LLM) قبل التثبيت:

- **آمنة:** find-skills, frontend-design, linkedin-agent
- **تحذير بسيط:** humanizer, hypit
- **"DO_NOT_INSTALL":** superpowers, agent-skills, impeccable, hyperframes, remotion, graphify، **وحتى سكل SkillSpector نفسها**

راجعت كل التنبيهات العالية وحدة وحدة، وكلها إنذارات كاذبة. الفاحص يطابق كلمات بس: مثلاً "without warning" داخل مثال كتابة اعتبرها "إلغاء تحذيرات"، وأي ذكر لمجلد `~/.claude/skills` اعتبره "وصول لإعدادات الوكيل". ما لقيت أي كود يسرّب بيانات أو تعليمات مخفية خبيثة.

- **claude-mem:** فحصت السكلز حقته بس. التنبيهات الحرجة طلعت كود يكلم الـ worker المحلي حقه (127.0.0.1)، وخاصية إشعارات Telegram اختيارية. انتبه إنه يركّب hooks تشتغل مع كل جلسة، ويحفظ كل شغلك في قاعدة بيانات على جهازك.
- **gstack:** ما خلص فحصه لأن الريبو كبير (157MB). وسكربت `./setup` حقه ينزّل Bun ويبني أدوات على جهازك. لو تبي تفحصه بنفسك: `skillspector scan ~/.claude/skills/gstack --no-llm`
- الأدوات الـ MCP (Perplexity, Firecrawl, ElevenLabs, Playwright, Composio) ما تنفحص بهالطريقة لأنها باكجات npm/PyPI رسمية من الشركات نفسها، مو سكلز.

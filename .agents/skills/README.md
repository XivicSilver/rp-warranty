# Skills

`.agents/skills/` is the single copy; `.claude/skills/` is the same files for Claude Code. Change a skill here, then copy it there.

Public skills, copied at a fixed commit. None is installed as a plugin, and none fetches anything at run time.

| Skill | Source | Commit | Licence | What we changed |
| --- | --- | --- | --- | --- |
| `test-driven-development` | [obra/superpowers](https://github.com/obra/superpowers) | `22f0b46` | MIT | Added "In This Repository"; removed a pointer to a skill we do not have |
| `react-best-practices` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | `5a37a63` | MIT, as its `SKILL.md` says; the source has no licence file | `SKILL.md` rewritten. 22 of the 70 rules left out: they need Next.js, server rendering, SWR or browser storage, or load data in a component. Eleven adapted |
| `symfony-tdd` | [MakFly/superpowers-symfony](https://github.com/MakFly/superpowers-symfony): `tdd-with-phpunit`, `functional-tests` | `83522d8` | MIT | `SKILL.md` is ours; `references/` unchanged |
| `doctrine-postgresql` | same: the seven `doctrine-*` skills | `83522d8` | MIT | `SKILL.md` is ours; `references/` unchanged |
| `symfony-voters` | same: `symfony-voters` | `83522d8` | MIT | `SKILL.md` is ours; `references/` unchanged |
| `as400-integration` | same: `symfony-messenger`, `messenger-retry-failures` | `83522d8` | MIT | `SKILL.md` is ours; `references/` unchanged |
| `security-audit` | [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) | `c1c8a8c` | MIT | Nothing |

- Where a `SKILL.md` and its `references/` disagree, the `SKILL.md` wins.
- `security-audit` stays at the version of Sep 14, 2026. The one of Dec 9, 2026 adds scripts that start other agents and download packages; read them before moving to it. A full audit starts many agents, so run it only when someone asks for one.
- The `superpowers-symfony` originals pre-approve shell commands (`allowed-tools: Bash`) and ship a start-up hook. Both are left out; do not bring them back in an update.

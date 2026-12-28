# Agent profiles

OpenHands agent profiles for the `odysseus` workspace (see `workspaces.sh` in `chriszhang08/odysseus`).
A profile fixes which **secrets** and **MCP servers** a run can reach. It has no skill or plugin field:
skills and plugins are installed once per agent server.

| Profile | Model | Secrets | MCP servers |
|---|---|---|---|
| [`odysseus`](odysseus.json) | sonnet, medium | `CLAUDE_CODE_OAUTH_TOKEN`, `ODYSSEUS_PUBLICATION_CREDENTIAL`, `ODYSSEUS_URL`, `ODY_RAILWAY_TOKEN` | none |

`secret_refs` and `mcp_server_refs` are strict lists: `null` would mean everything, `[]` nothing. The
profile must list `CLAUDE_CODE_OAUTH_TOKEN` itself to receive it.

## Apply

```bash
AGENT_SERVER_URL=http://127.0.0.1:8000 [SESSION_API_KEY=...] scripts/apply-profiles.sh
```

It saves each file (overwriting a profile of the same name) and fails if a profile has a dangling MCP
reference. A secret name that the server does not store is not reported; check it against
`GET /api/settings/secrets`.

## Plugins

Each automation under [`plugins/`](../plugins) is versioned by its `.plugin/plugin.json`. A manifest names
the profile it runs under in `runtime.agent_profile.default_name`; `claude-haiku-healthcheck` asks for
`claude-haiku`, which is not one of the profiles here.

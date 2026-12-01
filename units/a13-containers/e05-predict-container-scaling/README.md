# a13-e05-predict-container-scaling `[PREDICT]` (S)

## Goal

Read `main.bicep` and the **constructed** fixtures. Predict replica-range and scale-to-zero behaviour for `ca-a13e05-web`, `ca-a13e05-api`, and `ca-a13e05-worker` under the stated loads. Do not change `main.bicep`. Do not call Azure.

Azure Container Apps scale by combining **limits** (`minReplicas` / `maxReplicas`) and **rules**. HTTP rules add a replica when concurrent HTTP requests **exceed** `concurrentRequests`, up to `maxReplicas`. Min 0 allows scale-to-zero; min 1 or higher keeps at least that many replicas. You are not billed usage when a revision is at zero replicas. Source: <https://learn.microsoft.com/azure/container-apps/scale-app> (Scale definition; HTTP) and <https://learn.microsoft.com/azure/container-apps/billing> (No replicas are running).

Learn does **not** publish a closed formula from request count to exact replica count (no `ceil(requests / concurrentRequests)` on that page). Do not invent one. Answer from the fixture scale block and those Learn statements only.

## Topology in `main.bicep`

Consumption environment `cae-a13e05-lab`. Three apps:

| App | min | max | HTTP `concurrentRequests` |
|---|---|---|---|
| `ca-a13e05-web` | 0 | 10 | 20 |
| `ca-a13e05-api` | 1 | 5 | 50 |
| `ca-a13e05-worker` | 2 | 2 | none (no `rules`) |

## Fixtures

`fixtures/container-apps.json` is constructed in the shape of `az containerapp show` for those three apps. Command reference: <https://learn.microsoft.com/cli/azure/containerapp#az-containerapp-show>. Subscription IDs are all-zero (see `fixtures/NOTE.md`).

For **Idle** headings, assume no HTTP requests. For **exceed 20** / **stay at 10** / **exceed 50**, use Learn's "when the number of HTTP requests exceeds this value, the app adds another replica … up to `maxReplicas`" wording. Do not write an exact replica number unless min equals max.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Do not invent extra CLI output. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Idle web`
- `## Idle api`
- `## Idle worker`
- `## Scale to zero`
- `## Web when concurrent HTTP requests exceed 20`
- `## Api when concurrent HTTP requests stay at 10`
- `## Worker when concurrent HTTP requests exceed 50`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

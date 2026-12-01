# a13-e05-predict-container-scaling

Fixtures are constructed (all-zero subscription IDs). See `fixtures/NOTE.md`. Do not treat them as live `az` output. Scale is limits plus rules. HTTP rules add a replica when concurrent HTTP requests exceed `concurrentRequests`, up to `maxReplicas`. Min 0 allows scale-to-zero. Learn does not give a closed replica-count formula. Sources: <https://learn.microsoft.com/azure/container-apps/scale-app> and <https://learn.microsoft.com/azure/container-apps/billing>.

## Idle web
**0 replicas** (min 0, no HTTP requests). The app can scale to zero.

## Idle api
**1 replica.** Min is 1, so at least one replica stays running even with no requests.

## Idle worker
**2 replicas.** Min and max are both 2, so the revision stays at 2.

## Scale to zero
**Only `ca-a13e05-web`.** Its min is 0. `ca-a13e05-api` min is 1; `ca-a13e05-worker` min is 2. Learn: set min to 1 or higher if a replica must always run; usage charges stop when a revision is at zero replicas.

## Web when concurrent HTTP requests exceed 20
The HTTP rule's `concurrentRequests` is 20, so the app **adds another replica** and continues adding up to **max 10**. Exact replica count is not stated on Learn.

## Api when concurrent HTTP requests stay at 10
10 does **not** exceed `concurrentRequests` 50, so the HTTP rule does not add a replica. The app stays at **min 1**.

## Worker when concurrent HTTP requests exceed 50
**Still 2 replicas.** There are no scale rules. Min equals max equals 2, so HTTP load does not change the replica count.

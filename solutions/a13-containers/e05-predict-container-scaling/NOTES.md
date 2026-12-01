# Notes

**Why it is correct.** Answers use only the fixture scale blocks and Learn's wording: "When the number of HTTP requests exceeds this value, the app adds another replica. The app continues to add replicas up to the `maxReplicas` amount." Min 0 allows scale-to-zero; set min to 1 or higher if a replica must always run. No invented `ceil(requests / concurrentRequests)` formula (that page does not publish one). Sources: <https://learn.microsoft.com/azure/container-apps/scale-app> and <https://learn.microsoft.com/azure/container-apps/billing>.

**Numbers / SKUs.** Web 0–10 / 20; api 1–5 / 50; worker 2–2 / no rules. Fixtures are constructed with all-zero IDs (`fixtures/NOTE.md`).

**Alternatives.** A KEDA-doc formula is out of scope: the course grades the Learn page, not KEDA's scaler math.

**The usual mistake.** Claiming api can scale to zero, or writing an exact replica count for web under load.

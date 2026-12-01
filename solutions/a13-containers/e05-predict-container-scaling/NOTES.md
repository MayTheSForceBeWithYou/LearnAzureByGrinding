# Notes

**Why it is correct.** Answers use only the fixture scale blocks and Learn's min/max plus "exceeds concurrentRequests → add a replica up to max" wording. No invented `ceil` formula.

**Numbers / SKUs.** Web 0–10 / 20; api 1–5 / 50; worker 2–2 / no rules.

**Alternatives.** A KEDA-doc formula is out of scope: the course grades the Learn page, not KEDA's scaler math.

**The usual mistake.** Claiming api can scale to zero, or writing an exact replica count for web under load.

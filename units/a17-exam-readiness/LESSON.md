# A17: Exam readiness

## Advance organizer

You have finished the AZ-104 skill units through backup. This unit is exam readiness: Microsoft's practice assessment, a bullet-by-bullet walk of the official study guide against this course's coverage matrix (SPEC 5.3), and a personal gap plan before you book. No new billable resources. Composition is intentional: no required `[WRITE]`, `[MODIFY]`, `[BUG]`, or `[WHATIF]`—the work is `[PREDICT]`, `[EXPLAIN]`, `[PORTAL]` / `[CLI]` walkthroughs, and practice-assessment runs.

You must already know: the units behind every domain you will sit (**A00–A16** as covered), plus **A05** if you still have the disposable Entra test tenant for directory review.

After this unit you can:
- Run the current Microsoft practice assessment path and state what the legacy Learn assessment status is
- Walk the April 17, 2026 skills outline against SPEC 5.3 without inventing bullets
- Re-check Entra topics in the A05 test tenant (or Learn sandbox only if that tenant is gone)
- Name exam duration, passing score, sandbox, and renewal from official pages
- Build a gap list that maps weak bullets to course units—not to random third-party dumps

## Foundations

### Official study guide (skills as of April 17, 2026)

Primary source: <https://learn.microsoft.com/credentials/certifications/resources/study-guides/az-104> (`en-us` form also resolves). The guide's section **"Skills measured as of April 17, 2026"** is the outline you walk. Domain weights quoted from that page:

- "Manage Azure identities and governance (20–25%)"
- "Implement and manage storage (15–20%)"
- "Deploy and manage Azure compute resources (20–25%)"
- "Implement and manage virtual networking (15–20%)"
- "Monitor and maintain Azure resources (10–15%)"

Under **Implement and manage storage**, the live guide includes **"Configure soft delete for blobs and containers"**. SPEC 5.3 / A08 currently cover that topic only in concept—A08 teaches file-share soft delete—so treat blob and container soft delete as a known gap: read the Learn pages for soft delete for blobs and soft delete for containers, then record the bullet in your personal gap list. Sources: <https://learn.microsoft.com/azure/storage/blobs/soft-delete-blob-overview>, <https://learn.microsoft.com/azure/storage/blobs/soft-delete-container-overview>.

Under **Create and configure virtual machines**, the live guide lists: **"Configure encryption at host for Azure virtual machines"**. Keep that wording as quoted from the study guide—do not substitute ADE for the official bullet (ADE remains optional lab context from A12 until its Learn retirement date).

Audience tools the guide names for experience: PowerShell, Azure CLI, the Azure portal, Azure Resource Manager templates or Bicep files, and Microsoft Entra ID. Those are used across the course, not in one exercise.

Walk each official bullet against SPEC section 5.3. Capstones reuse skills; they do not replace the primary unit. If a bullet feels weak, return to that unit's lesson and exercises—do not invent new labs here.

### Practice assessment paths

Certification page: <https://learn.microsoft.com/credentials/certifications/azure-administrator/>. Study guide tip (verbatim structure): a new Practice Assessment experience is available on AI Skills Navigator; sign in from the Azure Administrator Associate certification page and launch the Practice Assessment. The guide also still hosts the legacy link: `https://aka.ms/AZ104-LearnPA`. That short link redirects to the Learn practice assessment URL. The study guide states legacy Practice Assessments on Learn **"are no longer being updated"** and **"We strongly recommend using the new experience."** Prefer AI Skills Navigator; use the legacy link only as the secondary path Microsoft still publishes.

Practice Assessments are preparation, not the exam: they are free and repeatable; they are not the same questions as the live exam and do not match full exam length or complexity (see Microsoft's Practice Assessments overview linked from the certification pages).

### Exam mechanics from official pages

From the study guide useful-links table: **"A score of 700 or greater is required to pass."** Exam sandbox: explore the environment from the guide's exam sandbox link before exam day. From the certification page: **"You will have 100 minutes to complete this assessment."** Renewal frequency on that page: **12 months**. Register with a personal MSA when possible—the certification page warns organizational AAD registration can lose exam records if you leave the org.

No new billable Azure resources in A17. Optional Entra walkthroughs that create or modify directory objects use the **A05 test tenant** and the course `expectedEntraTenantId` refusal. Everything else uses the personal subscription only for read-only portal/CLI review. If the test tenant is already deleted, Entra review is Microsoft Learn sandbox and `[EXPLAIN]` only (SPEC A17).

### How to use this unit's time

1. Take the current practice assessment once cold; record domain-level misses.
2. Walk the April 17, 2026 outline against SPEC 5.3; mark bullets you cannot teach back in one sentence.
3. Re-open the matching unit lesson (and drills) for each miss—A12 for encryption at host, A08 for blob and container soft delete, A15 for Monitor, A16 for Backup/ASR, A05 for Entra, and so on.
4. Retake the practice assessment; stop when misses are narrow enough to schedule.
5. On exam day, use the official sandbox once so the UI is not a surprise.

Do not treat third-party brain dumps as a substitute for the study guide or this course's matrix.

## Worked example: Encryption at host on the April 2026 outline

You open the study guide to **Deploy and manage Azure compute resources** → **Create and configure virtual machines** and see **"Configure encryption at host for Azure virtual machines"** listed as of April 17, 2026. Your notes from an older blog still say "ADE is the AZ-104 disk encryption topic," so you skip host-based encryption and only review BitLocker/DM-Crypt with Key Vault.

The live study guide is authoritative for what the exam measures on a given date. A12 teaches encryption at host as the official bullet and keeps ADE as an optional lab that Learn schedules for retirement on September 15, 2028. Skipping host encryption because an older secondary source emphasized ADE is studying the wrong primary objective.

**The plausible wrong reading.** You might treat any disk-encryption story as fungible exam credit. The April 17, 2026 guide names encryption at host; ADE knowledge helps historically and in the optional lab, but it is not a substitute for that quoted bullet.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| Practice assessment vs exam | Practice is free prep with different questions and length. Exam is proctored, scored, timed (100 minutes; pass ≥ 700). |
| AI Skills Navigator vs legacy Learn PA | Navigator is the recommended, updated experience. Legacy `aka.ms/AZ104-LearnPA` still resolves but is no longer updated. |
| Study guide vs SPEC 5.3 | Guide is the official skill list. SPEC 5.3 maps each bullet to a primary unit and exercise style. |
| Encryption at host vs ADE | Host encryption is the April 2026 VM bullet. ADE is optional/legacy lab context until 15 Sep 2028. |
| Blob/container soft delete vs file-share soft delete | Study guide names blobs and containers under storage. A08 covers file-share soft delete in depth; treat blob/container soft delete as a known gap until you read those Learn pages. |
| A05 test tenant vs personal directory | A17 Entra create/modify work stays in the disposable test tenant; personal Default Directory is for non-Entra review. |
| Capstone vs primary unit | C1–C3 reuse skills; they do not replace A04/A11/A16 (and peers) as primary coverage. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [AZ-104 study guide](https://learn.microsoft.com/credentials/certifications/resources/study-guides/az-104)
- [Azure Administrator Associate certification](https://learn.microsoft.com/credentials/certifications/azure-administrator/)
- [Legacy practice assessment short link](https://aka.ms/AZ104-LearnPA) (still hosts; Learn says no longer updated)
- [Practice Assessments overview](https://learn.microsoft.com/credentials/certifications/practice-assessments-for-microsoft-certifications)
- [Exam scoring and score reports](https://learn.microsoft.com/credentials/certifications/exam-scoring-reports) (linked from the study guide)
- [Soft delete for blobs](https://learn.microsoft.com/azure/storage/blobs/soft-delete-blob-overview)
- [Soft delete for containers](https://learn.microsoft.com/azure/storage/blobs/soft-delete-container-overview)
- Course coverage matrix: `docs/SPEC.md` section 5.3

## Check yourself

1. **As of the April 17, 2026 study guide, is "Configure encryption at host for Azure virtual machines" an official VM bullet?**
2. **Does Microsoft still recommend the legacy Learn practice assessment as the primary prep experience?**
3. **What minimum score does the study guide state is required to pass?**
4. **How long does the certification page say you have to complete the AZ-104 assessment?**
5. **If you already deleted the A05 test tenant, should A17 Entra create/modify drills run in your personal production directory?**

<details>
<summary>Answers</summary>

1. Yes. The live study guide lists that bullet under Create and configure virtual machines as of April 17, 2026.
2. No. The study guide says legacy Learn assessments are no longer being updated and strongly recommends the new AI Skills Navigator experience.
3. 700 or greater (study guide useful-links / scoring text).
4. 100 minutes (certification page).
5. No. SPEC A17: without the test tenant, Entra review is Learn sandbox and `[EXPLAIN]` only—not create/modify in the personal directory.

</details>

## Takeaways

- Walk the April 17, 2026 study guide against SPEC 5.3; quote official bullets rather than paraphrasing from memory.
- Prefer the AI Skills Navigator practice assessment; treat `aka.ms/AZ104-LearnPA` as the still-hosted but no-longer-updated legacy path.
- Passing score 700, duration 100 minutes, renewal 12 months—confirm on the official pages before you book.
- Encryption at host is on the live outline; do not replace it with ADE when you revise.
- Blob and container soft delete appear on the live storage outline; treat them as a known A08 gap and read the Learn pages.
- A17 creates no new billable resources; Entra mutations stay in the A05 test tenant or become sandbox/`[EXPLAIN]` only.

## Exercises

Exercises in this unit:

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-practice-assessment | PORTAL | M | Run the current practice assessment; record domain misses |
| 2 | e02-coverage-matrix-walkthrough | EXPLAIN | M | Walk the study guide against SPEC 5.3 |
| 3 | e03-predict-exam-scenarios | PREDICT | S | Predict outcomes for exam-shaped scenarios |
| 4 | e04-entra-and-portal-review | PORTAL, CLI | M | Entra + portal gap review (A05 test tenant or sandbox/`EXPLAIN` only) |

## Drills

A17 has no drills.

# First-time NBA fan study

## First exposure • November 4, 2026

After all five technical reviewers approved the pick-reference model, five new AI personas representing basic NBA fans tested the local portfolio draft independently. They had no project history and received only the page URL, a fan background, and neutral tasks. Each chose a pick, explained its expected result and real-player comparison, independently chose a draftee to find without their pick, explained a metric, and tried to return to the initial comparison. They gave a satisfaction verdict in their own words. No walkthrough, names, examples or score threshold were supplied.

**Verified build:** portfolio `e90ef18`, port 4346, served HTML SHA-256 `cdcb6be813904508817e802ee5d7bc84fbbe5206c28f38227e8ae51f687bab6d`, manifest SHA-256 `4994d8de6834930beed9ca1e1530069586c509bf404bd8da29e838a8decfd030`. The manifest identified the technically approved analytic export `1c410d4433f3df0d2e999a4fa5bc153ebf165d377e20d3ffe3f12c53a42a47e2`.

| First-time fan | Self-selected pick and expected result | Independently sought draftee and metric explanation | Returning, friction and verdict |
| --- | --- | --- | --- |
| Hometown-team follower · 1280 × 720 | Pick 3: 10.90 estimated wins above replacement over four seasons. Trey Murphy III produced 10.93 and was actually picked 17th. The fan ruled out a guarantee of the same career or style. | Typed **Marcus Smart** without a pick, opened his record and found 2014, pick 6, 15.03 four-season WAR. Explained the 10.90 target as roughly 11 wins over a replacement player across all four seasons. | Back twice restored 3/Murphy. After the first Back the selected record was Jaylen Brown but the confirmation still said “Opened Marcus Smart, 2014 draft, pick 6.” **Satisfied overall.** |
| Playoff viewer · 1280 × 720 | Pick 3, chosen with Tatum in mind. Correctly distinguished the 10.90 target from Murphy's 10.93 and ruled out a prediction about playoff performance. | Tried **Siakam**, received a full-name prompt, then opened **Pascal Siakam**, pick 27, 2016. Interpreted 31.9 MPG as nearly 32 minutes per game across his 80 appearances in 2018–19. | Back restored 3; Overview restored Murphy. The full-name requirement was the only point where the fan reported getting stuck. **Satisfied.** |
| Highlights viewer · emulated phone 390 × 844 | Pick 7: 7.97 estimated WAR and 5,749 minutes. Jodie Meeks, drafted 41st, recorded 7.89 in 6,088 minutes. The fan explained the comparison as similar early production rather than a style or career forecast. | Tried **Giannis**, then typed **Giannis Antetokounmpo**, reaching the 2013 pick 15 record. Explained 28.05 WAR as about 28 estimated wins above replacement across four seasons combined. | Overview retained pick 15 and displayed Miles Plumlee. Manually reselected 7 to restore Meeks. **Satisfied overall.** |
| Occasional family viewer · 1280 × 720 | Pick 7: about eight wins above replacement across four years. The draft-slot label explained how Meeks could represent 7 despite being picked 41st. The fan ruled out an exact result or play-style prediction. | Submitted **Lillard**, then **Damian Lillard** at the prompt, finding pick 6 in 2012. Explained his rookie 38.6 MPG as an average across the 82 games he played. | Overview retained 6; one next-pick action restored 7/Meeks. **Satisfied overall.** |
| College-to-NBA follower · 1280 × 720 | Pick 15: target 5.34 WAR and 4,115 minutes; Miles Plumlee, actually picked 26th, supplied 5.32 and 4,083. The fan explicitly rejected a guarantee of future totals or style. | Typed **Kemba Walker**, opened his 2011 pick 9 record, and read 27.2 MPG as minutes per game over 66 rookie appearances. | Back twice restored 15/Plumlee. **Satisfied.** |

**Result.** All five operated the integrated site, chose their own pick and separately found a draftee without entering his slot. All five explained the production illustration without treating the comparable as a forecast. All returned to their original comparison and reported satisfaction. Three needed to retry with the full name. One saw stale search confirmation on browser Back. Two returned via Overview and then reselected their prior slot. These are first-exposure observations from simulated fan personas, not evidence from recruited human participants.

**Follow-up requested.** Accept unique partial search terms and offer a choice when several names match. Clear or update the search confirmation when browser history restores a different record. Preserve the first-exposure outcomes above and record any retest against its own frozen revision.

## Focused follow-up • November 4, 2026

The four fans who had reported search or history friction retried their original tasks on private portfolio revision `ea41a601c148c527a93554b1a9fbec4214081d81` at port 4347. This was a returning-reader retest. The five original first-impression verdicts above are unchanged. Served HTML matched its manifest: SHA-256 `b7d65c476ffda41de7aeb37b9d9c3dbaa88dfb8833b0d3566fdb035828bef7f6`; manifest SHA-256 `b713e9250a512dbc80e15ed472c27921645baded6f9e34546e9928e11b6cf93a`. The manifest still identifies approved analytical export `1c410d4433f3df0d2e999a4fa5bc153ebf165d377e20d3ffe3f12c53a42a47e2`.

| Returning fan | Observed result on the revised page |
| --- | --- |
| Hometown-team follower | Opened Marcus Smart from pick 3. One Back restored Jaylen Brown at pick 3 and cleared the old “Opened Marcus Smart” confirmation. The search box retained the typed query as input. A second Back restored Trey Murphy III and 10.93 four-season WAR. |
| Playoff viewer | Submitted **Siakam** once. The page opened Pascal Siakam (2016, pick 27) without a first name or suggestion choice. Back restored Jaylen Brown at pick 3; Overview restored Murphy. |
| Highlights viewer | Retried **Giannis** at a verified 390 × 844 lookup viewport. One submission opened Giannis Antetokounmpo (2013, pick 15) at 28.05 WAR. Two browser Back actions restored first the pick-7 player view and then Jodie Meeks and the 7.97 fitted WAR target. |
| Occasional family viewer | Submitted **Lillard** once and opened Damian Lillard (2012, pick 6, 30.85 WAR). Back restored the pick-7 Players view; Overview restored Meeks and the 7.97 target. |

The coordinator separately submitted **Brown** in a fresh rendered tab. The page presented 11 distinct year-and-pick-labeled choices and left the choice unselected. All three reported partial-name retries and the stale history confirmation are resolved. No new score or satisfaction vote was requested or substituted for the cold study. The focused follow-up is complete.


## Pick-first revision

On November 22, 2026, five fresh NBA-fan agents independently entered through
the homepage or Projects listing and used the rendered local draft. They received
no model explanation or walkthrough. All five reported satisfaction.

| Visit | What the reader found |
|---|---|
| Desktop, player search | Followed Jokić’s No. 41 record and found Giannis at No. 15 by first name. |
| 390 × 844 phone viewport | Read the model estimate, opened Jokić, switched to No. 7, and selected Stephen Curry. Wanted the estimate beside the player result. |
| Desktop, term and salary lookup | Opened the wins-above-replacement definition, switched to No. 42 and recognized that salary eligibility gives no negotiated trade price. |
| Laptop, portfolio entry | Compared Jokić’s 26.09 wins above replacement with the 1.86 estimate. Paused over why Saben Lee went 38th. |
| Desktop, second-round search | Compared Jokić with the pick estimate and found Draymond Green at No. 35 using only his first name. |

The revised opening identifies a cross-pick comparison before introducing the
player. Player records display the modeled pick benchmark beside the observed
total. The optional impact breakdown explains LEBRON in points per 100
possessions relative to league average. Jokić’s calculation is available on demand.

Two returning reviewers retried their original points of friction. The phone
reader could compare 26.09 with 1.86 on the same screen. The desktop reader
correctly explained both Saben Lee’s role and the units of Jokić’s 4.06 rating.
These are simulated visits. Human click-through and retention remain unmeasured.

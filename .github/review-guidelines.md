# Review guidelines for bsky-stats

These are the maintainers' notes for reviewing a pull request here. bsky-stats
is a small app in Bynk: a cron handler reads one Bluesky account's posts every
15 minutes, keeps their counts in D1, and a public dashboard shows them. The
org canary re-runs its checks on every new Bynk release. So a change is judged
as a working app, as an example of small, readable Bynk, and as a test that
should keep catching regressions.

Skip what CI already enforces: `bynk fmt --check`, `bynk check`, `bynk test`,
the end-to-end scenarios and the deploy's dry run, all at the pinned
`BYNK_VERSION`.

## What matters most

- **The history can't be collected again.** Bluesky gives only the counts of
  now, so a snapshot that is lost or wrong stays so. Flag a change that could
  delete, overwrite or misdate snapshots, or that stores counts from a feed it
  couldn't read.
- **A snapshot only when a count changes.** Running the collector twice must
  add nothing the second time.
- **The collector says when it fails.** A refused request, an unexpected
  answer or a failed write ends the job with an `Err` that says which, and
  stores nothing by halves.
- **Post text is a stranger's.** It is shown through typed HTML, which escapes
  it, and it reaches SQL only as a bound parameter. The pages keep their
  content security policy.
- **The dashboard is public.** Anyone with its URL can read it, so it shows
  only what is public on Bluesky, and has no route that changes anything.
- **Idiomatic Bynk.** `Result` rather than sentinel values, capabilities named
  in `given`, `match` where it reads better. Flag a workaround a reader might
  copy. A real limit of the language belongs in the README's "Limits".

## The database and deploy

- A merge to `main` deploys. A migration is a new file, works on the database
  as it is, and keeps its history. A merged migration is never edited.
- `BYNK_VERSION` is moved by the canary's pull request, and `bynk.deploy.lock`
  by the deploy's. A hand edit to either needs a reason.

## Tests

- A change of behaviour comes with a test in `tests/`, with Bluesky stubbed, so
  that no test depends on it being up. A change to a page or a route also has a
  check in `e2e/scenarios.sh`.
- A test that is loosened, skipped or made to pass regardless can hide a
  regression in Bynk itself, so it needs a reason in the pull request.

## Documentation and style

- The README describes how it works, the layout and the limits. A change to any
  of these updates it in the same pull request.
- British English throughout, in plain sentences. Comments explain why.

## Severity here

- **Blocking:** snapshots lost, overwritten or stored wrongly, unescaped post
  text, a value spliced into SQL, a secret exposed, or a test weakened without
  a reason.
- **Should fix:** a missing test, a failure that isn't reported, or a README out
  of step with the code.
- **Nit:** wording, naming and small style points. Keep these few.

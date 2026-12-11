# bsky-stats

Tracks how the posts of one Bluesky account gather likes, reposts, replies and
quotes over time, and shows them on a small dashboard. Written in
[Bynk](https://bynk-lang.org), running on Cloudflare Workers.

## How it works

- Every 15 minutes a cron handler reads the account's posts and self-threads
  from Bluesky's public API. No login is needed. Reposts are left out.
- Counts are kept in D1. A snapshot is added only when a count changes.
- `GET /` lists the posts with their current counts and the likes gained in the
  last 24 hours.
- `GET /post/:id` shows one post's history.

The dashboard has no authentication: anyone with its URL can read it.

## Which account

Set `BSKY_HANDLE` under `[vars]` in [`bynk.toml`](bynk.toml). The database is
not cleared when the handle changes, so the old account's posts stay listed.

## Run it

```sh
bynk test .
bynk dev -- --test-scheduled
curl 'http://localhost:8787/__scheduled?cron=*%2F15+*+*+*+*'   # collect now
```

Then open <http://localhost:8787>.

## Layout

| Path | What it holds |
|---|---|
| `src/bsky.bynk` | the context: the collector, the database and the pages' routes |
| `src/feed.bynk` | the parts of Bluesky's feed the app reads |
| `src/views.bynk` | the HTML |
| `migrations/bsky-stats/` | the database schema |
| `e2e/scenarios.sh` | checks against the served app |

## Limits

- Each run reads at most 100 feed items. Older posts keep their last counts.
- For a post first seen less than a day ago, "24h" counts likes since then.
- Typed HTML is experimental in Bynk, and takes no values inside `<svg>`, so
  history is shown as a table with bars.

## Deploy

[`deploy.yml`](.github/workflows/deploy.yml) does a dry run on every pull
request and deploys on every push to `main`. It needs `CLOUDFLARE_API_TOKEN`
and `CLOUDFLARE_ACCOUNT_ID`; the token must be able to edit Workers and D1.
The first deploy creates the database and opens a pull request committing
`bynk.deploy.lock`. Merge it.

## License

Licensed under either of [MIT](LICENSE-MIT) or [Apache-2.0](LICENSE-APACHE) at
your option.

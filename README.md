# vercel-uptime-monitor

Free uptime monitoring for key Vercel apps. No servers, no third-party service.

## How it works
- A GitHub Actions cron runs every 10 minutes (`.github/workflows/uptime.yml`).
- It checks each URL in [`targets.txt`](targets.txt). An app is **down** only if it returns no response (`000`) or a `5xx`; redirects, `401`, and `404` count as up. Each app is retried twice to avoid false alarms.
- When an app is down, it opens a GitHub issue that **@mentions you**, so GitHub emails you. The issue auto-closes when the app recovers.

## Cost
$0. Public repo → unlimited GitHub Actions minutes. The only secret used is the
built-in `GITHUB_TOKEN`.

## Add / remove an app
Edit [`targets.txt`](targets.txt) (`name | url`, one per line) and push. Nothing else to change.

## Notes
- GitHub auto-disables scheduled workflows after **60 days** with no repo activity.
  Any push (or a manual run from the Actions tab) resets that clock.
- Email delivery relies on GitHub mention notifications being enabled for your
  account (on by default).

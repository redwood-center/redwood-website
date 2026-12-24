# Redwood server

One small DigitalOcean server runs the website's two background jobs:

- **The Slack bot** (`bot/`, see `bot/README.md`), always on, as the systemd service `redwood-bot`.
- **The monthly paper update** (`scripts/papers/update.sh`), on the 1st of each month at 9am Pacific, as the systemd
  timer `redwood-papers.timer`. It fetches everyone's papers, embeds new ones, rebuilds the papers data, checks the site
  still builds, then commits to `main` and pushes, which redeploys the site. It doesn't push if the number of papers on
  the Papers page drops by more than 10%.

The code is a clone of this repo. The secrets are only on the server, never in the repo.

| | |
|---|---|
| Server | droplet `redwood-website-server`, DigitalOcean region SFO2, 1 CPU / 2 GB / 50 GB, Ubuntu 24.04, $12/month |
| Address | `178.128.15.203` |
| Login | `ssh redwood@178.128.15.203` (your own SSH key; see below), or in a browser: log into DigitalOcean with the shared Redwood admin account, open the droplet, **Access → Launch Droplet Console** |
| Code | `~/redwood-website` (a clone of this repo) |
| Secrets | `~/redwood-website/bot/.env` (Slack, GitHub, Anthropic, Cloudflare; see `bot/README.md`) and `~/redwood-website/papers-db/.s2-key` (Semantic Scholar API key). Both mode 600, never committed. |
| Python | `~/papers-venv` (torch, transformers, adapters for SPECTER2; requests, bs4, numpy) |
| Logs | bot: `~/redwood-website/bot/state/bot.log`; paper update: `journalctl -u redwood-papers` |

## Common tasks

```sh
# Bot: is it running? what's it doing?
systemctl status redwood-bot
tail -f ~/redwood-website/bot/state/bot.log

# Bot: pick up new code from main. A restart drops a request that's mid-build back to discussion, so check the
# log for a quiet moment first.
cd ~/redwood-website && git pull && (cd bot && npm ci) && sudo systemctl restart redwood-bot

# Paper update: when is the next run, how did the last one go, run it now
systemctl list-timers redwood-papers.timer
journalctl -u redwood-papers -n 50
sudo systemctl start redwood-papers                          # the real thing: commits and pushes
~/redwood-website/scripts/papers/update.sh --dry-run         # everything but the commit and push

# Give someone SSH access: add their public key (one line, from their ~/.ssh/id_ed25519.pub) to the list.
# To remove someone, delete their line.
nano ~/.ssh/authorized_keys
```

The `redwood` user can use `sudo` without a password. Ubuntu installs security updates by itself.

## Rebuilding the server from scratch

1. In DigitalOcean, create a droplet: Ubuntu 24.04, Basic / Regular, 1 CPU / 2 GB, with your SSH key.
2. From a clone of this repo: `scp server/* root@<ip>: && ssh root@<ip> bash setup.sh`. It makes the `redwood`
   user, firewall (SSH only), swap, Node, the Python environment, the repo clone, and installs the bot service and the
   paper timer. It's safe to re-run.
3. Copy the secrets over from the old server: `bot/.env` and `papers-db/.s2-key`, mode 600, owned by `redwood`. If
   the old server is gone, make new ones (`bot/README.md` says what each one is; the Semantic Scholar key is optional).
4. Optional: copy `papers-db/cache/` from the old server (API responses; without it the first paper update is slower).
5. Stop the bot on the old server (only one copy may run: Slack splits events between them), then
   `sudo systemctl start redwood-bot` on the new one.

## History

Until December 2026 the bot ran on node-006 (`host@64.71.162.76`, now stopped and disabled there) and the paper
update was run by hand from Jamie Simon's laptop, with SPECTER2 on node-003.

## To do

- **Replace the payment card.** The DigitalOcean account is paid for by a one-time prepayment (December 2026,
  enough for about two years), but its only card on file is Jamie Simon's personal card. Add a Redwood card under
  **Billing → Payment Methods**, make it the primary method, then delete Jamie's card. (DigitalOcean won't delete
  the primary card, so the new one has to become primary first.)
- **Top up the prepaid balance before it runs out**, around late 2028. Check the balance on the Billing page.
  DigitalOcean emails the account and eventually shuts the server down when the balance reaches zero.
- **Replace the bot's GitHub token** (`GITHUB_TOKEN` in `bot/.env`). It's a fine-grained token on Jamie Simon's
  personal GitHub account, so pull requests the bot opens show as Jamie's, and it stops working if that account loses
  access to the repo. Better: a GitHub account for the bot (or a GitHub App) with write access to this repo only.
- **Replace the Anthropic API key** (`ANTHROPIC_API_KEY` in `bot/.env`) with one from a Redwood-owned Anthropic
  Console account with a monthly spend limit.
- **Give the paper scraper a lab contact email**: put it in `papers-db/.mailto` on the server (one line). Crossref
  and OpenAlex ask for one; without it the scraper uses a placeholder address.

After changing `bot/.env`, restart the bot: `sudo systemctl restart redwood-bot`.

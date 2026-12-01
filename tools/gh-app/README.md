# GitHub App `hpml-agents-ci`: agents' gh calls with their own API limit

**Why:** on 12/01 a `gh run watch` at its default 3 s interval used up the owner's 5,000/hr GitHub API limit. For an hour every agent's `gh` call failed. The CI runs themselves kept going.

The app is `hpml-agents-ci` (id 6014727). It is installed on RunDirectory, hp_ml_core and hp_boot_chains, with actions, contents and workflows write. Its API limit is separate from the owner's account.

## Set up a machine (no files are copied between machines)
1. **Owner:** on this machine's browser, open https://github.com/settings/apps/hpml-agents-ci, go to **Credentials** (left menu), then **Key pairs**, and generate a new key (NOT a client secret). A `.pem` file downloads.
   Each machine gets its own key. A lost machine's key can be deleted on that page.
2. Move the downloaded file to `~/.config/hpml-gh-app/app.pem` and run `chmod 600` on it. **Never commit it.**
3. Copy `gh-app-token.sh` from this folder. Before any `gh` or `git` call, run
   `export GH_TOKEN=$(bash tools/gh-app/gh-app-token.sh)`.
   The token lasts 1 hour. The script caches it and renews it at 50 min, so re-run the export in each new shell and in long jobs.
   For git over https, use `https://x-access-token:$GH_TOKEN@github.com/rahulprospera/<repo>.git`.

## Rules for every agent
- Use `gh run watch <id> -i 300`, never the default interval.
- Check at most once every 5 min. No tight loops of `gh run view` or `gh run list`.
- All machines share this app's pool of 5,000 calls an hour, so a fast poller anywhere starves everyone.
- Commits made with this token show as `hpml-agents-ci[bot]`.

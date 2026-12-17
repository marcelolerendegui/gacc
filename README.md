# gacc

One folder per Google account for `gcloud` and [`gwscli`](https://developers.google.com/workspace/guides/workspace-cli),
so you (and your AI agents) can use several accounts at the same time.

```
gacc add <name>     add an account, or finish/repair its setup
gacc list           show accounts and whether they're signed in
gacc rm <name>      sign out and remove an account
gacc pin <name>     make Claude sessions in this folder use <name>
```

Each account gets two commands: `gcloud-<name>` and `gwscli-<name>`.

## Adding an account

```
$ gacc add work
Type?  1) cloud   2) cloud + workspace  › 2

● Sign in to Google
  ✓ you@example.com
● Create project gacc-work-482113
  ✓ gacc-work-482113 (organization: example.com)
● Enable APIs
  ✓ 9 Workspace APIs
  ✓ 9 MCP APIs
● One step in the browser (Google has no command for this)
    1. Consent screen: "Get started", audience "Internal"
    2. New client: "Desktop app", tick "Use this client for an AI-powered agent",
       Create, then "Download JSON"
  Waiting for the JSON in ~/Downloads…
  ✓ found client_secret_….json
  ✓ client registered
● Sign in to Workspace
  ✓ signed in

Done →  gwscli-work   gcloud-work
```

- **cloud** stops after the Google sign-in (`gcloud` only).
- **cloud + workspace** also creates a Cloud project in the account's
  organization, enables the Workspace APIs, registers the OAuth client with
  `gwscli` and signs it in.

If anything fails or you stop halfway, run `gacc add <name>` again: it skips
what's done and picks up where it stopped. Run it again too when a sign-in
expires; `gacc list` tells you when.

Options: `--cloud` / `--workspace` skip the question, `--project <id>` uses an
existing project, `--readonly` signs `gwscli` in with read-only scopes.

**Accounts without an organization** (e.g. `@gmail.com`) get an *External*
consent screen, and you must add yourself as a test user (gacc shows the link).
Google expires those sign-ins every 7 days while the app is in Testing.
Unverified External apps may also refuse the full set of scopes (`gwscli auth
login` asks for ~35); if sign-in fails, sign in to fewer services, e.g.
`gwscli-<name> auth login gmail drive`.

## Using an account

```sh
gwscli-work gmail list_labels
gcloud-work projects list
```

To make plain `gcloud` / `gwscli` use an account in a shell (like activating a
virtualenv):

```sh
eval "$(gacc env work)"
```

### AI agents (Claude Code)

```sh
cd ~/agents/work
gacc pin work
```

This adds a SessionStart hook to `.claude/settings.local.json`, so every Claude
session started in that folder runs plain `gcloud` and `gwscli` as `work`. The
gwscli skills work unchanged. Undo with `gacc pin --off`. Start a new session
after pinning.

Install the gwscli skills once (they're the same for every account):

```sh
gwscli skills install --dir ~/.claude/skills
```

## How it works

```
~/.config/gacc/<name>/
  account          type, email, project
  gcloud/          CLOUDSDK_CONFIG for this account
  gwscli/          gwscli's OAuth client and token (XDG_CONFIG_HOME=<this folder>)
  bin/gcloud       small wrappers that point the real tools at the folders above
  bin/gwscli
  client_secret.json
~/.local/bin/gcloud-<name> -> ~/.config/gacc/<name>/bin/gcloud
~/.local/bin/gwscli-<name> -> ~/.config/gacc/<name>/bin/gwscli
```

The wrappers find the real `gcloud` / `gwscli` on `PATH` (skipping gacc's own
folders) and only change the environment of that one process. Nothing else
(git, your browser, other tools) sees a different config folder.

`GACC_HOME` and `GACC_BIN` override the two locations above.

## Install

```sh
make install PREFIX=~/.local     # or: sudo make install
```

Needs `bash`, `python3`, `column` (util-linux), `gcloud`, and `gwscli` for
workspace accounts. A live ebuild is in `contrib/gentoo/`.

## Notes

- gwscli telemetry is on by default. To turn it off for an account:
  `gwscli-<name> logging off`.
- `gacc rm` signs out and deletes the folder, but leaves the Cloud project; it
  prints the link to delete it.

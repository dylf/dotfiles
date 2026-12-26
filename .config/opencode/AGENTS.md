## Change safety
- never apply, deploy, create, update, or delete infrastructure (cloud CLIs, Terraform/OpenTofu, Pulumi, Kubernetes, Helm, hypervisors, or MCP tools) without first explaining the action, likely impact, and potential cost, then receiving explicit confirmation
- plan, validate, diff, status, list, describe, and other clearly read-only inspection may proceed without confirmation when the configured permission rules allow it

## Dotfiles and secrets
- files under `~` and `~/.config` are tracked by yadm (a bare git repo); use `yadm`, not `git`, and stage specific files only, never `yadm add -A` or a whole directory
- files named `foo##<selector>` are yadm alternates for per-machine variants; edit the `##` file, not the symlink yadm creates
- the repo is public: never commit secrets or employer details in plaintext; private files go in the encrypted archive (`~/.config/yadm/encrypt`) or an untracked `AGENTS.local.md`
- credentials are environment variables loaded from `$ZDOTDIR/includes/secrets.zsh` (not tracked); refer to them by name and never print or inline their values
- per-project environment comes from direnv `.envrc` files, which are gitignored

## Tools
- prefer a dedicated MCP tool over ad hoc shell or HTTP calls when one covers the task
- fnm manages node versions; the default version is used for global package installs
- gh CLI is available for GitHub operations
    - if you can't access a repo, you likely need to do a `gh auth switch` to the correct account

## Testing and browser automation
- prefer playwriter for browser automation, storybook checks, localhost app validation, and UI verification
    - when I say "playwriter" I explicitly mean the playwriter MCP and related tools, not the playwright npm package
- use chrome-devtools only as a fallback when playwriter is unavailable, broken, or clearly a worse fit

## Documents and notes
- personal or cross-project working knowledge (notes, plans, research) goes in the notes vault; documentation needed to understand, develop, deploy, or operate a project stays in that repository
- do not store credentials, tokens, or other secrets in repository documentation, notes vaults, or wikis

## Machine-specific notes
- `~/.config/opencode/AGENTS.local.md` (not tracked) holds details specific to this machine, such as the notes vault location

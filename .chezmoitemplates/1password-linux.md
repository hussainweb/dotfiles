## 1Password CLI (`op`)

When asked to read from 1Password, run `op` first — `~/.local/bin/op` automatically injects any active session cached in `$XDG_RUNTIME_DIR/chezmoi-op`. Only if `op` fails with a sign-in or expired-session error, ask the user to run `op-login` (or `op-login <account>`) in another shell/pane (or `Ctrl+Z` -> `op-login` -> `fg`) and retry once they confirm; never run `op signin` directly or ask them to exit/restart this session.

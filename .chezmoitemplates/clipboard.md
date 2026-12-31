## Clipboard

When copying text to the clipboard, emit an OSC 52 escape sequence and write it to the user's outer terminal PTY, never to stdout. The agent's shell has its stdout captured — either with no controlling terminal (pipe-based runners) or inside its own subprocess PTY (PTY-based runners) — so writing to stdout or `/dev/tty` never reaches the user's terminal. Walk up from `$PPID` to the outermost ancestor holding a writable TTY and write there; this works locally, over SSH and inside Herdr:

```sh
p=$PPID; t=
while [ "${p:-0}" -gt 1 ]; do
  c=$(ps -o tty= -p "$p" 2>/dev/null | tr -d '[:space:]')
  if [ -n "$c" ] && [ -c "/dev/$c" ] && [ -w "/dev/$c" ]; then
    t=$c
  fi
  p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d '[:space:]')
done
printf '\033]52;c;%s\a' "$(printf '%s' "<text>" | base64 | tr -d '\r\n')" > "/dev/${t:?no terminal found}"
```

Tell the user the text was copied via a terminal escape sequence. If the snippet reports no terminal, or the user says the copy did not take effect, fall back to a platform tool (`pbcopy`, `wl-copy`, `xclip`).

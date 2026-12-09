> **Moved.** This guard is now `operand` in [appsec-gates](https://github.com/Unskilled0ne/appsec-gates), alongside the other application-security guards and an AST scanner. This repository is archived.

# operand

**User input kept as an operand with `--`, not parsed as an option — argument injection proven blocked both ways in CI.**

Even with `shell=False` (no shell-metacharacter risk), passing user input straight
into a command's argument list is unsafe: a value starting with `-` is parsed as
an **option**. A user-supplied "filename" of `--force` flips a flag; `--output=
/etc/passwd` redirects output; `-rf` becomes flags — argument injection. The POSIX
fix is the `--` **end-of-options** separator: everything after it is a positional
operand, whatever it looks like. `operand` shows the injection against Python's
real `argparse` engine, then shows `--` closing it — on every push.

```
build_argv_unsafe("--force")             → parse → force=True,  target=None            → FLAG INJECTED (the risk)
build_argv_unsafe("--output=/etc/passwd") → parse → output="/etc/passwd"                → OPTION INJECTED (the risk)
build_argv_safe(  "--force")             → parse → force=False, target="--force"       → OPERAND (safe)
build_argv_safe(  "--output=/etc/passwd") → parse → output=None, target="--output=…"    → OPERAND (safe)
build_argv_safe(  "report.txt")          → parse → target="report.txt"                 → OK
```

## How it works

[`operand.py`](operand.py):

- **`build_argv_safe(user_value)`** — returns `["--", user_value]`. POSIX
  getopt-style parsers (and argparse) stop option processing at `--`, so the value
  is always a positional operand. Run the resulting argv with `shell=False`.
- **`build_argv_unsafe`** — places the value directly, included only to
  demonstrate the injection.

The test parses both with `argparse` (flags `--force`, `--output`, positional
`target`) — a real option parser — and shows the flag/option being toggled
without `--`, and inert with it.

## Run it

Requires Docker.

```bash
bash tests/run_arginject.sh
```

Expected tail:

```
 operand argument injection: 7 passed, 0 failed
```

## Layout

```
operand.py            build_argv_safe ('--' separator) + build_argv_unsafe (the demo)
tests/test_operand.py the two-way proof (user value toggles a flag/option, then inert after '--')
tests/run_arginject.sh runs it in a pinned Python image; argparse is the real parser
.github/workflows/    CI: the argument-injection proof + shellcheck
```

## Limits (what this does and does not prove)

- **`--` helps only for tools that honor it.** Most GNU/POSIX tools do, but some
  (and many custom CLIs) don't implement end-of-options. For those, validate the
  value against an allowlist or ensure it can't begin with `-` (e.g. prefix
  `./` for paths).
- **This is about options, not the shell.** Always use `shell=False` with an argv
  list; `--` doesn't protect a value you splice into a shell string (see the
  companion `cleave` command-injection repo).
- **Put each value in its own argv slot.** Don't build one string of
  space-joined arguments; pass a list so a value with spaces stays one argument.
- **`build_argv_unsafe` is a teaching device** that must never ship.

## License

MIT — see [LICENSE](LICENSE).

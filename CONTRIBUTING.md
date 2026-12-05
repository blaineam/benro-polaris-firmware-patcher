# Contributing to benro-polaris-firmware-patcher

Thanks for being here. benro-polaris-firmware-patcher is a tool that patches a Benro Polaris firmware image that you supply: it rebuilds libgphoto2 from upstream source, applies a few careful edits, and repackages a flashable image. It also has optional on-device astro features. It ships no firmware.

Small fixes, bug reports, and good questions are all welcome. You do not need to
ask permission to fix a typo or a clear bug.

## Before you start

- For anything bigger than a small fix (a new feature, a behavior change, a big
  refactor), please **open an issue first** so we can agree on the shape before
  you spend your time.
- Look through existing issues and pull requests in case someone is already on it.
- Be kind. This project follows the [Code of Conduct](CODE_OF_CONDUCT.md).
- Found a security problem? Please do not open a public issue. Follow
  [SECURITY.md](SECURITY.md) instead.

## Building and testing

You need Docker (Docker Desktop on macOS and Windows, or docker on Linux); the launchers do the rest inside a container. You also need your own stock `FwPkt`, which this repo does not and will not contain.

```bash
./patch-polaris.sh --fwpkt /path/to/FwPkt --selftest
```

On Windows use `patch-polaris.ps1 -FwPkt C:\path\to\FwPkt -SelfTest`. `--selftest` loads the rebuilt driver under qemu to check it registers; it cannot test real USB capture. The astro stack is built separately with `./build-astro.sh`. There is also an Alpaca conformance check, `python3 tests/alpaca_conformance.py http://<polaris-address>:8090`, for use against a real device. Flashing can brick hardware, so please say exactly what you tested on and what you did not, and keep changes reversible.

## Code style

Shell scripts use `set -euo pipefail` and quote their variables; Python stays plain and readable. Patchers should refuse to proceed when they cannot find the exact bytes or patterns they expect. Keep PowerShell and shell launchers in step with each other, and update the docs in `docs/` and `CHANGELOG.md` when behavior changes. Never add firmware images, decompiled code or libgphoto2 binaries to the repo; see `NOTICE` for how licenses are split.

## Sending a pull request

1. Fork the repository and make a branch from `main`.
2. Keep the change focused. One idea per pull request is much easier to review.
3. Run the checks above and say in the description what you ran.
4. Describe what changed and why, and link the issue if there is one.

I read every pull request. I may ask for changes, and I may sometimes say no to
something that is good but does not fit; I will always tell you why.

## License of your contributions

benro-polaris-firmware-patcher is released under the MIT License in [LICENSE](LICENSE); [NOTICE](NOTICE) explains how that sits alongside the separately licensed libgphoto2 it builds from upstream. By opening a pull request you
agree that your contribution is licensed under those same terms. There is no CLA
and no sign-off requirement.

## Reporting bugs

Open an issue and include:

- what you expected, and what happened instead
- the smallest steps that reproduce it
- version or commit, and your OS
- your camera model, and the Polaris firmware version
- the exact command you ran and its full output
- never attach your firmware image or Wi-Fi details

Thank you for helping make benro-polaris-firmware-patcher better.

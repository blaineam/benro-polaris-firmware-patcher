# Security Audit

- **Last audit:** 2026-12-09 (AI-assisted, Claude, iterative loop)
- **Audited commit:** 4bcb3780256f12b5161c894a3f7179586b90b9dc
- **Result:** owner action pending
- **Method:** see AUDIT-PROMPT.md template (checklist + fix-until-clean loop)

Secrets history (gitleaks, 136 commits): 73 hits, all false positives in vendored upstream source (nl80211, wpa_supplicant), none in project files; no firmware blobs or keys found. Private LAN addresses in docs are the camera's own AP defaults.

## Findings fixed
| # | Severity | Area | Summary | Fix commit |
|---|----------|------|---------|------------|
| 1 | Medium | CSRF | polaris-httpd answers every request with Access-Control-Allow-Origin: * and has no login, so any web page open on a phone joined to the camera network could POST to it (save Wi-Fi credentials, slew the mount); POST/PUT/other writes carrying a foreign or null Origin are now refused with 403. Non-browser clients (NINA, SkySafari, curl) and the device's own page are unaffected (tests/test_origin_guard.sh builds and probes the daemon natively) | 8da3068 |

## Accepted risks (do not re-raise)
- The web UI, Alpaca, LX200 and INDI ports are unauthenticated and bind all interfaces: the device is a camera head on its own access point, and the project documents this. SSH key install and stock root-password behaviour are documented and use validated authorized_keys lines.
- Cross-origin GETs remain readable (Access-Control-Allow-Origin: *) so browser Alpaca clients can read status. Existing command-injection guards (SSID character filter, path realpath checks, numeric-only %f arguments) were reviewed and hold.
- polaris-httpd runs shell via system() with only numeric, validated or config-sourced arguments; no request-controlled string reaches a shell.

## Owner action required
- Build scripts (container/astro/build_wifi.sh, build_solver.sh, fetch-indexes.sh) download libnl, wpa_supplicant, iw, astrometry.net and index files over https at pinned versions but do not verify a checksum, and the results are built into firmware flashed to a device. Pin a SHA-256 per tarball and index file and verify before extracting (I did not download the files to compute them).
- Full-history note: commit 26a75006 once committed vendored upstream sources under .cache-wifi/ (73 gitleaks false positives, GPL upstream code, no secrets). History not rewritten per the rules.
- No GitHub Actions: tests/*.sh and the new origin-guard test are not run in CI.

## History
| Date | Commit | Passes | Result |
|------|--------|--------|--------|
| 2026-12-09 | 4bcb378 | 2 | owner action pending |

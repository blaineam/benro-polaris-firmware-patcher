# Security Policy

Thank you for taking the time to look after benro-polaris-firmware-patcher. If you think you have found a
security problem, I want to hear about it, and I will take it seriously.

## How to report

Please report privately, not in a public issue, discussion, or pull request.

1. Open this repository's **Security** tab.
2. Choose **Report a vulnerability**.
3. Tell me what you found, how to reproduce it, and what you think the impact is.

That opens a private conversation between you and me on GitHub. Nobody else can
see it until we decide to publish a fix and an advisory together.

## What is in scope

This tool patches a Benro Polaris firmware image that you supply, rebuilds libgphoto2 from upstream source, and can optionally add on-device astro features (a web UI and control endpoints). It ships no firmware. The sensitive parts are:

- the patching and repacking scripts, where a bug could produce a bad or unsafe firmware image (and the checks that are meant to refuse a mismatched one)
- the build container and anything it downloads, and whether downloads are verified
- the on-device pieces that listen on the network (the web UI, Alpaca and similar endpoints), their authentication, and what they expose on a home network
- Wi-Fi and credential handling in the join-your-home-network feature
- the optional SSH hook and anything that widens access to the device

Please keep real firmware images and personal Wi-Fi details out of your report.

If you are not sure whether something counts, report it anyway. I would rather
read one report too many than miss one.

## What to expect

- An acknowledgement within a few days.
- A straight answer on whether I can reproduce it and how serious I think it is.
- A fix or a clear plan, and a heads-up before anything is published.
- Credit in the release notes and advisory if you would like it. Just say how you
  want to be named, or that you would rather stay anonymous.

Please give me a reasonable chance to ship a fix before you share details
publicly.

## Supported versions

Security fixes go into the **latest release**. If you are on an older one, the
fix is to update.

Thank you for helping keep this project and the people who use it safe.

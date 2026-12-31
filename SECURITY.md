# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in katachi, please report it
responsibly through **GitHub Security Advisories**:

1. Go to the [Security tab](../../security/advisories) of this repository.
2. Click **"Report a vulnerability"**.
3. Fill in the details and submit.

**Do not open a public issue for security vulnerabilities.**

## Response Timeline

| Action | Target |
|---|---|
| Acknowledgement | Within **48 hours** |
| Initial assessment | Within **5 business days** |
| Fix for critical severity | Within **14 days** |
| Fix for high severity | Within **30 days** |
| Fix for moderate/low severity | Next scheduled release |

## Scope

This policy covers the katachi library and its tools. Files from others are the main risk: `katachi check` and `katachi-view` read `.glb`
files and lists of steps that may be hostile. A list can only make a model, and reads no picture outside of the folder that it is run with. Both have [limits in size](docs/adr/0041-a-model-has-an-end.md), and still can take minutes and several GB: whoever runs them on strangers' files without anybody watching should stop them after a time. The last
[audit](docs/audit/2026-12-30-audit.md) says what was tried. A model's source is a program, so building someone else's model runs their
code; that is by design.
Vulnerabilities in dependencies should be reported to the respective upstream projects.

## Disclosure

We follow coordinated disclosure. Once a fix is released, we will publish a
security advisory crediting the reporter (unless anonymity is requested).

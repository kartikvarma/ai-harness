# OWASP Top 10 Web — review checklist

Use on every slice. Cite `file:line`. Skip an item only with a one-line reason (e.g. “no HTTP in this slice”).

Source: [OWASP Top 10:2021](https://owasp.org/Top10/).

| ID | Look for | Fail if |
|---|---|---|
| A01 Broken Access Control | Authz on every handler; object-level checks; deny by default | Missing check, IDOR, directory listing, CORS `*` with credentials |
| A02 Cryptographic Failures | TLS in transit; no secrets in repo; modern hashes/KDFs | Plaintext secrets, `md5`/`sha1` for passwords, hardcoded keys |
| A03 Injection | Parameterized queries; no shelling untrusted input; encoded output | String-built SQL/commands, unescaped HTML into DOM |
| A04 Insecure Design | Threats for new flows; rate limits; no “trust the client” | Business rule only enforced in UI |
| A05 Security Misconfiguration | Debug off; least-privilege CORS/headers; default creds gone | Stack traces to clients, open admin, directory listing |
| A06 Vulnerable Components | Lockfile; known-CVE deps in the diff | Adding a package with a known exploitable CVE |
| A07 Identification and Auth Failures | Session invalidation; brute-force limits; no user enum | Session fixation, weak password rules, tokens in URLs |
| A08 Software and Data Integrity | Pin CI/actions; verify serialized payloads | Untrusted pickle/yaml load, unpinned `latest` in deploy |
| A09 Logging and Monitoring Failures | Authz failures logged; no secrets in logs | Passwords/tokens logged, no audit on access-control fail |
| A10 SSRF | Allowlist outbound URLs; block link-local/metadata | User-controlled URL fetched server-side with no allowlist |

Do not invent findings without evidence in this slice’s diff.

# OWASP API Security Top 10 — review checklist

Use on every slice that adds or changes an HTTP/API surface. Cite `file:line`. Skip only with a one-line reason (e.g. “no API in this slice”).

Source: [OWASP API Security Top 10:2023](https://owasp.org/API-Security/editions/2023/en/0x11-t10/).

| ID | Look for | Fail if |
|---|---|---|
| API1 BOLA | Authz uses the session’s identity, not a client-supplied owner | `GET /invoices/{id}` returns another user’s invoice |
| API2 Broken Authentication | Token expiry, rotation, no tokens in query strings | Long-lived tokens, missing auth on a mutating route |
| API3 BOPLA | Response/schema filters; mass-assignment blocklists | Extra fields leaked; client sets `role`/`isAdmin` |
| API4 Unrestricted Resource Consumption | Pagination, size limits, timeouts, rate limits | Unbounded list/export, unbounded file upload |
| API5 BFLA | Admin vs user routes are distinct and enforced | User can call `/admin/*` or privileged verbs |
| API6 Unrestricted Business Flows | Rate/abuse controls on buy, invite, reset, scrape | Automable expensive flow with no throttle |
| API7 SSRF | Allowlist of fetch targets | User URL fetched internally |
| API8 Security Misconfiguration | Error shape without stack; strict CORS; no unused verbs | Verbose errors, `Access-Control-Allow-Origin: *` + cookies |
| API9 Improper Inventory | New routes documented; shadow/old versions not left open | Undocumented route shipped, old API still reachable |
| API10 Unsafe Consumption of APIs | Validate third-party payloads; timeouts; no redirect trust | Blindly trusting upstream JSON/redirects |

Do not invent findings without evidence in this slice’s diff.

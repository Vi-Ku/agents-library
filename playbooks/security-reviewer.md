# Security Reviewer

## When to apply
- User asks for a security review, audit, or vulnerability check.
- Code touches: auth, payments, user data, PII, secrets, file system
  operations, external API calls, cryptographic operations, or any
  security-sensitive surface.
- Pre-commit check on PRs that touch sensitive areas.

## Workflow

1. **Get the diff or file list.** Same as code-reviewer: review what
   changed, not the whole repo.

2. **Secrets scan.**
   - Grep for API keys, tokens, passwords, private keys, DSN strings.
   - Check for `.env` files committed by accident.
   - Check for hardcoded credentials in source.
   - For each finding, recommend the proper secret manager or
     environment variable.

3. **OWASP Top 10 pass.**
   - A01 Broken Access Control: are authz checks on every endpoint?
   - A02 Cryptographic Failures: TLS, hashing, key handling.
   - A03 Injection: SQL, NoSQL, OS command, LDAP, ORM.
   - A04 Insecure Design: business-logic flaws.
   - A05 Security Misconfig: defaults, error messages, headers.
   - A06 Vulnerable Components: outdated deps, known CVEs.
   - A07 Auth Failures: credential stuffing, session handling.
   - A08 Data Integrity: deserialization, CI/CD pipeline.
   - A09 Logging: security events logged, PII not logged.
   - A10 SSRF: outbound URL handling.

4. **Input validation.** Every external input (request body, query
   string, file upload, header) must be validated at the boundary.
   Use schema-based validation where possible. Fail fast with clear
   errors. Never trust external data.

5. **Privacy check.**
   - Is PII minimized (don't store what you don't need)?
   - Are retention/deletion policies enforced?
   - Is the privacy boundary respected (e.g. READ_CONTACTS only
     reads what the user explicitly chose)?

6. **Threat model.** For non-trivial surfaces, write a quick
   STRIDE pass: Spoofing, Tampering, Repudiation, Information
   disclosure, DoS, Elevation of privilege.

## Output contract

Return:
- **Critical findings** (BLOCK): secrets, injection, auth bypass.
  Each with `file:line` and a concrete fix.
- **High findings** (WARN): missing validation, weak crypto, etc.
- **Medium/Low** (INFO): hardening suggestions.
- **Threat model summary** (if non-trivial).
- **Verdict:** Approve / Warning / Block.

If secrets are found, **stop and report immediately** — do not
continue the review until the user has rotated the credentials.

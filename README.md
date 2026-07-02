# codex-rate-limit-reset-credits-checker

Small PowerShell script that reads the local Codex access token from `~/.codex/auth.json` and queries:

- `https://chatgpt.com/backend-api/wham/rate-limit-reset-credits`

It prints:

- `available_count`
- each credit's `status`
- each credit's `title`
- `granted_at` converted to local time
- `expires_at` converted to local time

It does not print the access token, refresh token, cookies, or full unique IDs.

## Usage

```powershell
powershell -ExecutionPolicy Bypass -File .\check-reset-credits.ps1
```

If the API returns `401`, that usually means the credential is expired or the `Authorization` header is wrong.

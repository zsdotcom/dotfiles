# GitHub account and organization checklist

This guide is separate from the computer bootstrap. It does not log in to GitHub, change account settings, create tokens, or modify organizations.

## Personal account

- Set up two-factor authentication and keep account recovery options current.
- Review profile visibility and the email address used for commits.
- A public profile README is shown by a public repository whose name matches your username and whose root contains `README.md`.
- Review repository visibility and access before publishing any dotfiles. Never commit tokens, passwords, private keys, recovery codes, or machine-specific secrets.
- Review GitHub Actions, Codespaces, Packages, and other usage before enabling them on private repositories; included quotas are limited and extra usage may be billable.

## Each organization you own

- Review owners and members, access roles, repository visibility, outside collaborators, and installed GitHub Apps.
- Review organization authentication/security policies, Actions permissions, default repository permissions, and audit-log/security features available on the current plan.
- Keep organization-level policy decisions documented separately; they are not computer configuration.
- An organization can show a profile README from a public `.github` repository at `profile/README.md`. Member-only profile content uses a private `.github-private` repository. These repositories are separate from this dotfiles repository.
- Reusable community health files can be stored in an organization's `.github` repository. Review the current GitHub documentation for exact file names and behavior.

## Safe handling

- Do not place an organization token or SSH private key in this repository.
- Prefer short-lived, narrowly scoped credentials and review their access before use.
- If any credential is accidentally committed, revoke or rotate it immediately; deleting the text from a later commit does not invalidate it.
- Free plan allowances and product terms can change. Check current GitHub billing pages before enabling hosted automation or storage.

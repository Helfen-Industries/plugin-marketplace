# COSMO Source on GitHub

Use when a COSMO CONSULT app on the controlling path has no source in the workspace, for example a symbol-only dependency.

## Locate the repository

- The repository is `cosmoconsult/bc-solution-<app-slug>`. Build the slug from the app name in `app.json`: drop the leading `COSMO`, lower-case it, and replace spaces with hyphens. Example: `COSMO Advanced Manufacturing Pack` is `https://github.com/cosmoconsult/bc-solution-advanced-manufacturing-pack`.
- The repositories are private. If a read fails with not found or access denied, do not guess other names or owners. Record a retrieval gap with the URL tried.
- If the slug does not resolve, search once with `org:cosmoconsult bc-solution <app name words>`. Use a result only when its `app.json` has the same app `id` as the dependency.

## Find the source

- Source lives under `src/<App Name>/App`, tests under `src/<App Name>/Test`. Read the repository tree under `src/` first, then open only the object files for the controlling path.
- Confirm the repository matches the dependency: the `id` in `src/<App Name>/App/app.json` must equal the dependency's app `id`.

## Match the version

- Read the dependency version from the workspace `app.json` or the symbol package.
- Prefer the tag `v<major>.<minor>.<patch>` that matches it. If no such tag exists, use the default branch and state its `app.json` version.
- Label each fact with the app name, the ref (tag or branch), and the repository app version. When the ref version differs from the dependency version, say so and treat the finding as unconfirmed for the installed version.

## Rules

- Read only the object, procedure, or event publisher that decides the behavior. Do not walk the whole repository.
- Keep this evidence separate from workspace, dependency-metadata, and Microsoft evidence.
- Do not write to the repository, create branches, or open issues.

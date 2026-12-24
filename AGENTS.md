# fastapi-base

## Purpose
Shared base Docker image (Python 3.11 slim, tini, WeasyPrint deps, tesseract, libpq5, non-root `appuser`) for every Python app in the mz00mer portfolio.

## Run
```
docker build -t fastapi-base .
```

## Test
No test suite. Build the image and check it starts.
```
docker build -t fastapi-base .
```

## Deploy
Push to `main`. `.github/workflows/publish.yml` publishes the image to ghcr.io.

## Repo rules
- Tags follow `<python-version>-<release-yyyy.mm>`. Update the tag list in `publish.yml` when you change the `Dockerfile`.
- Apps pin a tag. Bumping a tag is a portfolio-wide change.

<!-- tech-stack:begin v2 -->
## Rules
- Never print or commit a real secret value.
- Open a PR. Never write to main.
- Follow `Tech-Stack/CORE-STACK.md` (tech-stack repo) for library choices.
- Query the graph before you grep.
- Mark a command you cannot verify as `UNVERIFIED: <command>`.
- When a second agent runs here: one writer per file.

## Knowledge
Read `README.md` and `refs/`. Do not copy their content into this file.

## Links
- https://github.com/mz00mer/tech-stack
- In that repo: `Tech-Stack/PORTFOLIO-MAP.md` (all repos), `Tech-Stack/HOUSE-RULES.md`, `Tech-Stack/CONTRIBUTING-AGENTS.md`

## Graphify
Graph exists in `graphify-out/`.
Use `graphify query` before grepping.
Rebuild: `graphify update .` (post-commit hook does this)
<!-- tech-stack:end -->

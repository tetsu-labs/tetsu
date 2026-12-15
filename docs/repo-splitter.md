# Repo Splitter

The script `split-repo.sh` and `.github/workflows/split-repo.yml` are already installed on the default branch.

Open Settings > Secrets and variables > Actions and create `REPO_SPLIT_TOKEN` with a GitHub credential authorized to read the source and create/write the destination. A classic PAT with repo scope may be needed; organization policy can restrict it. Never paste the token into code or chat.

Open Actions > Split folder into repository > Run workflow. For novels use folder `novels`, destination `tetsu-labs/novels`, source_branch `master`. First keep `dry_run` checked to verify the extracted tree without remote writes. Uncheck it only to perform the migration.

Check the job log and destination before manually deleting anything. Source is not deleted. Existing nonempty destinations are refused unless main matches the split commit exactly. The installed version restricts destinations to private repositories under the same owner. Git LFS payloads and submodule repositories are not migrated by this script. GitHub Actions minutes may apply depending on the runner and repository visibility.

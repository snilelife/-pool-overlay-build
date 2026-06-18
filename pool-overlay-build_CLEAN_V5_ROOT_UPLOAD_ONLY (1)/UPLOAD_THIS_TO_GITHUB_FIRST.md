# Upload instructions

This package is made so `codemagic.yaml` is at the top/root level.

1. Delete the old files in your GitHub repo.
2. Unzip this package.
3. Upload everything INSIDE this folder to the GitHub repo root.
4. Your GitHub repo main page must show:

- `codemagic.yaml`
- `project.yml`
- `PoolAimOverlayStarter/`
- `README.md`

Do not upload the ZIP itself.
Do not upload the whole folder as one folder.


V5 fix: removed iOS 15-only UIColor.systemCyan so the project can build with iOS 13 deployment target.

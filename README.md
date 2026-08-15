# study-planner

## Current checkpoint
The development environment is ready (Flutter/Dart/Android SDK/emulator verified). The app implementation has not started yet.

## V1 goal
Build a hierarchical study planner with:
- Subject → topic → nested tasks
- Per-item completion status
- Per-item notes/review text
- Persistent local storage (data survives app restart)

## Next step (GitHub bootstrap)
Create the GitHub repository named `study_planner`, then create and switch to branch `feature/todo-v1`.

```bash
git init
git add .
git commit -m "chore: bootstrap study planner"
git branch -M main
git remote add origin https://github.com/<your-username>/study_planner.git
git push -u origin main
git checkout -b feature/todo-v1
git push -u origin feature/todo-v1
```

# Meo Login Manager agent rules

## Scope and fork boundary

This repository is the MeoArch-maintained Plasma Login thin fork. Keep Meo-specific changes narrow so upstream rebases remain reviewable.
The shared workspace rules in `../AGENTS.md` apply here. The fork baseline is pinned to `v6.8.1`; read `docs/MEO_FORK_POLICY.md` and `docs/MEO_SESSION_ENTRY_CONTRACT.md` before edits.

- **Single canonical branch (`main`)**: `main` carries the upstream Plasma `v6.8.1` backend together with the confirmed two-page Windows-style Meo greeter UI:
  - Page 1 (Ambient): native `plasma-login-wallpaper` + plump, rounded stacked Comfortaa Bold clock + date + bottom lock hint.
  - Page 2 (Login): circular user avatar (`MeoGreeterAvatar.qml`, reading KDE/AccountsService user face icon with dynamic M3 ring and crisp `isMask: true` fallback), Android 16 / M3 Expressive 64px password field (`MeoGreeterPasswordField.qml`, using verbatim `MeoMaterialShapes.js` so each character morphs from Circle into a persistent M3E shape — NOT reverting to plain dots — and the submit button morphs from Circle to Arrow), `pam_faillock` lockout banner, bottom-left session/battery pills, and bottom-right keyboard + single Power icon button.
  - **Dynamic colors & wallpaper**: `MeoGreeterTheme.qml` derives M3 tonal roles from synced `SystemPalette` (`~plasmalogin/.config/kdeglobals`, synced via MeoSettings) and falls back to a refined dark M3 palette when unsynced raw Breeze default blue is detected. Never hardcode a static wallpaper `Image` in `MeoMain.qml` and always set `isMask: true` on monochrome `Kirigami.Icon` controls.
- **Ask when uncertain & document decisions**: when a visual or architectural requirement is ambiguous, ask the owner first and record the confirmed decision in the relevant `AGENTS.md` or `docs/` file.

Keep greeter presentation in `src/frontend/greeter/`. Preserve upstream PAM, authentication, daemon, D-Bus, service, and session-start code unless a separately reviewed upstream security repair requires a change.

Inspect `git status`, the affected upstream/Meo files, and the nearest test before editing. Do not copy unrelated Meo shell/UI code into this fork to bypass an integration boundary. Read only task-relevant upstream/fork contracts.

## Validation matrix

For normal source changes, mirror `.github/workflows/arch-build.yml`:

1. Configure with CMake/Ninja and `BUILD_TESTING=ON`.
2. `cmake --build build --parallel 2`
3. `QT_QPA_PLATFORM=offscreen ctest --test-dir build --output-on-failure --timeout 60`
4. For greeter changes, run the workflow's mock-authentication greeter smoke.

Use a staged install and `plasma-login-greeter --test` for the greeter validation path. Verify real PAM and Wayland login in the project VM before claiming release readiness.

For changes that expand or alter the Meo fork surface, also run:

`cmake -DPROJECT_SOURCE_DIR="$PWD" -DUPSTREAM_BASE=<reviewed-base> -P tests/verify-meo-fork-boundary.cmake`

Use a real reviewed base commit/ref. Never weaken the fork-boundary test just to make a change pass.

A successful build/offscreen test does not prove display-manager startup, PAM authentication, multi-monitor behavior, session launch, or a real login.

## Live-system boundary

Do not install this fork system-wide, modify PAM, disable/replace the active display manager, enable Plasma Login, log out, or reboot a live machine without explicit authorization. Prefer source, offscreen, staged, or VM validation first.

## Files and output

Keep project records outside source under the configured Meo records root when available, and generated build/evidence outside the repository where practical. Do not invent machine-specific paths.

Preserve unrelated dirty work and avoid destructive cleanup.

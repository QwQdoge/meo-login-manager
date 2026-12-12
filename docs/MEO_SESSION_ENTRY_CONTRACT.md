> 📚 [MeoArch 主文档 / Master Doc](https://github.com/QwQdoge/MeoArch-os-workspace/blob/main/docs/MEOARCH_MASTER.md)：全部仓库地图、操作手册、Cloudflare 清单、全部文档链接。<!-- meoarch-master -->

# Meo Session Entry Contract (Pointer)

The canonical cross-session entry and lock-screen contract lives in [`meo-kde/docs/SESSION_ENTRY_CONTRACT.md`](https://github.com/QwQdoge/meo-kde/blob/main/docs/SESSION_ENTRY_CONTRACT.md).

## `meo-login-manager` Boundary

- `meo-login-manager` is a presentation-only downstream fork of KDE Plasma Login Manager (`src/frontend/greeter/qml/`).
- PAM, daemon, helper, and session-launch logic stay upstream; see [`MEO_FORK_POLICY.md`](MEO_FORK_POLICY.md).
- In-session locking in Meo Desktop is owned by Plasma 6 KScreenLocker (`meo-kde/docs/LOCKSCREEN.md`), not by `meo-login-manager`.
- Greeter presentation binds to `GreeterState` (`meo-login-manager` does not expose a PasswordSync and must not create a second password model); invalid or missing presentation configuration uses safe fallback defaults without blocking authentication.

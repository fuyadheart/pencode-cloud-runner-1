# New Chat

**Slint + Rust** workspace configured for **All** with live WASM preview and optional **mitts** shared build cache.

## Structure
- UI: `ui/app-window.slint`
- Rust entry: `src/lib.rs` (Android/WASM/shared) & `src/main.rs` (desktop)
- Build script: `build.rs` (`slint-build`)
- Build Target: `all`
- Fast Cache: `alex09x/mitts` (with `Swatinem/rust-cache@v2` & Cargo fallback)
- Auto Cleanup: every 1 hour

slint::include_modules!();

pub fn run_app() {
    let ui = AppWindow::new().expect("Failed to create Slint AppWindow");
    let ui_handle = ui.as_weak();

    ui.on_increment(move || {
        if let Some(ui) = ui_handle.upgrade() {
            let next = ui.get_counter() + 1;
            ui.set_counter(next);
            ui.set_status_text(format!("Hello, PenCode #{}! (Slint + Rust)", next).into());
        }
    });

    ui.run().expect("Failed to run Slint event loop");
}

#[cfg(target_os = "android")]
#[no_mangle]
fn android_main(app: slint::android::AndroidApp) {
    slint::android::init(app).expect("Failed to initialize Slint Android backend");
    run_app();
}

#[cfg(target_arch = "wasm32")]
#[wasm_bindgen::prelude::wasm_bindgen(start)]
pub fn wasm_main() {
    run_app();
}

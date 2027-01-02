// R2: las funciones de verdad son las de brave-core (adblock_ffi). Aquí, solo lo que la prueba necesita y FlyWeb no: escribir el .dat y fallar a propósito.
#![allow(unsafe_op_in_unsafe_fn)]   // GN lo da por error
pub use adblock_ffi::*;
use adblock::engine::Engine;

/// Escribe el motor en el formato .dat. `comprimido`: el que se reparte; si no, el crudo.
#[no_mangle]
pub unsafe extern "C" fn r2_escribe(e: *const Engine, comprimido: bool, n: *mut usize) -> *mut u8 {
    let d = if comprimido { (*e).serialize_compressed() } else { (*e).serialize_raw() };
    let d = d.expect("no se pudo escribir el .dat").into_boxed_slice();
    *n = d.len();
    Box::into_raw(d) as *mut u8
}
#[no_mangle]
pub unsafe extern "C" fn r2_suelta(p: *mut u8, n: usize) { drop(Box::from_raw(std::slice::from_raw_parts_mut(p, n))) }

struct Testigo;
impl Drop for Testigo { fn drop(&mut self) { eprintln!("Rust deshace su marco"); } }
/// Un error de Rust con marcos de C++ por medio: Rust -> C++ -> Rust que falla.
#[no_mangle]
pub extern "C" fn r2_falla_en_medio(vuelve: extern "C" fn()) { let _t = Testigo; vuelve(); eprintln!("SIGUE CON DATOS MALOS"); }

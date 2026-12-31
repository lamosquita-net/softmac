// R1: la mitad en Rust. La otra, en main.cc. La salida tiene que ser idéntica en Intel y en el G5.
use sha2::{Digest, Sha256};
use std::cell::RefCell;
use std::sync::atomic::{AtomicU32, Ordering::SeqCst};

#[cxx::bridge(namespace = "r1")]
mod ffi {
    #[derive(Clone)]
    struct Ficha { nombre: String, edad: u16, saldo: i64, peso: f64, notas: Vec<u32> }
    /// `bool` en memoria: 1 byte en los dos idiomas, también en el G5 (cadena con «bool» de 1 byte).
    struct Banderas { a: bool, n: u32, b: bool, c: bool, m: u16 }
    extern "Rust" {
        fn banderas(x: Banderas, da_vuelta: bool) -> Banderas;
        fn es_par(n: i32) -> Result<bool>;
        fn cambia(f: &mut Banderas) -> bool;
        fn gira(x: &mut bool) -> bool;
        fn listas(v: Vec<bool>, t: &[bool]) -> Vec<bool>;
        fn niega(t: &mut [bool]);
        fn a_mano() -> String;
        type Contador;
        fn contador(desde: u64) -> Box<Contador>;
        fn suma(self: &mut Contador, n: u32) -> u64;
        fn engorda(f: Ficha) -> Ficha;
        fn divide(a: i64, b: i64) -> Result<i64>;
        fn lee_json(texto: &str) -> Result<String>;
        fn resumen(datos: &[u8]) -> String;
        fn enteros(a: u64, b: u64) -> String;
        fn ida_y_vuelta() -> String;
        fn hilos(vueltas: u32) -> String;
        fn trabajo_en_hilo_de_cpp(n: u32) -> u32;
        fn por_valor() -> String;
        fn sueltos() -> String;
        fn revienta(i: usize) -> u8;
    }
    unsafe extern "C++" {
        include!("puente.h");
        type Saco;
        fn saco() -> UniquePtr<Saco>;
        fn mete(self: Pin<&mut Saco>, s: &str, n: i64);
        fn cuenta(self: &Saco) -> usize;
        fn texto(self: &Saco) -> &CxxString;
        fn falla(si: bool) -> Result<String>;
        fn banderas_cpp(x: &Banderas, da_vuelta: bool) -> Banderas;
        fn es_par_cpp(n: i32) -> Result<bool>;
        fn gira_cpp(x: &mut bool) -> bool;
        fn bits_cpp(v: &Vec<bool>, t: &[bool]) -> u32;
        fn llena_cpp(v: &mut Vec<bool>, n: u32);
        fn hilo_cpp(n: u32) -> u32;
        fn vivos_cpp() -> i32;
        fn doble_ficha(f: &Ficha) -> Ficha;
        fn numeros() -> UniquePtr<CxxVector<f64>>;
    }
}

struct Contador(u64);
fn contador(desde: u64) -> Box<Contador> { Box::new(Contador(desde)) }
impl Contador { fn suma(&mut self, n: u32) -> u64 { self.0 = self.0.wrapping_mul(6364136223846793005).wrapping_add(n as u64); self.0 } }

fn engorda(mut f: ffi::Ficha) -> ffi::Ficha {
    f.nombre.push_str(" · ñandú €"); f.edad += 1; f.saldo = f.saldo * -3; f.peso *= 1.1; f.notas.push(f.notas.iter().sum()); f
}
fn divide(a: i64, b: i64) -> Result<i64, String> { a.checked_div(b).ok_or_else(|| format!("no se puede dividir {a} entre {b}")) }

fn lee_json(t: &str) -> Result<String, serde_json::Error> {
    let v: serde_json::Value = serde_json::from_str(t)?;
    let mut s = String::new();
    for x in v["lista"].as_array().into_iter().flatten() { s += &format!("[{x}|{:?}|{:?}]", x.as_i64(), x.as_f64()); }
    Ok(format!("{s} {} {}", v["obj"]["clave"], serde_json::to_string(&v)?))
}
fn hexa(b: &[u8]) -> String { b.iter().map(|x| format!("{x:02x}")).collect() }
fn resumen(d: &[u8]) -> String { hexa(&Sha256::digest(d)) }

fn enteros(a: u64, b: u64) -> String {
    let (x, y) = (a as u128 * b as u128, (a as i128 - b as i128 * 3) * 12345678901234567);
    let f = a as f64 / b as f64;
    format!("{x} {y} {} {} {} {:?} {} {} {} {:e} {} {}", x / (b as u128 + 7), y % 1000003, x.leading_zeros(), a.checked_mul(b),
        a.rotate_left(13), a / b, a % b, f, f as u64, (x as f64) as u128)
}

fn ida_y_vuelta() -> String {
    let mut s = ffi::saco();
    for i in 0..5i64 { s.pin_mut().mete(&"xyzñ".repeat(i as usize), i * 5_000_000_000 - 7); }
    let e = |r: Result<String, cxx::Exception>| match r { Ok(t) => format!("bien:{t}"), Err(e) => format!("error:{}", e.what()) };
    let f = ffi::doble_ficha(&ffi::Ficha { nombre: "Rust".into(), edad: 7, saldo: i64::MIN / 2, peso: -0.1, notas: vec![1, 2, 3] });
    let n: Vec<String> = ffi::numeros().iter().map(|x| format!("{x:?}")).collect();
    format!("{} {} {} {} | {} {} {} {:?} {:?} | {}", s.cuenta(), s.texto(), e(ffi::falla(false)), e(ffi::falla(true)), f.nombre, f.edad, f.saldo, f.peso, f.notas, n.join(","))
}

fn banderas(x: ffi::Banderas, v: bool) -> ffi::Banderas {
    let y = ffi::banderas_cpp(&x, v);
    let r: Vec<String> = [2, 3, -1].iter().map(|n| match ffi::es_par_cpp(*n) { Ok(b) => b.to_string(), Err(e) => e.what().to_string() }).collect();
    ffi::Banderas { a: y.a ^ v, n: y.n + r.join(",").bytes().map(u32::from).sum::<u32>(), b: y.b, c: !y.c, m: y.m + 1 }
}
fn es_par(n: i32) -> Result<bool, String> { if n < 0 { Err(format!("{n} es negativo")) } else { Ok(n % 2 == 0) } }
// Lo que con «bool» de 4 bytes no podía existir: referencias, listas y trozos.
fn gira(x: &mut bool) -> bool { let a = *x; let b = ffi::gira_cpp(x); *x = !*x; a & b }
fn listas(mut v: Vec<bool>, t: &[bool]) -> Vec<bool> { let n = ffi::bits_cpp(&v, t); v.extend_from_slice(t); ffi::llena_cpp(&mut v, n); v.push(n % 2 == 1); v }
fn niega(t: &mut [bool]) { for b in t { *b = !*b } }
// Y a mano, sin cxx ni nadie que avise: una estructura con «bool» por puntero y por valor, y un «bool *».
#[repr(C)] #[derive(Clone, Copy, Debug)] pub struct Mano { a: bool, n: u16, b: bool, c: bool, d: u32, e: bool }
unsafe extern "C" { fn c_mano(p: *mut Mano, v: Mano, q: *mut bool, s: bool) -> Mano; fn t_mano() -> u32; }
#[unsafe(no_mangle)] pub extern "C" fn r_mano(p: &mut Mano, v: Mano, q: &mut bool, s: bool) -> Mano { p.a = !v.a; p.e = *q; *q = !s; Mano { b: !v.b, c: v.e, n: v.n + 1, ..v } }
fn a_mano() -> String {
    let mut s = format!("{} ", unsafe { t_mano() } as usize == size_of::<Mano>() * 100 + align_of::<Mano>());
    for i in 0..8u32 { let v = Mano { a: i & 1 != 0, n: 7, b: i & 2 != 0, c: i & 4 != 0, d: i << 20, e: i & 1 == 0 }; let mut p = v; let mut q = i & 2 == 0; let r = unsafe { c_mano(&mut p, v, &mut q, i & 4 == 0) }; s += &format!("{p:?}{r:?}{q};"); }
    s.replace("true", "1").replace("false", "0").replace("Mano", "")
}
fn cambia(f: &mut ffi::Banderas) -> bool { f.b = !f.b; f.n ^= 0xffff; f.a && f.b }

// Hilos con variables propias, en los dos idiomas y con destructor.
static VIVOS: AtomicU32 = AtomicU32::new(0);
struct Propia(Vec<u32>);
impl Drop for Propia { fn drop(&mut self) { VIVOS.fetch_sub(1, SeqCst); } }
thread_local!(static PROPIA: RefCell<Propia> = { VIVOS.fetch_add(1, SeqCst); RefCell::new(Propia(Vec::new())) });
fn trabajo(n: u32) -> u32 { PROPIA.with(|p| { let v = &mut p.borrow_mut().0; for i in 0..200 { v.push(i ^ n); } v.iter().fold(n, |a, b| a.rotate_left(3) ^ b) }) }
fn trabajo_en_hilo_de_cpp(n: u32) -> u32 { trabajo(n) }
fn hilos(vueltas: u32) -> String {
    let mut total = 0u32;
    for v in 0..vueltas {
        let hs: Vec<_> = (0..8).map(|i| std::thread::spawn(move || trabajo(v * 8 + i) ^ ffi::hilo_cpp(v * 8 + i))).collect();
        for h in hs { total = total.rotate_left(1).wrapping_add(h.join().unwrap()); }
    }
    format!("{total:08x} vivos {} {}", VIVOS.load(SeqCst), ffi::vivos_cpp())
}

// Estructuras de C por valor, en los dos sentidos.
macro_rules! tipos { ($($t:ident $r:ident $c:ident $tam:ident { $($f:ident : $ty:ty = $e:expr),* })*) => {
    $(#[repr(C)] #[derive(Clone, Copy)] pub struct $t { $($f: $ty),* }
    unsafe extern "C" { fn $c(a: u8, x: $t, b: u16, y: $t) -> $t; fn $tam() -> u32; }
    #[unsafe(no_mangle)] pub extern "C" fn $r(a: u8, x: $t, b: u16, y: $t) -> $t { let _ = y; $t { $($f: x.$f + (a as $ty) + (b as $ty) + y.$f),* } })*
    fn por_valor() -> String { let mut s = String::new(); $(
        let x = $t { $($f: $e),* }; let y = unsafe { $c(1, x, 2, $r(3, x, 4, x)) };
        s += stringify!($t); $(s += &format!(" {:?}", y.$f);)*
        s += if unsafe { $tam() } as usize == size_of::<$t>() * 1000 + align_of::<$t>() * 100 { " igual;" } else { " DISTINTO;" }; )* s }
} }
tipos! {
    A r_a c_a t_a { a: u8 = 5, b: u16 = 600, c: u32 = 70000, d: u64 = 1 << 40, e: f64 = 0.1 }
    B r_b c_b t_b { a: f64 = 2.5, b: u8 = 9 }
    C r_c c_c t_c { a: u64 = 1 << 50, b: i16 = -300 }
    D r_d c_d t_d { a: u8 = 1, b: f32 = 0.5 }
    E r_e c_e t_e { a: u8 = 1 }
    F r_f c_f t_f { a: f64 = 1.5, b: f64 = -2.5, c: f64 = 1e9, d: f64 = 1e-9, e: i32 = -5, f: i64 = -6 }
    G r_g c_g t_g { a: f32 = 1.25, b: f64 = 3.75, c: u8 = 4 }
    H r_h c_h t_h { a: u16 = 1, b: u8 = 2 }
    I r_i c_i t_i { a: i64 = -1 }
    J r_j c_j t_j { a: f64 = 7.125 }
    K r_k c_k t_k { a: f32 = 7.125 }
}
// Un solo decimal: suelto, en lista y anidado, dentro y fuera de los registros.
#[repr(C)] #[derive(Clone, Copy)] pub struct L1 { a: [f64; 1] }
#[repr(C)] #[derive(Clone, Copy)] pub struct N1 { x: L1 }
#[repr(C)] #[derive(Clone, Copy)] pub struct F1 { a: [f32; 1] }
#[repr(C)] #[derive(Clone, Copy)] pub struct F2 { a: [f32; 2] }
unsafe extern "C" { fn c_muchos(a: f64, b: L1, c: u8, d: F1, e: N1, f: E, g: F2, h: K, i: J, j: i64, k: F1, l: u16) -> f64; }
#[unsafe(no_mangle)] pub extern "C" fn r_muchos(a: f64, b: L1, c: u8, d: F1, e: N1, f: E, g: F2, h: K, i: J, j: i64, k: F1, l: u16) -> f64 {
    [a, b.a[0], c as f64, d.a[0] as f64, e.x.a[0], f.a as f64, g.a[0] as f64, g.a[1] as f64, h.a as f64, i.a, j as f64, k.a[0] as f64, l as f64].iter().fold(0.0, |s, x| s * 3.0 + x)
}
fn sueltos() -> String {
    let l = |x| L1 { a: [x] }; let f = |x| F1 { a: [x] };
    format!("{:?}", unsafe { c_muchos(1.5, l(2.25), 3, f(4.5), N1 { x: l(5.125) }, E { a: 6 }, F2 { a: [7.5, 8.5] }, K { a: 9.25 }, J { a: 10.75 }, -11, f(12.5), 13) })
}
fn revienta(i: usize) -> u8 { let v = vec![1u8, 2, 3]; v[i] }

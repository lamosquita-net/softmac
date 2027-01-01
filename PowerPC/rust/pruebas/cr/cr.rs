// Rust y cr2, cr3 y cr4. A: lo nuestro no guarda nada en ellos, aunque alguien los cambie. B: se los devolvemos intactos a quien nos llama.
// como_ape y llama_vigilada están en PowerPC/cadena/pruebas/cr/vigila.s.
use std::collections::BTreeMap;
use std::fmt::Write;
use std::sync::atomic::{AtomicBool, Ordering::Relaxed};

unsafe extern "C" {
    fn como_ape();
    fn llama_vigilada(f: extern "C" fn(i32) -> i32, dato: i32, valores: u32, vuelta: *mut i32) -> i32;
    static mut valor_ape: u32;
}
// En los casos B se apaga: si no, lo que cambia cr2 es la propia imitación.
static CON_APE: AtomicBool = AtomicBool::new(true);
fn ape() { if CON_APE.load(Relaxed) { unsafe { como_ape() } } }

#[inline(never)]
fn condiciones(a: i32, b: i32, c: i32, n: i32) -> i32 {
    let (x, y, z, t) = (a < b, b < c, a > c, a == c);
    let mut r = 0;
    for _ in 0..n {
        ape(); if x { r += 1 }
        ape(); if y { r += 100 }
        ape(); if z { r += 10000 }
        ape(); if t { r += 1000000 }
    }
    r
}
#[inline(never)]
fn condiciones64(a: u64, b: u64, n: i32) -> i32 {
    let (m, g) = (a < b, a > b + 5);
    let mut r = 0;
    for _ in 0..n { ape(); r += if m { 3 } else { 5 }; ape(); if g { r += 7 } ape(); }
    r
}
struct Salida(String);
impl Write for Salida {
    fn write_str(&mut self, s: &str) -> std::fmt::Result { ape(); self.0.push_str(s); ape(); Ok(()) }
}
struct Cae<'a>(&'a mut i32);
impl Drop for Cae<'_> { fn drop(&mut self) { ape(); *self.0 += 1; } }
#[derive(PartialEq, Eq, Debug, Clone, Copy)]
struct Clave(i32);
impl PartialOrd for Clave { fn partial_cmp(&self, o: &Self) -> Option<std::cmp::Ordering> { Some(self.cmp(o)) } }
impl Ord for Clave { fn cmp(&self, o: &Self) -> std::cmp::Ordering { ape(); self.0.cmp(&o.0) } }

extern "C" fn ordena(n: i32) -> i32 {
    let mut v: Vec<i32> = (0..n).map(|i| (i * 7919) % 1009).collect();
    v.sort_by(|a, b| { ape(); a.cmp(b) });
    if v.windows(2).all(|p| p[0] <= p[1]) { n } else { -1 }
}
extern "C" fn arbol(n: i32) -> i32 {
    let m: BTreeMap<Clave, i32> = (0..n).map(|i| (Clave((i * 7919) % 1009), i)).collect();
    if m.keys().zip(m.keys().skip(1)).all(|(a, b)| a.0 < b.0) { m.len() as i32 } else { -1 }
}
extern "C" fn texto(n: i32) -> i32 {
    let mut s = Salida(String::new());
    write!(s, "{:<8}|{:>6}|{:#x}|{:+.2}|{:?}", "abc", n, 255, 1.5f64, [true, false]).unwrap();
    if s.0 == format!("abc     |{n:>6}|0xff|+1.50|[true, false]") && s.0.ends_with("0xff|+1.50|[true, false]") { s.0.len() as i32 } else { println!("       «{}»", s.0); -1 }
}
extern "C" fn numeros(n: i32) -> i32 {
    let t: f64 = format!("{}.25e1", n).parse().unwrap();
    let g = (n as u128 * 1_000_000_007_000_000_009u128) / 1_000_000_007_000_000_009u128;
    if "x".parse::<i32>().is_err() { t as i32 + g as i32 } else { -1 }
}
extern "C" fn pisa(n: i32) -> i32 {
    unsafe { std::arch::asm!("crnor 8,8,8", "crset 13", "crnor 19,19,19", out("cr2") _, out("cr3") _, out("cr4") _) }
    n + 1
}
extern "C" fn sin_avisar(n: i32) -> i32 { unsafe { como_ape() } n }
fn mira(que: &str, bien: bool, f: &mut i32) { println!("{}  {que}", if bien { "BIEN " } else { "FALLO" }); if !bien { *f += 1 } }

#[unsafe(no_mangle)]
pub extern "C" fn prueba() -> i32 {
    let mut f = 0;
    for v in [0x0080_0000u32, 0x0040_0000, 0x0020_0000] {
        unsafe { valor_ape = v }
        println!("-- cr2 pasa a valer {:x}", v >> 20);
        mira("A condiciones en un bucle", condiciones(1, 2, 3, 9) == 9 * 101 && condiciones(3, 2, 1, 9) == 90000 && condiciones(5, 9, 5, 4) == 4_000_004, &mut f);
        mira("A condiciones de 64 bits", condiciones64(1, 1 << 33, 6) == 18 && condiciones64(1 << 40, 1, 6) == 72, &mut f);
        let mut n = 0; { let _a = Cae(&mut n); } { let _b = Cae(&mut n); }
        mira("A destructores", n == 2, &mut f);
        mira("A ordenar", ordena(700) == 700, &mut f);
        mira("A BTreeMap", arbol(700) == 700, &mut f);
        mira("A escribir con formato", texto(42) == 40, &mut f);
    }
    let mut r = 0;   // valor_ape vale 0x00200000: entra con cr2 a 0 y tiene que verse el cambio
    mira("el vigilante ve un cr2 cambiado", unsafe { llama_vigilada(sin_avisar, 3, 0, &mut r) } == 0x0020_0000 && r == 3, &mut f);
    CON_APE.store(false, Relaxed);
    let casos: [(&str, extern "C" fn(i32) -> i32, i32, i32); 5] =
        [("B ordenar", ordena, 500, 500), ("B BTreeMap", arbol, 500, 500), ("B escribir con formato", texto, 7, 40), ("B números", numeros, 31, 343), ("B ensamblador que pisa los tres", pisa, 4, 5)];
    for (que, g, dato, debe) in casos {
        let mut bien = true;
        for v in [0u32, 0x00ff_f000, 0x00a5_a000, 0x005a_5000, 0x0012_4000, 0x0084_2000] {
            let mut r = 0;
            let cambiado = unsafe { llama_vigilada(g, dato, v, &mut r) };
            if cambiado != 0 || r != debe { bien = false; println!("       valores {v:08x}: cambiados {cambiado:08x}, da {r} y se esperaba {debe}"); }
        }
        mira(que, bien, &mut f);
    }
    println!("RESULTADO: {} ({f} fallos)", if f == 0 { "BIEN" } else { "MAL" });
    f
}

// Memory allocation symbols that rustc only creates when it links the program itself. Here the C++ linker does.
// Same idea as //build/rust/allocator in newer Chromium: Rust 1.100 mangles these names, so C++ (remap_alloc.cc) cannot define them.
#![feature(rustc_attrs)]
#![allow(internal_features)]

// malloc, realloc and free: what the rest of the browser uses.
#[global_allocator]
static GLOBAL: std::alloc::System = std::alloc::System;

#[rustc_std_internal_symbol]
fn __rust_no_alloc_shim_is_unstable_v2() {}

#[rustc_std_internal_symbol]
fn __rust_alloc_error_handler(size: usize, _align: usize) -> ! {
    eprintln!("Rust: out of memory ({size} bytes)");
    std::process::abort()
}

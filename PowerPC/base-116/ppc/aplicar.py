#!/usr/bin/python3 -I
"""Enseña a GN a compilar para PowerPC con Leopard 10.5. Uso: aplicar.py <src>. Solo cambia textos; falla si alguno no está.
Lo que ya está puesto se salta: se puede repetir."""
import os, re, sys
S = sys.argv[1].rstrip("/") + "/"
def cambia(f, pares):
    t = open(S + f).read()
    for viejo, nuevo in pares:
        if t.count(nuevo) == 1: continue
        if t.count(viejo) != 1: sys.exit("%s: %d veces\n%s" % (f, t.count(viejo), viejo))
        t = t.replace(viejo, nuevo)
    pon(f, t); print("bien", f)
def pon(f, t):
    # Fichero nuevo y cambio de nombre: si el árbol comparte ficheros con otro, el otro no se toca.
    m = os.stat(S + f).st_mode if os.path.exists(S + f) else 0o644
    if os.path.exists(S + f) and open(S + f).read() == t: return
    with open(S + f + ".nuevo", "w") as n: n.write(t)
    os.chmod(S + f + ".nuevo", m); os.replace(S + f + ".nuevo", S + f)

cambia("build/config/mac/BUILD.gn", [('''    clang_arch = current_cpu
  } else {''', '''    clang_arch = current_cpu
  } else if (current_cpu == "ppc") {
    clang_arch = "ppc7400"
  } else {''')])

cambia("build/toolchain/apple/toolchain.gni", [('''    prefix = rebase_path("$clang_base_path/bin/", root_build_dir)
''', '''    if (defined(invoker.flyweb_compiler_prefix)) {
      prefix = invoker.flyweb_compiler_prefix
    } else {
      prefix = rebase_path("$clang_base_path/bin/", root_build_dir)
    }
''')])

cambia("build/toolchain/mac/BUILD.gn", [('''# Specialisation of the apple_toolchain template''', '''declare_args() {
  # FlyWeb: folder (with a trailing slash) with clang, clang++, libtool, nm,
  # otool, strip and install_name_tool for powerpc-apple-darwin9.
  flyweb_ppc_tools = ""

  # FlyWeb: SDK for the tools that run on the build machine when target_cpu is
  # "ppc". mac_sdk_path is then the 10.5 SDK.
  flyweb_host_sdk_path = ""
}

# Specialisation of the apple_toolchain template'''),
('''    bin_path = mac_bin_path
''', '''    if (!defined(bin_path)) {
      bin_path = mac_bin_path
    }
'''),
('''      current_os = "mac"

''', '''      current_os = "mac"

      # FlyWeb: args.gn describes the PowerPC target; undo it for the host.
      if (target_cpu == "ppc" && current_cpu != "ppc") {
        mac_sdk_path = flyweb_host_sdk_path
        mac_deployment_target = "10.13"
        mac_min_system_version = "10.13"
        use_lld = true
        use_custom_libcxx = true
        v8_enable_sparkplug = false
      }

'''),
('''mac_toolchain("clang_arm64") {''', '''mac_toolchain("clang_ppc") {
  flyweb_compiler_prefix = flyweb_ppc_tools
  bin_path = flyweb_ppc_tools
  toolchain_args = {
    current_cpu = "ppc"
  }
}

mac_toolchain("clang_arm64") {''')])

# Delante de la rama de ppc64, que también acepta __PPC__ y daría 64 bits.
cambia("build/build_config.h", [('''#elif (defined(__PPC64__) || defined(__PPC__)) && defined(__BIG_ENDIAN__)
#define ARCH_CPU_PPC64_FAMILY 1
''', '''#elif defined(__APPLE__) && defined(__ppc__)
#define ARCH_CPU_PPC_FAMILY 1
#define ARCH_CPU_PPC 1
#define ARCH_CPU_32_BITS 1
#define ARCH_CPU_BIG_ENDIAN 1
#elif (defined(__PPC64__) || defined(__PPC__)) && defined(__BIG_ENDIAN__)
#define ARCH_CPU_PPC64_FAMILY 1
''')])

cambia("third_party/icu/BUILD.gn", [('''    host_byteorder == "big") {''', '''    host_byteorder == "big" || current_cpu == "ppc") {''')])
cambia("base/allocator/partition_allocator/partition_alloc.gni", [('''current_cpu == "x86" || current_cpu == "arm") {
  has_64''', '''current_cpu == "x86" || current_cpu == "arm" ||
           current_cpu == "ppc") {
  has_64''')])

cambia("v8/gni/snapshot_toolchain.gni", [('''  } else if (host_cpu == "x64" && v8_current_cpu == "mips64") {
''', '''  } else if (v8_current_cpu == "ppc") {
    # FlyWeb: no Mac runs 32-bit big-endian code: mksnapshot is a PowerPC
    # program and tools/run_ppc.py takes it to a real one.
    v8_snapshot_toolchain = "//build/toolchain/mac:clang_ppc"
  } else if (host_cpu == "x64" && v8_current_cpu == "mips64") {
'''), ('''  v8_generator_toolchain = "//build/toolchain/linux:clang_x64"
}
''', '''  v8_generator_toolchain = "//build/toolchain/linux:clang_x64"
}
if (v8_current_cpu == "ppc") {
  v8_generator_toolchain = host_toolchain
}
''')])

f = "v8/BUILD.gn"; t = open(S + f).read(); HECHO = "v8_ppc_970" in t; n0 = t.count('v8_current_cpu == "ppc64"')
P64, AMBOS = 'v8_current_cpu == "ppc64"', 'v8_current_cpu == "ppc64" || v8_current_cpu == "ppc"'
n = 0
for marca in ("} else if (%s) {\n    sources", "} else if (%s) {\n  v8_compiler_sources", "} else if (%s) {\n    ### gcmole"):
    n += t.count(marca % P64); t = t.replace(marca % P64, marca % AMBOS)
print("listas de fuentes:", n)
v = '      v8_current_cpu == "ppc64" ||\n      (current_os != "zos"'
assert HECHO or t.count(v) == 1; t = t.replace(v, '      v8_current_cpu == "ppc64" || v8_current_cpu == "ppc" ||\n      (current_os != "zos"')
v = '  } else if (current_cpu == "ppc64") {\n    sources += [ "src/heap/base/asm/ppc/'
assert HECHO or t.count(v) == 1; t = t.replace(v, v.replace('current_cpu == "ppc64"', 'current_cpu == "ppc64" || current_cpu == "ppc"'))
v = '''  # Under simulator build, compiler will not provide __riscv_xlen.'''
assert HECHO or t.count(v) == 1; t = t.replace(v, '''  # FlyWeb: 32-bit PowerPC for Mac OS X 10.5. The generators run on the build
  # machine with the same V8_TARGET_ARCH_PPC.
  if (v8_current_cpu == "ppc") {
    defines += [
      "V8_TARGET_ARCH_PPC",
      "V8_TARGET_ARCH_PPC_BE",
      "V8_TYPED_ARRAYS_LITTLE_ENDIAN",
    ]
    if (v8_ppc_970) {
      defines += [ "V8_PPC_970" ]
    }
    if (current_cpu == "ppc") {
      # The compiler wrapper sends V8 to GCC when it sees this.
      defines += [ "FLYWEB_PPC_GCC" ]
    } else {
      defines += [ "FLYWEB_PPC_GENERATOR" ]
    }
  }

''' + v)
v = '''  # Similar to the ARM hard float ABI but on MIPS.'''
assert HECHO or t.count(v) == 1; t = t.replace(v, '''  # FlyWeb: let 32-bit PowerPC code use the 64-bit instructions of the PowerPC
  # 970 (G5). The result does not run on a G3 or a G4.
  v8_ppc_970 = false

''' + v)
v = '''    script = "tools/run.py"

    sources = []

    if (v8_depend_on_icu_data_file) {'''
assert HECHO or t.count(v) == 1; t = t.replace(v, v.replace('    script = "tools/run.py"\n', '''    script = "tools/run.py"
    if (v8_current_cpu == "ppc") {
      script = "tools/run_ppc.py"
    }
'''))
if not HECHO: open(S + f, "w").write(t); print("bien", f, "antes", n0)

cambia("build/config/rust.gni", [('''    rust_abi_target = "x86_64-apple-darwin"
  } else {''', '''    rust_abi_target = "x86_64-apple-darwin"
  } else if (current_cpu == "ppc") {
    rust_abi_target = "powerpc-apple-darwin"
  } else {'''), ('''} else if (current_cpu == "ppc64") {
  rust_target_arch = "powerpc64"''', '''} else if (current_cpu == "ppc") {
  rust_target_arch = "powerpc"
} else if (current_cpu == "ppc64") {
  rust_target_arch = "powerpc64"''')])
cambia("skia/BUILD.gn", [('''  } else if (current_cpu == "ppc64") {
    # Conditional''', '''  } else if (current_cpu == "ppc64" || current_cpu == "ppc") {
    # Conditional''')])
cambia("third_party/crashpad/crashpad/util/BUILD.gn", [('''    } else if (crashpad_is_mac && current_cpu == "mac_universal") {
      args += [''', '''    } else if (current_cpu == "ppc") {
      args += [
        "--arch",
        "ppc",
      ]
    } else if (crashpad_is_mac && current_cpu == "mac_universal") {
      args += [''')])

cambia("tools/v8_context_snapshot/v8_context_snapshot.gni", [('''      v8_context_snapshot_filename = "v8_context_snapshot.arm64.bin"
    }''', '''      v8_context_snapshot_filename = "v8_context_snapshot.arm64.bin"
    } else {
      v8_context_snapshot_filename = "v8_context_snapshot.$v8_target_cpu.bin"
    }''')])

cambia("content/shell/BUILD.gn", [('''    # Add the SwiftShader .dylibs in the Libraries directory of the Framework.
    bundle_data("content_shell_swiftshader_binaries") {''', '''  }

  if (use_egl && enable_swiftshader) {
    # Add the SwiftShader .dylibs in the Libraries directory of the Framework.
    bundle_data("content_shell_swiftshader_binaries") {''')])

cambia("content/shell/BUILD.gn", [('''    if (use_egl) {
      deps = [ ":content_shell_swiftshader_binaries" ]''', '''    if (use_egl && enable_swiftshader) {
      deps = [ ":content_shell_swiftshader_binaries" ]''')])

cambia("chrome/BUILD.gn", [('''    # Add the SwiftShader .dylibs in the MODULE_DIR of Chromium.app
    bundle_data("swiftshader_binaries") {''', '''  }

  if (bundle_egl_libraries && enable_swiftshader) {
    # Add the SwiftShader .dylibs in the MODULE_DIR of Chromium.app
    bundle_data("swiftshader_binaries") {''')])

cambia("chrome/BUILD.gn", [('''    if (bundle_egl_libraries) {
      deps = [ ":swiftshader_binaries" ]''', '''    if (bundle_egl_libraries && enable_swiftshader) {
      deps = [ ":swiftshader_binaries" ]''')])

cambia("content/shell/BUILD.gn", [('''      sources += [ "$root_out_dir/icudtl.dat" ]''', '''      if (current_cpu == "ppc") {
        sources += [ "$root_out_dir/icudtb.dat" ]
      } else {
        sources += [ "$root_out_dir/icudtl.dat" ]
      }''')])

# Crashpad se queda fuera: no hay proceso auxiliar que llevar.
cambia("content/shell/BUILD.gn", [('''    sources = [ "$root_out_dir/chrome_crashpad_handler" ]
    outputs = [ "{{bundle_contents_dir}}/Helpers/{{source_file_part}}" ]
    public_deps = [ "//components/crash/core/app:chrome_crashpad_handler" ]
''', '''    sources = []
    public_deps = []
    if (current_cpu != "ppc") {
      sources += [ "$root_out_dir/chrome_crashpad_handler" ]
      public_deps += [ "//components/crash/core/app:chrome_crashpad_handler" ]
    }
    outputs = [ "{{bundle_contents_dir}}/Helpers/{{source_file_part}}" ]
''')])

cambia("chrome/BUILD.gn", [('''      sources += [ "$root_out_dir/icudtl.dat" ]''', '''      if (current_cpu == "ppc") {
        sources += [ "$root_out_dir/icudtb.dat" ]
      } else {
        sources += [ "$root_out_dir/icudtl.dat" ]
      }''')])

cambia("v8/BUILD.gn", [('''      deps += [ "//third_party/icu:copy_icudata" ]
      if (host_byteorder == "big") {
        sources += [ "$root_out_dir/icudtb.dat" ]
      } else {
        sources += [ "$root_out_dir/icudtl.dat" ]
      }
    }

    outputs = []

    data = []

    if (current_os != "zos") {''', '''      deps += [ "//third_party/icu:copy_icudata" ]
      if (host_byteorder == "big" || current_cpu == "ppc") {
        sources += [ "$root_out_dir/icudtb.dat" ]
      } else {
        sources += [ "$root_out_dir/icudtl.dat" ]
      }
    }

    outputs = []

    data = []

    if (current_os != "zos") {''')])

cambia("base/i18n/icu_util.cc", [('''const char kIcuDataFileName[] = "icudtl.dat";''', '''#if defined(ARCH_CPU_BIG_ENDIAN)
const char kIcuDataFileName[] = "icudtb.dat";
#else
const char kIcuDataFileName[] = "icudtl.dat";
#endif''')])

cambia("v8/BUILD.gn", [('''    if (v8_annotate_torque_ir) {
      args += [ "-annotate-ir" ]
    }''', '''    if (v8_annotate_torque_ir) {
      args += [ "-annotate-ir" ]
    }
    if (v8_current_cpu == "ppc") {
      # FlyWeb: this torque is a 64-bit program; without this it writes the
      # layout of a 64-bit V8 and nothing complains.
      args += [ "-m32" ]
    }''')])

cambia("build/config/compiler/BUILD.gn", [('''        current_cpu != "s390" && current_cpu != "ppc64" &&
        current_cpu != "mips" &&''', '''        current_cpu != "s390" && current_cpu != "ppc64" &&
        current_cpu != "ppc" && current_cpu != "mips" &&''')])

cambia("build/config/mac/BUILD.gn", [('''  defines = [ "CR_XCODE_VERSION=$xcode_version" ]''', '''  defines = [ "CR_XCODE_VERSION=$xcode_version" ]
  if (current_cpu == "ppc") {
    # FlyWeb: thread_local is emulated on 10.5 and its memory goes away before
    # Abseil has finished with the thread.
    defines += [ "ABSL_FORCE_THREAD_IDENTITY_MODE=ABSL_THREAD_IDENTITY_MODE_USE_POSIX_SETSPECIFIC" ]
  }''')])

cambia("v8/src/common/globals.h", [('static_assert((kTaggedSize == 8) == TAGGED_SIZE_8_BYTES);', '''#if !defined(FLYWEB_PPC_GENERATOR)
// FlyWeb: torque and the other generators for 32-bit PowerPC are 64-bit programs.
static_assert((kTaggedSize == 8) == TAGGED_SIZE_8_BYTES);
#endif''')])
# V8 13.6 dentro de Chromium: la ruta llega como «//v8//…» y sale así en los #include.
cambia("v8/third_party/inspector_protocol/code_generator.py", [
    ("    inspector_protocol_dir = arg_options.inspector_protocol_dir\n", "    inspector_protocol_dir = arg_options.inspector_protocol_dir.lstrip('/')\n")])
pon("v8/tools/run_ppc.py", '''#!/usr/bin/env python3
"""FlyWeb: runs mksnapshot for PowerPC through the program named in CORRER_PPC,
which takes it to a real PowerPC Mac and brings the results back."""

import os
import sys

correr = os.environ.get('CORRER_PPC')
if not correr:
  sys.exit('run_ppc.py: CORRER_PPC is not set')
os.execv(sys.executable, [sys.executable, correr] + sys.argv[1:])
''')

# content_unittests: lo que 10.5 no trae (huella y llavero de iCloud, CUPS moderno, ScreenCaptureKit).
cambia("device/fido/BUILD.gn", [('''  if (is_mac) {
    sources += [
      "mac/authenticator.h",
      "mac/authenticator.mm",
''', '''  if (is_mac && current_cpu == "ppc") {
    # 10.5 has neither LocalAuthentication nor AuthenticationServices.
    sources += [
      "mac/authenticator_config.h",
      "mac/credential_metadata.cc",
      "mac/credential_metadata.h",
    ]
  } else if (is_mac) {
    sources += [
      "mac/authenticator.h",
      "mac/authenticator.mm",
'''), ('''  if (is_mac) {
    sources += [
      "mac/fake_keychain.h",''', '''  if (is_mac && current_cpu != "ppc") {
    sources += [
      "mac/fake_keychain.h",''')])
cambia("content/test/BUILD.gn", [('''      "//printing",
      "//printing/backend",
    ]
''', '''      "//printing",
    ]
    if (current_cpu != "ppc") {  # It needs the CUPS of 10.8.
      deps += [ "//printing/backend" ]
    }
'''), ('''    deps += [
      "//device/fido:icloud_keychain_test_support",
      "//sandbox/mac:seatbelt",
      "//third_party/ocmock",
      "//ui/accelerated_widget_mac",
      "//ui/base/mojom",
    ]
    frameworks = [
      "Carbon.framework",
      "IOSurface.framework",
      "AuthenticationServices.framework",
    ]
    weak_frameworks = [ "ScreenCaptureKit.framework" ]  # macOS 12.3
''', '''    deps += [
      "//sandbox/mac:seatbelt",
      "//third_party/ocmock",
      "//ui/accelerated_widget_mac",
      "//ui/base/mojom",
    ]
    frameworks = [ "Carbon.framework" ]
    if (current_cpu == "ppc") {
      sources -= [ "../browser/media/capture/screen_capture_kit_fullscreen_module_unittest.mm" ]
    } else {
      deps += [ "//device/fido:icloud_keychain_test_support" ]
      frameworks += [
        "IOSurface.framework",
        "AuthenticationServices.framework",
      ]
      weak_frameworks = [ "ScreenCaptureKit.framework" ]  # macOS 12.3
    }
''')])

# Bloque 3: las pruebas de la variante de Blink arrastran Skia, WebRTC y media/. Vuelven con el bloque 5.
cambia("mojo/public/cpp/bindings/tests/BUILD.gn", [('''  if (!use_blink) {
    assert_no_deps''', '''  if (!use_blink || current_cpu == "ppc") {
    assert_no_deps''')])

# Rust: el nuestro (PowerPC/rust), de 2026. GN se escribió para el de 2023.
cambia("build/rust/std/BUILD.gn", [('''    "rustc_std_workspace_std",
  ]

  config("stdlib_dependent_libs") {''', '''    "rustc_std_workspace_std",
  ]
  if (!use_chromium_rust_toolchain) {
    skip_stdlib_files -= [ "profiler_builtins" ]
  }

  config("stdlib_dependent_libs") {'''),
('''        outputs += [ "$target_out_dir/lib$lib.rlib" ]
''', '''        outputs += [ "$target_out_dir/lib$lib.rlib" ]
        if (!use_chromium_rust_toolchain) {
          # FlyWeb: newer Rust keeps the full metadata here.
          outputs += [ "$target_out_dir/lib$lib.rmeta" ]
        }
'''),
('''      if (!toolchain_for_rust_host_build_tools) {
        deps += [ ":remap_alloc" ]
      }
    }
''', '''      if (!use_chromium_rust_toolchain && !toolchain_for_rust_host_build_tools) {
        deps += [ ":flyweb_alloc" ]
      } else if (!toolchain_for_rust_host_build_tools) {
        deps += [ ":remap_alloc" ]
      }
    }

    # FlyWeb: what remap_alloc.cc does, for a Rust that mangles those names.
    if (!use_chromium_rust_toolchain) {
      rust_library("flyweb_alloc") {
        crate_name = "flyweb_alloc"
        crate_root = "flyweb_alloc.rs"
        sources = [ "flyweb_alloc.rs" ]
        deps = [ ":stdlib_for_rustc" ]
        visibility = [ ":*" ]
      }
    }
''')])
cambia("build/rust/std/find_std_rlibs.py", [('''      copy_file(infile, outfile)

    for f in extra_libs:''', '''      copy_file(infile, outfile)
      # FlyWeb: newer Rust keeps the full metadata in a separate file.
      if os.path.exists(infile[:-5] + ".rmeta"):
        copy_file(infile[:-5] + ".rmeta", outfile[:-5] + ".rmeta")

    for f in extra_libs:''')])
cambia("build/config/compiler/BUILD.gn", [('''  if (!rust_prebuilt_stdlib) {
    # When building against''', '''  if (!rust_prebuilt_stdlib || current_cpu == "ppc") {
    # When building against''')])
cambia("build/rust/rustc_wrapper.py", [('''  env = os.environ.copy()
''', '''  env = os.environ.copy()
  # FlyWeb: a release Rust needs this to accept the -Z flags that GN passes.
  env.setdefault("RUSTC_BOOTSTRAP", "1")
''')])
cambia("build/rust/run_build_script.py", [('''      target = args.target
''', '''      target = args.target
      # FlyWeb: build scripts read TARGET; it always said the build machine.
      env["TARGET"] = target
      if target.startswith("powerpc-"):
        env["CARGO_CFG_TARGET_ENDIAN"] = "big"
        env["CARGO_CFG_TARGET_POINTER_WIDTH"] = "32"
''')])
AQUI = os.path.dirname(os.path.abspath(__file__))
pon("build/rust/std/flyweb_alloc.rs", open(AQUI + "/rust/flyweb_alloc.rs").read())

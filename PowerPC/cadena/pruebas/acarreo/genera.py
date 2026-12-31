"""Escribe en la salida N funciones de LLVM IR que obligan a llevar el acarreo de 64 bits de un bloque a otro en ppc de 32.
Todas son iguales de una vez a otra (semilla fija). Uso: genera.py N"""
import random, sys

random.seed(20261231)
N = int(sys.argv[1])


def funcion(n):
    lineas = []

    def e(texto):
        lineas.append(f"  %t{len(lineas)} = {texto}")
        return f"%t{len(lineas) - 1}"

    alto = e("and i64 %x, -4294967296")
    bajos = [e("zext i32 %a to i64"), e("zext i32 %b to i64")]
    # Valores con la misma mitad alta que x, una más, una menos… y una de las dos mitades bajas: LLVM junta las restas.
    v = []
    for d in (0, 1, -1, 2):
        base = e(f"add i64 {alto}, {d * 4294967296}") if d else alto
        v.append(e(f"or i64 {base}, {random.choice(bajos[:1] * 3 + bajos[1:])}"))
    distancias = []
    for _ in range(random.randint(2, 5)):
        p, q = random.sample(v, 2)
        c = e(f"icmp {random.choice(['ult', 'ugt', 'slt', 'uge'])} i64 {random.choice(['%x', p])}, {q}")
        if random.random() < 0.6:
            c2 = e(f"icmp {random.choice(['ult', 'eq', 'slt'])} i64 %x, {random.choice(v)}")
            c = e(f"{random.choice(['and', 'or'])} i1 {c}, {c2}")
        s = e(f"select i1 {c}, i64 {p}, i64 {q}")
        menor, r1, r2 = e(f"icmp ult i64 %x, {s}"), e(f"sub i64 {s}, %x"), e(f"sub i64 %x, {s}")
        distancias.append(e(f"select i1 {menor}, i64 {r1}, i64 {r2}"))
        v.append(s)
    r = distancias[0]
    for s in distancias[1:]:
        r = e(f"{random.choice(['xor', 'add'])} i64 {r}, {s}")
    return f"define internal i64 @f{n}(i64 %x, i32 %a, i32 %b) {{\n" + "\n".join(lineas) + f"\n  ret i64 {r}\n}}\n"


for n in range(N):
    print(funcion(n))
print(f"@funciones = constant [{N} x ptr] [" + ", ".join(f"ptr @f{n}" for n in range(N)) + "]")
print(f"@cuantas = constant i32 {N}")

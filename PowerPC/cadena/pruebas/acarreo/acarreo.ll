define i64 @f44(i64 %x, i32 %lo, i32 %lo2) {
  %z = zext i32 %lo to i64
  %z2 = zext i32 %lo2 to i64
  %h = and i64 %x, -4294967296
  %t1 = or disjoint i64 %h, %z
  %t2 = add i64 %h, 4294967296
  %t3 = or disjoint i64 %t2, %z
  %t4 = add i64 %h, -4294967296
  %t5 = or disjoint i64 %t4, %z2
  %t6 = add i64 %h, 8589934592
  %t7 = or disjoint i64 %t6, %z
  %t8 = icmp slt i64 %x, %t1
  %t9 = select i1 %t8, i64 %t7, i64 %t1
  %t10 = icmp ult i64 %x, %t9
  %t11 = sub i64 %t9, %x
  %t12 = sub i64 %x, %t9
  %t13 = select i1 %t10, i64 %t11, i64 %t12
  %t14 = icmp ugt i64 %x, %t9
  %t15 = select i1 %t14, i64 %t7, i64 %t9
  %t16 = icmp ult i64 %x, %t15
  %t17 = sub i64 %t15, %x
  %t18 = sub i64 %x, %t15
  %t19 = select i1 %t16, i64 %t17, i64 %t18
  %t20 = xor i64 %t13, %t19
  ret i64 %t20
}

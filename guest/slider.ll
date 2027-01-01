; ModuleID = 'oreslang-source'
source_filename = "oreslang-source"

define i64 @volume_min() {
entry:
  ret i64 -20
}

define i64 @volume_limit() {
entry:
  ret i64 60
}

define i64 @volume_action() {
entry:
  ret i64 1000
}

define i64 @volume_last_action() {
entry:
  ret i64 1100
}

define i64 @big_min() {
entry:
  ret i64 9007199254740993
}

define i64 @big_action() {
entry:
  ret i64 2000
}

define i64 @big_last_action() {
entry:
  ret i64 2010
}

define i64 @volume(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %state.read = load i64, ptr %state.slot, align 4
  br i1 false, label %rem.zero.trap, label %rem.ok

rem.zero.trap:                                    ; preds = %entry
  call void @llvm.trap()
  unreachable

rem.ok:                                           ; preds = %entry
  %srem = srem i64 %state.read, 1000
  %call = call i64 @volume_min()
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %srem, i64 %call)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %rem.ok
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %rem.ok
  ret i64 %add.value
}

define i64 @big(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %call = call i64 @big_min()
  %state.read = load i64, ptr %state.slot, align 4
  %0 = icmp eq i64 %state.read, -9223372036854775808
  %1 = and i1 %0, false
  %div.fault = or i1 false, %1
  br i1 %div.fault, label %div.trap, label %div.ok

div.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

div.ok:                                           ; preds = %entry
  %2 = select i1 %div.fault, i64 1, i64 1000
  %div = sdiv i64 %state.read, %2
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call, i64 %div)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %div.ok
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %div.ok
  ret i64 %add.value
}

define i64 @axp_guest_abi_major() {
entry:
  ret i64 1
}

define i64 @axp_guest_abi_minor() {
entry:
  ret i64 0
}

define i64 @axp_guest_init() {
entry:
  ret i64 20
}

define i64 @axp_guest_update(i64 %state, i64 %action) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %action.slot = alloca i64, align 8
  store i64 %action, ptr %action.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %action.read = load i64, ptr %action.slot, align 4
  %call = call i64 @volume_action()
  %cmp.ge.i1 = icmp sge i64 %action.read, %call
  %cmp.bool = zext i1 %cmp.ge.i1 to i64
  %logic.left.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %logic.left.i1, label %logic.rhs, label %logic.merge

exit.cleanup:                                     ; preds = %guard.next23, %add.ok, %sub.ok
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

logic.rhs:                                        ; preds = %entry
  %action.read1 = load i64, ptr %action.slot, align 4
  %call2 = call i64 @volume_last_action()
  %cmp.le.i1 = icmp sle i64 %action.read1, %call2
  %cmp.bool3 = zext i1 %cmp.le.i1 to i64
  %logic.right.i1 = icmp ne i64 %cmp.bool3, 0
  %logic.right.bool = zext i1 %logic.right.i1 to i64
  br label %logic.merge

logic.merge:                                      ; preds = %logic.rhs, %entry
  %logic.value = phi i64 [ 0, %entry ], [ %logic.right.bool, %logic.rhs ]
  %return.guard.cond.i1 = icmp ne i64 %logic.value, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

guard.return:                                     ; preds = %logic.merge
  %state.read = load i64, ptr %state.slot, align 4
  %action.read4 = load i64, ptr %action.slot, align 4
  %call5 = call i64 @volume_action()
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %action.read4, i64 %call5)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

guard.next:                                       ; preds = %logic.merge
  %action.read7 = load i64, ptr %action.slot, align 4
  %call8 = call i64 @big_action()
  %cmp.ge.i19 = icmp sge i64 %action.read7, %call8
  %cmp.bool10 = zext i1 %cmp.ge.i19 to i64
  %logic.left.i111 = icmp ne i64 %cmp.bool10, 0
  br i1 %logic.left.i111, label %logic.rhs12, label %logic.merge13

sub.trap:                                         ; preds = %guard.return
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.return
  %call6 = call i64 @set_volume(i64 %state.read, i64 %sub.value)
  store i64 %call6, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

logic.rhs12:                                      ; preds = %guard.next
  %action.read14 = load i64, ptr %action.slot, align 4
  %call15 = call i64 @big_last_action()
  %cmp.le.i116 = icmp sle i64 %action.read14, %call15
  %cmp.bool17 = zext i1 %cmp.le.i116 to i64
  %logic.right.i118 = icmp ne i64 %cmp.bool17, 0
  %logic.right.bool19 = zext i1 %logic.right.i118 to i64
  br label %logic.merge13

logic.merge13:                                    ; preds = %logic.rhs12, %guard.next
  %logic.value20 = phi i64 [ 0, %guard.next ], [ %logic.right.bool19, %logic.rhs12 ]
  %return.guard.cond.i121 = icmp ne i64 %logic.value20, 0
  br i1 %return.guard.cond.i121, label %guard.return22, label %guard.next23

guard.return22:                                   ; preds = %logic.merge13
  %state.read24 = load i64, ptr %state.slot, align 4
  br i1 false, label %rem.zero.trap, label %rem.ok

guard.next23:                                     ; preds = %logic.merge13
  %state.read32 = load i64, ptr %state.slot, align 4
  store i64 %state.read32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

rem.zero.trap:                                    ; preds = %guard.return22
  call void @llvm.trap()
  unreachable

rem.ok:                                           ; preds = %guard.return22
  %srem = srem i64 %state.read24, 1000
  %action.read25 = load i64, ptr %action.slot, align 4
  %call26 = call i64 @big_action()
  %sub.checked27 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %action.read25, i64 %call26)
  %sub.value28 = extractvalue { i64, i1 } %sub.checked27, 0
  %sub.overflow29 = extractvalue { i64, i1 } %sub.checked27, 1
  br i1 %sub.overflow29, label %sub.trap30, label %sub.ok31

sub.trap30:                                       ; preds = %rem.ok
  call void @llvm.trap()
  unreachable

sub.ok31:                                         ; preds = %rem.ok
  %mul.checked = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 1000, i64 %sub.value28)
  %mul.value = extractvalue { i64, i1 } %mul.checked, 0
  %mul.overflow = extractvalue { i64, i1 } %mul.checked, 1
  br i1 %mul.overflow, label %mul.trap, label %mul.ok

mul.trap:                                         ; preds = %sub.ok31
  call void @llvm.trap()
  unreachable

mul.ok:                                           ; preds = %sub.ok31
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %srem, i64 %mul.value)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %mul.ok
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %mul.ok
  store i64 %add.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @set_volume(i64 %state, i64 %steps) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %steps.slot = alloca i64, align 8
  store i64 %steps, ptr %steps.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %steps.read = load i64, ptr %steps.slot, align 4
  %call = call i64 @volume_min()
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %steps.read, i64 %call)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

exit.cleanup:                                     ; preds = %add.ok9, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

add.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %entry
  %call1 = call i64 @volume_limit()
  %cmp.gt.i1 = icmp sgt i64 %add.value, %call1
  %cmp.bool = zext i1 %cmp.gt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

guard.return:                                     ; preds = %add.ok
  %state.read = load i64, ptr %state.slot, align 4
  store i64 %state.read, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %add.ok
  %state.read2 = load i64, ptr %state.slot, align 4
  %state.read3 = load i64, ptr %state.slot, align 4
  br i1 false, label %rem.zero.trap, label %rem.ok

rem.zero.trap:                                    ; preds = %guard.next
  call void @llvm.trap()
  unreachable

rem.ok:                                           ; preds = %guard.next
  %srem = srem i64 %state.read3, 1000
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %state.read2, i64 %srem)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %rem.ok
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %rem.ok
  %steps.read4 = load i64, ptr %steps.slot, align 4
  %add.checked5 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %sub.value, i64 %steps.read4)
  %add.value6 = extractvalue { i64, i1 } %add.checked5, 0
  %add.overflow7 = extractvalue { i64, i1 } %add.checked5, 1
  br i1 %add.overflow7, label %add.trap8, label %add.ok9

add.trap8:                                        ; preds = %sub.ok
  call void @llvm.trap()
  unreachable

add.ok9:                                          ; preds = %sub.ok
  store i64 %add.value6, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_count(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  ret i64 4
}

define i64 @axp_guest_node_kind(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %node.read = load i64, ptr %node.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %node.read, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next6, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call = call i64 @__ores_module_1.column()
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %node.read1 = load i64, ptr %node.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %node.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  %call7 = call i64 @__ores_module_1.text()
  store i64 %call7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %call8 = call i64 @__ores_module_1.slider()
  store i64 %call8, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_parent(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %node.read = load i64, ptr %node.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %node.read, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call = call i64 @__ores_module_1.root_parent()
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_action(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %node.read = load i64, ptr %node.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %node.read, 2
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next6, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call = call i64 @volume_action()
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %node.read1 = load i64, ptr %node.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %node.read1, 3
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  %call7 = call i64 @big_action()
  store i64 %call7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @prefix_len() {
entry:
  %call = call i64 @__ores_module_2.volume_prefix()
  %call1 = call i64 @__ores_module_2.len(i64 %call)
  ret i64 %call1
}

define i64 @axp_guest_node_text_len(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %node.read = load i64, ptr %node.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %node.read, 1
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next18, %guard.return17, %guard.return7, %add.ok
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call = call i64 @prefix_len()
  %state.read = load i64, ptr %state.slot, align 4
  %call1 = call i64 @volume(i64 %state.read)
  %call2 = call i64 @__ores_module_1.dec_len(i64 %call1)
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call, i64 %call2)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

guard.next:                                       ; preds = %entry
  %node.read3 = load i64, ptr %node.slot, align 4
  %cmp.eq.i14 = icmp eq i64 %node.read3, 2
  %cmp.bool5 = zext i1 %cmp.eq.i14 to i64
  %return.guard.cond.i16 = icmp ne i64 %cmp.bool5, 0
  br i1 %return.guard.cond.i16, label %guard.return7, label %guard.next8

add.trap:                                         ; preds = %guard.return
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.return
  store i64 %add.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.return7:                                    ; preds = %guard.next
  %state.read9 = load i64, ptr %state.slot, align 4
  %call10 = call i64 @volume(i64 %state.read9)
  %call11 = call i64 @__ores_module_2.volume_range()
  %call12 = call i64 @slider_len(i64 %call10, i64 %call11)
  store i64 %call12, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next8:                                      ; preds = %guard.next
  %node.read13 = load i64, ptr %node.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %node.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next8
  %state.read19 = load i64, ptr %state.slot, align 4
  %call20 = call i64 @big(i64 %state.read19)
  %call21 = call i64 @__ores_module_2.big_range()
  %call22 = call i64 @slider_len(i64 %call20, i64 %call21)
  store i64 %call22, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next8
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_text_byte(i64 %state, i64 %node, i64 %pos) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %node.read = load i64, ptr %node.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %node.read, 1
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next7, %guard.return6, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @volume(i64 %state.read)
  %pos.read = load i64, ptr %pos.slot, align 4
  %call1 = call i64 @label_byte(i64 %call, i64 %pos.read)
  store i64 %call1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %node.read2 = load i64, ptr %node.slot, align 4
  %cmp.eq.i13 = icmp eq i64 %node.read2, 2
  %cmp.bool4 = zext i1 %cmp.eq.i13 to i64
  %return.guard.cond.i15 = icmp ne i64 %cmp.bool4, 0
  br i1 %return.guard.cond.i15, label %guard.return6, label %guard.next7

guard.return6:                                    ; preds = %guard.next
  %state.read8 = load i64, ptr %state.slot, align 4
  %call9 = call i64 @volume(i64 %state.read8)
  %call10 = call i64 @__ores_module_2.volume_range()
  %pos.read11 = load i64, ptr %pos.slot, align 4
  %call12 = call i64 @slider_byte(i64 %call9, i64 %call10, i64 %pos.read11)
  store i64 %call12, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next7:                                      ; preds = %guard.next
  %state.read13 = load i64, ptr %state.slot, align 4
  %call14 = call i64 @big(i64 %state.read13)
  %call15 = call i64 @__ores_module_2.big_range()
  %pos.read16 = load i64, ptr %pos.slot, align 4
  %call17 = call i64 @slider_byte(i64 %call14, i64 %call15, i64 %pos.read16)
  store i64 %call17, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @label_byte(i64 %value, i64 %pos) {
entry:
  %value.slot = alloca i64, align 8
  store i64 %value, ptr %value.slot, align 4
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %call = call i64 @prefix_len()
  %cmp.lt.i1 = icmp slt i64 %pos.read, %call
  %cmp.bool = zext i1 %cmp.lt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %sub.ok, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @__ores_module_2.volume_prefix()
  %pos.read2 = load i64, ptr %pos.slot, align 4
  %call3 = call i64 @__ores_module_2.byte(i64 %call1, i64 %pos.read2)
  store i64 %call3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %value.read = load i64, ptr %value.slot, align 4
  %pos.read4 = load i64, ptr %pos.slot, align 4
  %call5 = call i64 @prefix_len()
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %pos.read4, i64 %call5)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %guard.next
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.next
  %call6 = call i64 @__ores_module_1.dec_byte(i64 %value.read, i64 %sub.value)
  store i64 %call6, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @slider_len(i64 %value, i64 %range) {
entry:
  %value.slot = alloca i64, align 8
  store i64 %value, ptr %value.slot, align 4
  %range.slot = alloca i64, align 8
  store i64 %range, ptr %range.slot, align 4
  %value.read = load i64, ptr %value.slot, align 4
  %call = call i64 @__ores_module_1.dec_len(i64 %value.read)
  %range.read = load i64, ptr %range.slot, align 4
  %call1 = call i64 @__ores_module_2.len(i64 %range.read)
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call, i64 %call1)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %entry
  ret i64 %add.value
}

define i64 @slider_byte(i64 %value, i64 %range, i64 %pos) {
entry:
  %value.slot = alloca i64, align 8
  store i64 %value, ptr %value.slot, align 4
  %range.slot = alloca i64, align 8
  store i64 %range, ptr %range.slot, align 4
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %value.read = load i64, ptr %value.slot, align 4
  %call = call i64 @__ores_module_1.dec_len(i64 %value.read)
  %cmp.lt.i1 = icmp slt i64 %pos.read, %call
  %cmp.bool = zext i1 %cmp.lt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %sub.ok, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %value.read1 = load i64, ptr %value.slot, align 4
  %pos.read2 = load i64, ptr %pos.slot, align 4
  %call3 = call i64 @__ores_module_1.dec_byte(i64 %value.read1, i64 %pos.read2)
  store i64 %call3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %range.read = load i64, ptr %range.slot, align 4
  %pos.read4 = load i64, ptr %pos.slot, align 4
  %value.read5 = load i64, ptr %value.slot, align 4
  %call6 = call i64 @__ores_module_1.dec_len(i64 %value.read5)
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %pos.read4, i64 %call6)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %guard.next
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.next
  %call7 = call i64 @__ores_module_2.byte(i64 %range.read, i64 %sub.value)
  store i64 %call7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @__ores_module_1.column() {
entry:
  ret i64 1
}

define i64 @__ores_module_1.text() {
entry:
  ret i64 3
}

define i64 @__ores_module_1.slider() {
entry:
  ret i64 6
}

define i64 @__ores_module_1.root_parent() {
entry:
  ret i64 -1
}

define i64 @__ores_module_1.dec_len(i64 %v) {
entry:
  %v.slot = alloca i64, align 8
  store i64 %v, ptr %v.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %v.read = load i64, ptr %v.slot, align 4
  %cmp.lt.i1 = icmp slt i64 %v.read, 0
  %cmp.bool = zext i1 %cmp.lt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %add.ok
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %v.read1 = load i64, ptr %v.slot, align 4
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 0, i64 %v.read1)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

guard.next:                                       ; preds = %entry
  %v.read2 = load i64, ptr %v.slot, align 4
  %call3 = call i64 @__ores_module_1.digits_from(i64 %v.read2, i64 1, i64 10)
  store i64 %call3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

sub.trap:                                         ; preds = %guard.return
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.return
  %call = call i64 @__ores_module_1.digits_from(i64 %sub.value, i64 1, i64 10)
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 1, i64 %call)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %sub.ok
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %sub.ok
  store i64 %add.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @__ores_module_1.dec_byte(i64 %v, i64 %pos) {
entry:
  %v.slot = alloca i64, align 8
  store i64 %v, ptr %v.slot, align 4
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %v.read = load i64, ptr %v.slot, align 4
  %cmp.lt.i1 = icmp slt i64 %v.read, 0
  %cmp.bool = zext i1 %cmp.lt.i1 to i64
  %logic.left.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %logic.left.i1, label %logic.rhs, label %logic.merge

exit.cleanup:                                     ; preds = %guard.next7, %sub.ok14, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

logic.rhs:                                        ; preds = %entry
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 0
  %cmp.bool1 = zext i1 %cmp.eq.i1 to i64
  %logic.right.i1 = icmp ne i64 %cmp.bool1, 0
  %logic.right.bool = zext i1 %logic.right.i1 to i64
  br label %logic.merge

logic.merge:                                      ; preds = %logic.rhs, %entry
  %logic.value = phi i64 [ 0, %entry ], [ %logic.right.bool, %logic.rhs ]
  %return.guard.cond.i1 = icmp ne i64 %logic.value, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

guard.return:                                     ; preds = %logic.merge
  store i64 45, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %logic.merge
  %v.read2 = load i64, ptr %v.slot, align 4
  %cmp.lt.i13 = icmp slt i64 %v.read2, 0
  %cmp.bool4 = zext i1 %cmp.lt.i13 to i64
  %return.guard.cond.i15 = icmp ne i64 %cmp.bool4, 0
  br i1 %return.guard.cond.i15, label %guard.return6, label %guard.next7

guard.return6:                                    ; preds = %guard.next
  %v.read8 = load i64, ptr %v.slot, align 4
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 0, i64 %v.read8)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

guard.next7:                                      ; preds = %guard.next
  %v.read15 = load i64, ptr %v.slot, align 4
  %pos.read16 = load i64, ptr %pos.slot, align 4
  %call17 = call i64 @__ores_module_1.unsigned_byte(i64 %v.read15, i64 %pos.read16)
  store i64 %call17, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

sub.trap:                                         ; preds = %guard.return6
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.return6
  %pos.read9 = load i64, ptr %pos.slot, align 4
  %sub.checked10 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %pos.read9, i64 1)
  %sub.value11 = extractvalue { i64, i1 } %sub.checked10, 0
  %sub.overflow12 = extractvalue { i64, i1 } %sub.checked10, 1
  br i1 %sub.overflow12, label %sub.trap13, label %sub.ok14

sub.trap13:                                       ; preds = %sub.ok
  call void @llvm.trap()
  unreachable

sub.ok14:                                         ; preds = %sub.ok
  %call = call i64 @__ores_module_1.unsigned_byte(i64 %sub.value, i64 %sub.value11)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_1.unsigned_byte(i64 %v, i64 %pos) {
entry:
  %v.slot = alloca i64, align 8
  store i64 %v, ptr %v.slot, align 4
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %v.read = load i64, ptr %v.slot, align 4
  %v.read1 = load i64, ptr %v.slot, align 4
  %call = call i64 @__ores_module_1.digits_from(i64 %v.read1, i64 1, i64 10)
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %call, i64 1)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %entry
  %pos.read = load i64, ptr %pos.slot, align 4
  %sub.checked2 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %sub.value, i64 %pos.read)
  %sub.value3 = extractvalue { i64, i1 } %sub.checked2, 0
  %sub.overflow4 = extractvalue { i64, i1 } %sub.checked2, 1
  br i1 %sub.overflow4, label %sub.trap5, label %sub.ok6

sub.trap5:                                        ; preds = %sub.ok
  call void @llvm.trap()
  unreachable

sub.ok6:                                          ; preds = %sub.ok
  %call7 = call i64 @__ores_module_1.power_of_ten(i64 %sub.value3)
  %call8 = call i64 @__ores_module_1.digit(i64 %v.read, i64 %call7)
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 48, i64 %call8)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %sub.ok6
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %sub.ok6
  ret i64 %add.value
}

define internal i64 @__ores_module_1.digits_from(i64 %v, i64 %count, i64 %limit) {
entry:
  %v.slot = alloca i64, align 8
  store i64 %v, ptr %v.slot, align 4
  %count.slot = alloca i64, align 8
  store i64 %count, ptr %count.slot, align 4
  %limit.slot = alloca i64, align 8
  store i64 %limit, ptr %limit.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %v.read = load i64, ptr %v.slot, align 4
  %limit.read = load i64, ptr %limit.slot, align 4
  %cmp.lt.i1 = icmp slt i64 %v.read, %limit.read
  %cmp.bool = zext i1 %cmp.lt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %mul.ok, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %count.read = load i64, ptr %count.slot, align 4
  store i64 %count.read, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %v.read1 = load i64, ptr %v.slot, align 4
  %count.read2 = load i64, ptr %count.slot, align 4
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %count.read2, i64 1)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %guard.next
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.next
  %limit.read3 = load i64, ptr %limit.slot, align 4
  %mul.checked = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %limit.read3, i64 10)
  %mul.value = extractvalue { i64, i1 } %mul.checked, 0
  %mul.overflow = extractvalue { i64, i1 } %mul.checked, 1
  br i1 %mul.overflow, label %mul.trap, label %mul.ok

mul.trap:                                         ; preds = %add.ok
  call void @llvm.trap()
  unreachable

mul.ok:                                           ; preds = %add.ok
  %call = call i64 @__ores_module_1.digits_from(i64 %v.read1, i64 %add.value, i64 %mul.value)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_1.power_of_ten(i64 %exponent) {
entry:
  %exponent.slot = alloca i64, align 8
  store i64 %exponent, ptr %exponent.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %exponent.read = load i64, ptr %exponent.slot, align 4
  %cmp.le.i1 = icmp sle i64 %exponent.read, 0
  %cmp.bool = zext i1 %cmp.le.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %mul.ok, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %exponent.read1 = load i64, ptr %exponent.slot, align 4
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %exponent.read1, i64 1)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %guard.next
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.next
  %call = call i64 @__ores_module_1.power_of_ten(i64 %sub.value)
  %mul.checked = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 10, i64 %call)
  %mul.value = extractvalue { i64, i1 } %mul.checked, 0
  %mul.overflow = extractvalue { i64, i1 } %mul.checked, 1
  br i1 %mul.overflow, label %mul.trap, label %mul.ok

mul.trap:                                         ; preds = %sub.ok
  call void @llvm.trap()
  unreachable

mul.ok:                                           ; preds = %sub.ok
  store i64 %mul.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_1.digit(i64 %v, i64 %place) {
entry:
  %v.slot = alloca i64, align 8
  store i64 %v, ptr %v.slot, align 4
  %place.slot = alloca i64, align 8
  store i64 %place, ptr %place.slot, align 4
  %v.read = load i64, ptr %v.slot, align 4
  %place.read = load i64, ptr %place.slot, align 4
  %mul.checked = call { i64, i1 } @llvm.smul.with.overflow.i64(i64 %place.read, i64 10)
  %mul.value = extractvalue { i64, i1 } %mul.checked, 0
  %mul.overflow = extractvalue { i64, i1 } %mul.checked, 1
  br i1 %mul.overflow, label %mul.trap, label %mul.ok

mul.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

mul.ok:                                           ; preds = %entry
  %call = call i64 @__ores_module_1.strip_above(i64 %v.read, i64 %mul.value)
  %place.read1 = load i64, ptr %place.slot, align 4
  %call2 = call i64 @__ores_module_1.count_fits(i64 %call, i64 %place.read1, i64 0)
  ret i64 %call2
}

define internal i64 @__ores_module_1.strip_above(i64 %v, i64 %limit) {
entry:
  %v.slot = alloca i64, align 8
  store i64 %v, ptr %v.slot, align 4
  %limit.slot = alloca i64, align 8
  store i64 %limit, ptr %limit.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %v.read = load i64, ptr %v.slot, align 4
  %limit.read = load i64, ptr %limit.slot, align 4
  %cmp.lt.i1 = icmp slt i64 %v.read, %limit.read
  %cmp.bool = zext i1 %cmp.lt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %sub.ok, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %v.read1 = load i64, ptr %v.slot, align 4
  store i64 %v.read1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %v.read2 = load i64, ptr %v.slot, align 4
  %v.read3 = load i64, ptr %v.slot, align 4
  %limit.read4 = load i64, ptr %limit.slot, align 4
  %call = call i64 @__ores_module_1.largest_multiple(i64 %v.read3, i64 %limit.read4)
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %v.read2, i64 %call)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %guard.next
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.next
  %limit.read5 = load i64, ptr %limit.slot, align 4
  %call6 = call i64 @__ores_module_1.strip_above(i64 %sub.value, i64 %limit.read5)
  store i64 %call6, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_1.largest_multiple(i64 %v, i64 %step) {
entry:
  %v.slot = alloca i64, align 8
  store i64 %v, ptr %v.slot, align 4
  %step.slot = alloca i64, align 8
  store i64 %step, ptr %step.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %step.read = load i64, ptr %step.slot, align 4
  %step.read1 = load i64, ptr %step.slot, align 4
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %step.read, i64 %step.read1)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

exit.cleanup:                                     ; preds = %add.ok10, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

add.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %entry
  %v.read = load i64, ptr %v.slot, align 4
  %cmp.gt.i1 = icmp sgt i64 %add.value, %v.read
  %cmp.bool = zext i1 %cmp.gt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

guard.return:                                     ; preds = %add.ok
  %step.read2 = load i64, ptr %step.slot, align 4
  store i64 %step.read2, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %add.ok
  %v.read3 = load i64, ptr %v.slot, align 4
  %step.read4 = load i64, ptr %step.slot, align 4
  %step.read5 = load i64, ptr %step.slot, align 4
  %add.checked6 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %step.read4, i64 %step.read5)
  %add.value7 = extractvalue { i64, i1 } %add.checked6, 0
  %add.overflow8 = extractvalue { i64, i1 } %add.checked6, 1
  br i1 %add.overflow8, label %add.trap9, label %add.ok10

add.trap9:                                        ; preds = %guard.next
  call void @llvm.trap()
  unreachable

add.ok10:                                         ; preds = %guard.next
  %call = call i64 @__ores_module_1.largest_multiple(i64 %v.read3, i64 %add.value7)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_1.count_fits(i64 %v, i64 %place, i64 %count) {
entry:
  %v.slot = alloca i64, align 8
  store i64 %v, ptr %v.slot, align 4
  %place.slot = alloca i64, align 8
  store i64 %place, ptr %place.slot, align 4
  %count.slot = alloca i64, align 8
  store i64 %count, ptr %count.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %v.read = load i64, ptr %v.slot, align 4
  %place.read = load i64, ptr %place.slot, align 4
  %cmp.lt.i1 = icmp slt i64 %v.read, %place.read
  %cmp.bool = zext i1 %cmp.lt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %add.ok, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %count.read = load i64, ptr %count.slot, align 4
  store i64 %count.read, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %v.read1 = load i64, ptr %v.slot, align 4
  %place.read2 = load i64, ptr %place.slot, align 4
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %v.read1, i64 %place.read2)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %guard.next
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.next
  %place.read3 = load i64, ptr %place.slot, align 4
  %count.read4 = load i64, ptr %count.slot, align 4
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %count.read4, i64 1)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %sub.ok
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %sub.ok
  %call = call i64 @__ores_module_1.count_fits(i64 %sub.value, i64 %place.read3, i64 %add.value)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @__ores_module_2.volume_prefix() {
entry:
  ret i64 1
}

define i64 @__ores_module_2.volume_range() {
entry:
  ret i64 2
}

define i64 @__ores_module_2.big_range() {
entry:
  ret i64 3
}

define i64 @__ores_module_2.len(i64 %id) {
entry:
  %id.slot = alloca i64, align 8
  store i64 %id, ptr %id.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %id.read = load i64, ptr %id.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %id.read, 1
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next12, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 8, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %id.read1 = load i64, ptr %id.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %id.read1, 2
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %id.read7 = load i64, ptr %id.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %id.read7, 3
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 34, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @__ores_module_2.byte(i64 %id, i64 %pos) {
entry:
  %id.slot = alloca i64, align 8
  store i64 %id, ptr %id.slot, align 4
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %id.read = load i64, ptr %id.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %id.read, 1
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next14, %guard.return13, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %pos.read = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_1(i64 %pos.read)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %id.read1 = load i64, ptr %id.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %id.read1, 2
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %call8 = call i64 @__ores_module_2.text_2(i64 %pos.read7)
  store i64 %call8, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %id.read9 = load i64, ptr %id.slot, align 4
  %cmp.eq.i110 = icmp eq i64 %id.read9, 3
  %cmp.bool11 = zext i1 %cmp.eq.i110 to i64
  %return.guard.cond.i112 = icmp ne i64 %cmp.bool11, 0
  br i1 %return.guard.cond.i112, label %guard.return13, label %guard.next14

guard.return13:                                   ; preds = %guard.next6
  %pos.read15 = load i64, ptr %pos.slot, align 4
  %call16 = call i64 @__ores_module_2.text_3(i64 %pos.read15)
  store i64 %call16, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next14:                                     ; preds = %guard.next6
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_1(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 86, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 111, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 2
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 108, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 117, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 4
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 109, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 58, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_1_1(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_1_1(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 7
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_2(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 45, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 2
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 50, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 48, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 4
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 56, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 48, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_3(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 57, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 2
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 48, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 48, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 4
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 55, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 49, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 57, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_3_1(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_3_1(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 7
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 57, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 8
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 50, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 9
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 53, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 10
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 52, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 11
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 55, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 12
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 52, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 13
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 48, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_3_2(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_3_2(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 14
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 57, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 15
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 57, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 16
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 51, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 17
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 18
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 57, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 19
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 48, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 20
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 48, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_3_3(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_3_3(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 21
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 55, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 22
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 49, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 23
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 57, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 24
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 57, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 25
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 50, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 26
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 53, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 27
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 52, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_3_4(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_3_4(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 28
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next30, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 55, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 29
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 52, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 30
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 49, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 31
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 48, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 32
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 48, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 33
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 51, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #0

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64) #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #1

attributes #0 = { cold noreturn nounwind memory(inaccessiblemem: write) }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }

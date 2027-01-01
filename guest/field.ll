; ModuleID = 'oreslang-source'
source_filename = "oreslang-source"

define i64 @field_action() {
entry:
  ret i64 1000
}

define i64 @byte_count(i64 %state) {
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
  ret i64 %srem
}

define i64 @sent(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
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
  ret i64 %div
}

define i64 @role(i64 %state, i64 %node) {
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

exit.cleanup:                                     ; preds = %add.ok, %guard.return3, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @byte_count(i64 %state.read)
  %cmp.ge.i1 = icmp sge i64 %call, 3
  %cmp.bool1 = zext i1 %cmp.ge.i1 to i64
  %return.guard.cond.i12 = icmp ne i64 %cmp.bool1, 0
  br i1 %return.guard.cond.i12, label %guard.return3, label %guard.next4

guard.return3:                                    ; preds = %guard.next
  %node.read5 = load i64, ptr %node.slot, align 4
  store i64 %node.read5, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next4:                                      ; preds = %guard.next
  %node.read6 = load i64, ptr %node.slot, align 4
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %node.read6, i64 1)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %guard.next4
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.next4
  store i64 %add.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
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
  ret i64 0
}

define i64 @axp_guest_update(i64 %state, i64 %action) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %action.slot = alloca i64, align 8
  store i64 %action, ptr %action.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %action.read = load i64, ptr %action.slot, align 4
  %call = call i64 @field_action()
  %cmp.eq.i1 = icmp eq i64 %action.read, %call
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next18, %add.ok31, %add.ok, %sub.ok
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %state.read = load i64, ptr %state.slot, align 4
  %state.read1 = load i64, ptr %state.slot, align 4
  %call2 = call i64 @byte_count(i64 %state.read1)
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %state.read, i64 %call2)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

guard.next:                                       ; preds = %entry
  %call3 = call i64 @field_action()
  %action.read4 = load i64, ptr %action.slot, align 4
  %call5 = call i64 @__ores_module_1.field_byte(i64 %call3, i64 %action.read4)
  %cmp.gt.i1 = icmp sgt i64 %call5, 0
  %cmp.bool6 = zext i1 %cmp.gt.i1 to i64
  %return.guard.cond.i17 = icmp ne i64 %cmp.bool6, 0
  br i1 %return.guard.cond.i17, label %guard.return8, label %guard.next9

sub.trap:                                         ; preds = %guard.return
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.return
  store i64 %sub.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.return8:                                    ; preds = %guard.next
  %state.read10 = load i64, ptr %state.slot, align 4
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %state.read10, i64 1)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

guard.next9:                                      ; preds = %guard.next
  %action.read11 = load i64, ptr %action.slot, align 4
  %call12 = call i64 @field_action()
  %call13 = call i64 @__ores_module_1.field_enter(i64 %call12)
  %cmp.eq.i114 = icmp eq i64 %action.read11, %call13
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

add.trap:                                         ; preds = %guard.return8
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.return8
  store i64 %add.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.return17:                                   ; preds = %guard.next9
  %state.read19 = load i64, ptr %state.slot, align 4
  %state.read20 = load i64, ptr %state.slot, align 4
  %call21 = call i64 @byte_count(i64 %state.read20)
  %sub.checked22 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %state.read19, i64 %call21)
  %sub.value23 = extractvalue { i64, i1 } %sub.checked22, 0
  %sub.overflow24 = extractvalue { i64, i1 } %sub.checked22, 1
  br i1 %sub.overflow24, label %sub.trap25, label %sub.ok26

guard.next18:                                     ; preds = %guard.next9
  %state.read32 = load i64, ptr %state.slot, align 4
  store i64 %state.read32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

sub.trap25:                                       ; preds = %guard.return17
  call void @llvm.trap()
  unreachable

sub.ok26:                                         ; preds = %guard.return17
  %add.checked27 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %sub.value23, i64 1000)
  %add.value28 = extractvalue { i64, i1 } %add.checked27, 0
  %add.overflow29 = extractvalue { i64, i1 } %add.checked27, 1
  br i1 %add.overflow29, label %add.trap30, label %add.ok31

add.trap30:                                       ; preds = %sub.ok26
  call void @llvm.trap()
  unreachable

add.ok31:                                         ; preds = %sub.ok26
  store i64 %add.value28, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_count(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @byte_count(i64 %state.read)
  %cmp.ge.i1 = icmp sge i64 %call, 3
  %cmp.bool = zext i1 %cmp.ge.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  store i64 6, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_kind(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %node.read = load i64, ptr %node.slot, align 4
  %call = call i64 @role(i64 %state.read, i64 %node.read)
  %cmp.eq.i1 = icmp eq i64 %call, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next27, %guard.return26, %guard.return17, %guard.return8, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @__ores_module_1.column()
  store i64 %call1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %state.read2 = load i64, ptr %state.slot, align 4
  %node.read3 = load i64, ptr %node.slot, align 4
  %call4 = call i64 @role(i64 %state.read2, i64 %node.read3)
  %cmp.eq.i15 = icmp eq i64 %call4, 2
  %cmp.bool6 = zext i1 %cmp.eq.i15 to i64
  %return.guard.cond.i17 = icmp ne i64 %cmp.bool6, 0
  br i1 %return.guard.cond.i17, label %guard.return8, label %guard.next9

guard.return8:                                    ; preds = %guard.next
  %call10 = call i64 @__ores_module_1.row()
  store i64 %call10, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next9:                                      ; preds = %guard.next
  %state.read11 = load i64, ptr %state.slot, align 4
  %node.read12 = load i64, ptr %node.slot, align 4
  %call13 = call i64 @role(i64 %state.read11, i64 %node.read12)
  %cmp.eq.i114 = icmp eq i64 %call13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next9
  %call19 = call i64 @__ores_module_1.field()
  store i64 %call19, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next9
  %state.read20 = load i64, ptr %state.slot, align 4
  %node.read21 = load i64, ptr %node.slot, align 4
  %call22 = call i64 @role(i64 %state.read20, i64 %node.read21)
  %cmp.eq.i123 = icmp eq i64 %call22, 4
  %cmp.bool24 = zext i1 %cmp.eq.i123 to i64
  %return.guard.cond.i125 = icmp ne i64 %cmp.bool24, 0
  br i1 %return.guard.cond.i125, label %guard.return26, label %guard.next27

guard.return26:                                   ; preds = %guard.next18
  %call28 = call i64 @__ores_module_1.button()
  store i64 %call28, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next27:                                     ; preds = %guard.next18
  %call29 = call i64 @__ores_module_1.text()
  store i64 %call29, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_parent(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %node.read = load i64, ptr %node.slot, align 4
  %call = call i64 @role(i64 %state.read, i64 %node.read)
  %cmp.eq.i1 = icmp eq i64 %call, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next18, %sub.ok24, %sub.ok, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @__ores_module_1.root_parent()
  store i64 %call1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %state.read2 = load i64, ptr %state.slot, align 4
  %node.read3 = load i64, ptr %node.slot, align 4
  %call4 = call i64 @role(i64 %state.read2, i64 %node.read3)
  %cmp.eq.i15 = icmp eq i64 %call4, 3
  %cmp.bool6 = zext i1 %cmp.eq.i15 to i64
  %return.guard.cond.i17 = icmp ne i64 %cmp.bool6, 0
  br i1 %return.guard.cond.i17, label %guard.return8, label %guard.next9

guard.return8:                                    ; preds = %guard.next
  %node.read10 = load i64, ptr %node.slot, align 4
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %node.read10, i64 1)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

guard.next9:                                      ; preds = %guard.next
  %state.read11 = load i64, ptr %state.slot, align 4
  %node.read12 = load i64, ptr %node.slot, align 4
  %call13 = call i64 @role(i64 %state.read11, i64 %node.read12)
  %cmp.eq.i114 = icmp eq i64 %call13, 4
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

sub.trap:                                         ; preds = %guard.return8
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.return8
  store i64 %sub.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.return17:                                   ; preds = %guard.next9
  %node.read19 = load i64, ptr %node.slot, align 4
  %sub.checked20 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %node.read19, i64 2)
  %sub.value21 = extractvalue { i64, i1 } %sub.checked20, 0
  %sub.overflow22 = extractvalue { i64, i1 } %sub.checked20, 1
  br i1 %sub.overflow22, label %sub.trap23, label %sub.ok24

guard.next18:                                     ; preds = %guard.next9
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

sub.trap23:                                       ; preds = %guard.return17
  call void @llvm.trap()
  unreachable

sub.ok24:                                         ; preds = %guard.return17
  store i64 %sub.value21, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_action(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %node.read = load i64, ptr %node.slot, align 4
  %call = call i64 @role(i64 %state.read, i64 %node.read)
  %cmp.eq.i1 = icmp eq i64 %call, 3
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next9, %guard.return8, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @field_action()
  store i64 %call1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %state.read2 = load i64, ptr %state.slot, align 4
  %node.read3 = load i64, ptr %node.slot, align 4
  %call4 = call i64 @role(i64 %state.read2, i64 %node.read3)
  %cmp.eq.i15 = icmp eq i64 %call4, 4
  %cmp.bool6 = zext i1 %cmp.eq.i15 to i64
  %return.guard.cond.i17 = icmp ne i64 %cmp.bool6, 0
  br i1 %return.guard.cond.i17, label %guard.return8, label %guard.next9

guard.return8:                                    ; preds = %guard.next
  %call10 = call i64 @field_action()
  %call11 = call i64 @__ores_module_1.field_enter(i64 %call10)
  store i64 %call11, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next9:                                      ; preds = %guard.next
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @label_len() {
entry:
  %call = call i64 @__ores_module_2.field_label()
  %call1 = call i64 @__ores_module_2.len(i64 %call)
  ret i64 %call1
}

define i64 @hi_len() {
entry:
  %call = call i64 @__ores_module_2.hi()
  %call1 = call i64 @__ores_module_2.len(i64 %call)
  ret i64 %call1
}

define i64 @len_prefix_len() {
entry:
  %call = call i64 @__ores_module_2.len_prefix()
  %call1 = call i64 @__ores_module_2.len(i64 %call)
  ret i64 %call1
}

define i64 @sent_prefix_len() {
entry:
  %call = call i64 @__ores_module_2.sent_prefix()
  %call1 = call i64 @__ores_module_2.len(i64 %call)
  ret i64 %call1
}

define i64 @sent_start(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %call = call i64 @len_prefix_len()
  %state.read = load i64, ptr %state.slot, align 4
  %call1 = call i64 @byte_count(i64 %state.read)
  %call2 = call i64 @__ores_module_1.dec_len(i64 %call1)
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call, i64 %call2)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %entry
  ret i64 %add.value
}

define i64 @axp_guest_node_text_len(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %node.read = load i64, ptr %node.slot, align 4
  %call = call i64 @role(i64 %state.read, i64 %node.read)
  %cmp.eq.i1 = icmp eq i64 %call, 3
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next50, %add.ok66, %add.ok42, %guard.return18, %add.ok11
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @label_len()
  %state.read2 = load i64, ptr %state.slot, align 4
  %call3 = call i64 @sent(i64 %state.read2)
  %call4 = call i64 @__ores_module_1.dec_len(i64 %call3)
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call1, i64 %call4)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

guard.next:                                       ; preds = %entry
  %state.read12 = load i64, ptr %state.slot, align 4
  %node.read13 = load i64, ptr %node.slot, align 4
  %call14 = call i64 @role(i64 %state.read12, i64 %node.read13)
  %cmp.eq.i115 = icmp eq i64 %call14, 4
  %cmp.bool16 = zext i1 %cmp.eq.i115 to i64
  %return.guard.cond.i117 = icmp ne i64 %cmp.bool16, 0
  br i1 %return.guard.cond.i117, label %guard.return18, label %guard.next19

add.trap:                                         ; preds = %guard.return
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.return
  %call5 = call i64 @__ores_module_2.field_contents()
  %call6 = call i64 @__ores_module_2.len(i64 %call5)
  %add.checked7 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %add.value, i64 %call6)
  %add.value8 = extractvalue { i64, i1 } %add.checked7, 0
  %add.overflow9 = extractvalue { i64, i1 } %add.checked7, 1
  br i1 %add.overflow9, label %add.trap10, label %add.ok11

add.trap10:                                       ; preds = %add.ok
  call void @llvm.trap()
  unreachable

add.ok11:                                         ; preds = %add.ok
  store i64 %add.value8, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.return18:                                   ; preds = %guard.next
  %call20 = call i64 @__ores_module_2.send()
  %call21 = call i64 @__ores_module_2.len(i64 %call20)
  store i64 %call21, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next19:                                     ; preds = %guard.next
  %state.read22 = load i64, ptr %state.slot, align 4
  %node.read23 = load i64, ptr %node.slot, align 4
  %call24 = call i64 @role(i64 %state.read22, i64 %node.read23)
  %cmp.eq.i125 = icmp eq i64 %call24, 5
  %cmp.bool26 = zext i1 %cmp.eq.i125 to i64
  %return.guard.cond.i127 = icmp ne i64 %cmp.bool26, 0
  br i1 %return.guard.cond.i127, label %guard.return28, label %guard.next29

guard.return28:                                   ; preds = %guard.next19
  %call30 = call i64 @hi_len()
  %add.checked31 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call30, i64 1)
  %add.value32 = extractvalue { i64, i1 } %add.checked31, 0
  %add.overflow33 = extractvalue { i64, i1 } %add.checked31, 1
  br i1 %add.overflow33, label %add.trap34, label %add.ok35

guard.next29:                                     ; preds = %guard.next19
  %state.read43 = load i64, ptr %state.slot, align 4
  %node.read44 = load i64, ptr %node.slot, align 4
  %call45 = call i64 @role(i64 %state.read43, i64 %node.read44)
  %cmp.eq.i146 = icmp eq i64 %call45, 6
  %cmp.bool47 = zext i1 %cmp.eq.i146 to i64
  %return.guard.cond.i148 = icmp ne i64 %cmp.bool47, 0
  br i1 %return.guard.cond.i148, label %guard.return49, label %guard.next50

add.trap34:                                       ; preds = %guard.return28
  call void @llvm.trap()
  unreachable

add.ok35:                                         ; preds = %guard.return28
  %call36 = call i64 @__ores_module_2.mark()
  %call37 = call i64 @__ores_module_2.len(i64 %call36)
  %add.checked38 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %add.value32, i64 %call37)
  %add.value39 = extractvalue { i64, i1 } %add.checked38, 0
  %add.overflow40 = extractvalue { i64, i1 } %add.checked38, 1
  br i1 %add.overflow40, label %add.trap41, label %add.ok42

add.trap41:                                       ; preds = %add.ok35
  call void @llvm.trap()
  unreachable

add.ok42:                                         ; preds = %add.ok35
  store i64 %add.value39, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.return49:                                   ; preds = %guard.next29
  %state.read51 = load i64, ptr %state.slot, align 4
  %call52 = call i64 @sent_start(i64 %state.read51)
  %call53 = call i64 @sent_prefix_len()
  %add.checked54 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call52, i64 %call53)
  %add.value55 = extractvalue { i64, i1 } %add.checked54, 0
  %add.overflow56 = extractvalue { i64, i1 } %add.checked54, 1
  br i1 %add.overflow56, label %add.trap57, label %add.ok58

guard.next50:                                     ; preds = %guard.next29
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

add.trap57:                                       ; preds = %guard.return49
  call void @llvm.trap()
  unreachable

add.ok58:                                         ; preds = %guard.return49
  %state.read59 = load i64, ptr %state.slot, align 4
  %call60 = call i64 @sent(i64 %state.read59)
  %call61 = call i64 @__ores_module_1.dec_len(i64 %call60)
  %add.checked62 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %add.value55, i64 %call61)
  %add.value63 = extractvalue { i64, i1 } %add.checked62, 0
  %add.overflow64 = extractvalue { i64, i1 } %add.checked62, 1
  br i1 %add.overflow64, label %add.trap65, label %add.ok66

add.trap65:                                       ; preds = %add.ok58
  call void @llvm.trap()
  unreachable

add.ok66:                                         ; preds = %add.ok58
  store i64 %add.value63, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @field_node_byte(i64 %state, i64 %pos) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %call = call i64 @label_len()
  %cmp.lt.i1 = icmp slt i64 %pos.read, %call
  %cmp.bool = zext i1 %cmp.lt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %sub.ok33, %sub.ok, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @__ores_module_2.field_label()
  %pos.read2 = load i64, ptr %pos.slot, align 4
  %call3 = call i64 @__ores_module_2.byte(i64 %call1, i64 %pos.read2)
  store i64 %call3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read4 = load i64, ptr %pos.slot, align 4
  %call5 = call i64 @label_len()
  %state.read = load i64, ptr %state.slot, align 4
  %call6 = call i64 @sent(i64 %state.read)
  %call7 = call i64 @__ores_module_1.dec_len(i64 %call6)
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call5, i64 %call7)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %guard.next
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.next
  %cmp.lt.i18 = icmp slt i64 %pos.read4, %add.value
  %cmp.bool9 = zext i1 %cmp.lt.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %add.ok
  %state.read13 = load i64, ptr %state.slot, align 4
  %call14 = call i64 @sent(i64 %state.read13)
  %pos.read15 = load i64, ptr %pos.slot, align 4
  %call16 = call i64 @label_len()
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %pos.read15, i64 %call16)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

guard.next12:                                     ; preds = %add.ok
  %call18 = call i64 @__ores_module_2.field_contents()
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %call20 = call i64 @label_len()
  %sub.checked21 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %pos.read19, i64 %call20)
  %sub.value22 = extractvalue { i64, i1 } %sub.checked21, 0
  %sub.overflow23 = extractvalue { i64, i1 } %sub.checked21, 1
  br i1 %sub.overflow23, label %sub.trap24, label %sub.ok25

sub.trap:                                         ; preds = %guard.return11
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.return11
  %call17 = call i64 @__ores_module_1.dec_byte(i64 %call14, i64 %sub.value)
  store i64 %call17, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

sub.trap24:                                       ; preds = %guard.next12
  call void @llvm.trap()
  unreachable

sub.ok25:                                         ; preds = %guard.next12
  %state.read26 = load i64, ptr %state.slot, align 4
  %call27 = call i64 @sent(i64 %state.read26)
  %call28 = call i64 @__ores_module_1.dec_len(i64 %call27)
  %sub.checked29 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %sub.value22, i64 %call28)
  %sub.value30 = extractvalue { i64, i1 } %sub.checked29, 0
  %sub.overflow31 = extractvalue { i64, i1 } %sub.checked29, 1
  br i1 %sub.overflow31, label %sub.trap32, label %sub.ok33

sub.trap32:                                       ; preds = %sub.ok25
  call void @llvm.trap()
  unreachable

sub.ok33:                                         ; preds = %sub.ok25
  %call34 = call i64 @__ores_module_2.byte(i64 %call18, i64 %sub.value30)
  store i64 %call34, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @greeting_byte(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %call = call i64 @hi_len()
  %cmp.lt.i1 = icmp slt i64 %pos.read, %call
  %cmp.bool = zext i1 %cmp.lt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %sub.ok19, %guard.return8, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @__ores_module_2.hi()
  %pos.read2 = load i64, ptr %pos.slot, align 4
  %call3 = call i64 @__ores_module_2.byte(i64 %call1, i64 %pos.read2)
  store i64 %call3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read4 = load i64, ptr %pos.slot, align 4
  %call5 = call i64 @hi_len()
  %cmp.eq.i1 = icmp eq i64 %pos.read4, %call5
  %cmp.bool6 = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i17 = icmp ne i64 %cmp.bool6, 0
  br i1 %return.guard.cond.i17, label %guard.return8, label %guard.next9

guard.return8:                                    ; preds = %guard.next
  %call10 = call i64 @field_action()
  %call11 = call i64 @__ores_module_1.field_text(i64 %call10)
  store i64 %call11, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next9:                                      ; preds = %guard.next
  %call12 = call i64 @__ores_module_2.mark()
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %call14 = call i64 @hi_len()
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %pos.read13, i64 %call14)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %guard.next9
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.next9
  %sub.checked15 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %sub.value, i64 1)
  %sub.value16 = extractvalue { i64, i1 } %sub.checked15, 0
  %sub.overflow17 = extractvalue { i64, i1 } %sub.checked15, 1
  br i1 %sub.overflow17, label %sub.trap18, label %sub.ok19

sub.trap18:                                       ; preds = %sub.ok
  call void @llvm.trap()
  unreachable

sub.ok19:                                         ; preds = %sub.ok
  %call20 = call i64 @__ores_module_2.byte(i64 %call12, i64 %sub.value16)
  store i64 %call20, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @status_byte(i64 %state, i64 %pos) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %call = call i64 @len_prefix_len()
  %cmp.lt.i1 = icmp slt i64 %pos.read, %call
  %cmp.bool = zext i1 %cmp.lt.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %sub.ok50, %sub.ok33, %sub.ok, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @__ores_module_2.len_prefix()
  %pos.read2 = load i64, ptr %pos.slot, align 4
  %call3 = call i64 @__ores_module_2.byte(i64 %call1, i64 %pos.read2)
  store i64 %call3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read4 = load i64, ptr %pos.slot, align 4
  %state.read = load i64, ptr %state.slot, align 4
  %call5 = call i64 @sent_start(i64 %state.read)
  %cmp.lt.i16 = icmp slt i64 %pos.read4, %call5
  %cmp.bool7 = zext i1 %cmp.lt.i16 to i64
  %return.guard.cond.i18 = icmp ne i64 %cmp.bool7, 0
  br i1 %return.guard.cond.i18, label %guard.return9, label %guard.next10

guard.return9:                                    ; preds = %guard.next
  %state.read11 = load i64, ptr %state.slot, align 4
  %call12 = call i64 @byte_count(i64 %state.read11)
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %call14 = call i64 @len_prefix_len()
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %pos.read13, i64 %call14)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

guard.next10:                                     ; preds = %guard.next
  %pos.read16 = load i64, ptr %pos.slot, align 4
  %state.read17 = load i64, ptr %state.slot, align 4
  %call18 = call i64 @sent_start(i64 %state.read17)
  %call19 = call i64 @sent_prefix_len()
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call18, i64 %call19)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

sub.trap:                                         ; preds = %guard.return9
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.return9
  %call15 = call i64 @__ores_module_1.dec_byte(i64 %call12, i64 %sub.value)
  store i64 %call15, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

add.trap:                                         ; preds = %guard.next10
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.next10
  %cmp.lt.i120 = icmp slt i64 %pos.read16, %add.value
  %cmp.bool21 = zext i1 %cmp.lt.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %add.ok
  %call25 = call i64 @__ores_module_2.sent_prefix()
  %pos.read26 = load i64, ptr %pos.slot, align 4
  %state.read27 = load i64, ptr %state.slot, align 4
  %call28 = call i64 @sent_start(i64 %state.read27)
  %sub.checked29 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %pos.read26, i64 %call28)
  %sub.value30 = extractvalue { i64, i1 } %sub.checked29, 0
  %sub.overflow31 = extractvalue { i64, i1 } %sub.checked29, 1
  br i1 %sub.overflow31, label %sub.trap32, label %sub.ok33

guard.next24:                                     ; preds = %add.ok
  %state.read35 = load i64, ptr %state.slot, align 4
  %call36 = call i64 @sent(i64 %state.read35)
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %state.read38 = load i64, ptr %state.slot, align 4
  %call39 = call i64 @sent_start(i64 %state.read38)
  %sub.checked40 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %pos.read37, i64 %call39)
  %sub.value41 = extractvalue { i64, i1 } %sub.checked40, 0
  %sub.overflow42 = extractvalue { i64, i1 } %sub.checked40, 1
  br i1 %sub.overflow42, label %sub.trap43, label %sub.ok44

sub.trap32:                                       ; preds = %guard.return23
  call void @llvm.trap()
  unreachable

sub.ok33:                                         ; preds = %guard.return23
  %call34 = call i64 @__ores_module_2.byte(i64 %call25, i64 %sub.value30)
  store i64 %call34, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

sub.trap43:                                       ; preds = %guard.next24
  call void @llvm.trap()
  unreachable

sub.ok44:                                         ; preds = %guard.next24
  %call45 = call i64 @sent_prefix_len()
  %sub.checked46 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %sub.value41, i64 %call45)
  %sub.value47 = extractvalue { i64, i1 } %sub.checked46, 0
  %sub.overflow48 = extractvalue { i64, i1 } %sub.checked46, 1
  br i1 %sub.overflow48, label %sub.trap49, label %sub.ok50

sub.trap49:                                       ; preds = %sub.ok44
  call void @llvm.trap()
  unreachable

sub.ok50:                                         ; preds = %sub.ok44
  %call51 = call i64 @__ores_module_1.dec_byte(i64 %call36, i64 %sub.value47)
  store i64 %call51, ptr %return.snapshot.slot, align 4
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
  %state.read = load i64, ptr %state.slot, align 4
  %node.read = load i64, ptr %node.slot, align 4
  %call = call i64 @role(i64 %state.read, i64 %node.read)
  %cmp.eq.i1 = icmp eq i64 %call, 3
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next21, %guard.return20, %guard.return9, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %state.read1 = load i64, ptr %state.slot, align 4
  %pos.read = load i64, ptr %pos.slot, align 4
  %call2 = call i64 @field_node_byte(i64 %state.read1, i64 %pos.read)
  store i64 %call2, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %state.read3 = load i64, ptr %state.slot, align 4
  %node.read4 = load i64, ptr %node.slot, align 4
  %call5 = call i64 @role(i64 %state.read3, i64 %node.read4)
  %cmp.eq.i16 = icmp eq i64 %call5, 4
  %cmp.bool7 = zext i1 %cmp.eq.i16 to i64
  %return.guard.cond.i18 = icmp ne i64 %cmp.bool7, 0
  br i1 %return.guard.cond.i18, label %guard.return9, label %guard.next10

guard.return9:                                    ; preds = %guard.next
  %call11 = call i64 @__ores_module_2.send()
  %pos.read12 = load i64, ptr %pos.slot, align 4
  %call13 = call i64 @__ores_module_2.byte(i64 %call11, i64 %pos.read12)
  store i64 %call13, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next10:                                     ; preds = %guard.next
  %state.read14 = load i64, ptr %state.slot, align 4
  %node.read15 = load i64, ptr %node.slot, align 4
  %call16 = call i64 @role(i64 %state.read14, i64 %node.read15)
  %cmp.eq.i117 = icmp eq i64 %call16, 5
  %cmp.bool18 = zext i1 %cmp.eq.i117 to i64
  %return.guard.cond.i119 = icmp ne i64 %cmp.bool18, 0
  br i1 %return.guard.cond.i119, label %guard.return20, label %guard.next21

guard.return20:                                   ; preds = %guard.next10
  %pos.read22 = load i64, ptr %pos.slot, align 4
  %call23 = call i64 @greeting_byte(i64 %pos.read22)
  store i64 %call23, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next21:                                     ; preds = %guard.next10
  %state.read24 = load i64, ptr %state.slot, align 4
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %call26 = call i64 @status_byte(i64 %state.read24, i64 %pos.read25)
  store i64 %call26, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @__ores_module_1.column() {
entry:
  ret i64 1
}

define i64 @__ores_module_1.row() {
entry:
  ret i64 2
}

define i64 @__ores_module_1.text() {
entry:
  ret i64 3
}

define i64 @__ores_module_1.button() {
entry:
  ret i64 4
}

define i64 @__ores_module_1.field() {
entry:
  ret i64 7
}

define i64 @__ores_module_1.field_byte(i64 %field, i64 %action) {
entry:
  %field.slot = alloca i64, align 8
  store i64 %field, ptr %field.slot, align 4
  %action.slot = alloca i64, align 8
  store i64 %action, ptr %action.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %action.read = load i64, ptr %action.slot, align 4
  %field.read = load i64, ptr %field.slot, align 4
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %field.read, i64 1)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

exit.cleanup:                                     ; preds = %sub.ok18, %guard.return10, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

add.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %entry
  %cmp.le.i1 = icmp sle i64 %action.read, %add.value
  %cmp.bool = zext i1 %cmp.le.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

guard.return:                                     ; preds = %add.ok
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %add.ok
  %action.read1 = load i64, ptr %action.slot, align 4
  %field.read2 = load i64, ptr %field.slot, align 4
  %add.checked3 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %field.read2, i64 256)
  %add.value4 = extractvalue { i64, i1 } %add.checked3, 0
  %add.overflow5 = extractvalue { i64, i1 } %add.checked3, 1
  br i1 %add.overflow5, label %add.trap6, label %add.ok7

add.trap6:                                        ; preds = %guard.next
  call void @llvm.trap()
  unreachable

add.ok7:                                          ; preds = %guard.next
  %cmp.gt.i1 = icmp sgt i64 %action.read1, %add.value4
  %cmp.bool8 = zext i1 %cmp.gt.i1 to i64
  %return.guard.cond.i19 = icmp ne i64 %cmp.bool8, 0
  br i1 %return.guard.cond.i19, label %guard.return10, label %guard.next11

guard.return10:                                   ; preds = %add.ok7
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next11:                                     ; preds = %add.ok7
  %action.read12 = load i64, ptr %action.slot, align 4
  %field.read13 = load i64, ptr %field.slot, align 4
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %action.read12, i64 %field.read13)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %guard.next11
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.next11
  %sub.checked14 = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %sub.value, i64 1)
  %sub.value15 = extractvalue { i64, i1 } %sub.checked14, 0
  %sub.overflow16 = extractvalue { i64, i1 } %sub.checked14, 1
  br i1 %sub.overflow16, label %sub.trap17, label %sub.ok18

sub.trap17:                                       ; preds = %sub.ok
  call void @llvm.trap()
  unreachable

sub.ok18:                                         ; preds = %sub.ok
  store i64 %sub.value15, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @__ores_module_1.field_enter(i64 %field) {
entry:
  %field.slot = alloca i64, align 8
  store i64 %field, ptr %field.slot, align 4
  %field.read = load i64, ptr %field.slot, align 4
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %field.read, i64 258)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

add.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %entry
  ret i64 %add.value
}

define i64 @__ores_module_1.field_text(i64 %field) {
entry:
  %field.slot = alloca i64, align 8
  store i64 %field, ptr %field.slot, align 4
  %field.read = load i64, ptr %field.slot, align 4
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 0, i64 %field.read)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %entry
  ret i64 %sub.value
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

define i64 @__ores_module_2.field_label() {
entry:
  ret i64 1
}

define i64 @__ores_module_2.field_contents() {
entry:
  ret i64 2
}

define i64 @__ores_module_2.send() {
entry:
  ret i64 3
}

define i64 @__ores_module_2.hi() {
entry:
  ret i64 4
}

define i64 @__ores_module_2.mark() {
entry:
  ret i64 5
}

define i64 @__ores_module_2.len_prefix() {
entry:
  ret i64 6
}

define i64 @__ores_module_2.sent_prefix() {
entry:
  ret i64 7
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

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 10, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %id.read1 = load i64, ptr %id.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %id.read1, 2
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %id.read7 = load i64, ptr %id.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %id.read7, 3
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 4, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %id.read13 = load i64, ptr %id.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %id.read13, 4
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %id.read19 = load i64, ptr %id.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %id.read19, 5
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %id.read25 = load i64, ptr %id.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %id.read25, 6
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 4, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %id.read31 = load i64, ptr %id.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %id.read31, 7
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 6, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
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

exit.cleanup:                                     ; preds = %guard.next46, %guard.return45, %guard.return37, %guard.return29, %guard.return21, %guard.return13, %guard.return5, %guard.return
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
  %id.read17 = load i64, ptr %id.slot, align 4
  %cmp.eq.i118 = icmp eq i64 %id.read17, 4
  %cmp.bool19 = zext i1 %cmp.eq.i118 to i64
  %return.guard.cond.i120 = icmp ne i64 %cmp.bool19, 0
  br i1 %return.guard.cond.i120, label %guard.return21, label %guard.next22

guard.return21:                                   ; preds = %guard.next14
  %pos.read23 = load i64, ptr %pos.slot, align 4
  %call24 = call i64 @__ores_module_2.text_4(i64 %pos.read23)
  store i64 %call24, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next22:                                     ; preds = %guard.next14
  %id.read25 = load i64, ptr %id.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %id.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next22
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %call32 = call i64 @__ores_module_2.text_5(i64 %pos.read31)
  store i64 %call32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next22
  %id.read33 = load i64, ptr %id.slot, align 4
  %cmp.eq.i134 = icmp eq i64 %id.read33, 6
  %cmp.bool35 = zext i1 %cmp.eq.i134 to i64
  %return.guard.cond.i136 = icmp ne i64 %cmp.bool35, 0
  br i1 %return.guard.cond.i136, label %guard.return37, label %guard.next38

guard.return37:                                   ; preds = %guard.next30
  %pos.read39 = load i64, ptr %pos.slot, align 4
  %call40 = call i64 @__ores_module_2.text_6(i64 %pos.read39)
  store i64 %call40, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next38:                                     ; preds = %guard.next30
  %id.read41 = load i64, ptr %id.slot, align 4
  %cmp.eq.i142 = icmp eq i64 %id.read41, 7
  %cmp.bool43 = zext i1 %cmp.eq.i142 to i64
  %return.guard.cond.i144 = icmp ne i64 %cmp.bool43, 0
  br i1 %return.guard.cond.i144, label %guard.return45, label %guard.next46

guard.return45:                                   ; preds = %guard.next38
  %pos.read47 = load i64, ptr %pos.slot, align 4
  %call48 = call i64 @__ores_module_2.text_7(i64 %pos.read47)
  store i64 %call48, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next46:                                     ; preds = %guard.next38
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
  store i64 89, ptr %return.snapshot.slot, align 4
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
  store i64 117, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 114, ptr %return.snapshot.slot, align 4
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
  store i64 110, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 97, ptr %return.snapshot.slot, align 4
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

exit.cleanup:                                     ; preds = %guard.next12, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 109, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 8
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 9
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 10, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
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

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 10, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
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

exit.cleanup:                                     ; preds = %guard.next18, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 83, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 2
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 110, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 100, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_4(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next12, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 72, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 105, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 2
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_5(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 33, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_6(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next18, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 108, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 2
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 110, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 61, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_7(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 0
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next30, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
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
  store i64 115, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 2
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 110, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 4
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 116, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 61, ptr %return.snapshot.slot, align 4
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

; ModuleID = 'oreslang-source'
source_filename = "oreslang-source"

define i64 @switch_action() {
entry:
  ret i64 1
}

define i64 @lock_action() {
entry:
  ret i64 2
}

define i64 @is_locked(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %state.read = load i64, ptr %state.slot, align 4
  %cmp.ge.i1 = icmp sge i64 %state.read, 2
  %cmp.bool = zext i1 %cmp.ge.i1 to i64
  ret i64 %cmp.bool
}

define i64 @is_dark(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %state.read = load i64, ptr %state.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %state.read, 1
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %logic.left.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %logic.left.i1, label %logic.merge, label %logic.rhs

logic.rhs:                                        ; preds = %entry
  %state.read1 = load i64, ptr %state.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %state.read1, 3
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %logic.right.i1 = icmp ne i64 %cmp.bool3, 0
  %logic.right.bool = zext i1 %logic.right.i1 to i64
  br label %logic.merge

logic.merge:                                      ; preds = %logic.rhs, %entry
  %logic.value = phi i64 [ 1, %entry ], [ %logic.right.bool, %logic.rhs ]
  ret i64 %logic.value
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
  %call = call i64 @switch_action()
  %cmp.eq.i1 = icmp eq i64 %action.read, %call
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next8, %guard.return7, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %state.read = load i64, ptr %state.slot, align 4
  %call1 = call i64 @toggle_dark(i64 %state.read)
  store i64 %call1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %action.read2 = load i64, ptr %action.slot, align 4
  %call3 = call i64 @lock_action()
  %cmp.eq.i14 = icmp eq i64 %action.read2, %call3
  %cmp.bool5 = zext i1 %cmp.eq.i14 to i64
  %return.guard.cond.i16 = icmp ne i64 %cmp.bool5, 0
  br i1 %return.guard.cond.i16, label %guard.return7, label %guard.next8

guard.return7:                                    ; preds = %guard.next
  %state.read9 = load i64, ptr %state.slot, align 4
  %call10 = call i64 @toggle_lock(i64 %state.read9)
  store i64 %call10, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next8:                                      ; preds = %guard.next
  %state.read11 = load i64, ptr %state.slot, align 4
  store i64 %state.read11, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @toggle_dark(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @is_locked(i64 %state.read)
  %return.guard.cond.i1 = icmp ne i64 %call, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %add.ok, %sub.ok, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %state.read1 = load i64, ptr %state.slot, align 4
  store i64 %state.read1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %state.read2 = load i64, ptr %state.slot, align 4
  %call3 = call i64 @is_dark(i64 %state.read2)
  %return.guard.cond.i14 = icmp ne i64 %call3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  %state.read7 = load i64, ptr %state.slot, align 4
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %state.read7, i64 1)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

guard.next6:                                      ; preds = %guard.next
  %state.read8 = load i64, ptr %state.slot, align 4
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %state.read8, i64 1)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

sub.trap:                                         ; preds = %guard.return5
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.return5
  store i64 %sub.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

add.trap:                                         ; preds = %guard.next6
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.next6
  store i64 %add.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @toggle_lock(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @is_locked(i64 %state.read)
  %return.guard.cond.i1 = icmp ne i64 %call, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %add.ok, %sub.ok
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %state.read1 = load i64, ptr %state.slot, align 4
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %state.read1, i64 2)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

guard.next:                                       ; preds = %entry
  %state.read2 = load i64, ptr %state.slot, align 4
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %state.read2, i64 2)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

sub.trap:                                         ; preds = %guard.return
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.return
  store i64 %sub.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

add.trap:                                         ; preds = %guard.next
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.next
  store i64 %add.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_count(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  ret i64 6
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

exit.cleanup:                                     ; preds = %guard.next20, %guard.return19, %guard.return12, %guard.return5, %guard.return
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
  %call7 = call i64 @__ores_module_1.row()
  store i64 %call7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %node.read8 = load i64, ptr %node.slot, align 4
  %cmp.eq.i19 = icmp eq i64 %node.read8, 3
  %cmp.bool10 = zext i1 %cmp.eq.i19 to i64
  %return.guard.cond.i111 = icmp ne i64 %cmp.bool10, 0
  br i1 %return.guard.cond.i111, label %guard.return12, label %guard.next13

guard.return12:                                   ; preds = %guard.next6
  %call14 = call i64 @__ores_module_1.toggle()
  store i64 %call14, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next13:                                     ; preds = %guard.next6
  %node.read15 = load i64, ptr %node.slot, align 4
  %cmp.eq.i116 = icmp eq i64 %node.read15, 5
  %cmp.bool17 = zext i1 %cmp.eq.i116 to i64
  %return.guard.cond.i118 = icmp ne i64 %cmp.bool17, 0
  br i1 %return.guard.cond.i118, label %guard.return19, label %guard.next20

guard.return19:                                   ; preds = %guard.next13
  %call21 = call i64 @__ores_module_1.button()
  store i64 %call21, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next20:                                     ; preds = %guard.next13
  %call22 = call i64 @__ores_module_1.text()
  store i64 %call22, ptr %return.snapshot.slot, align 4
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

exit.cleanup:                                     ; preds = %guard.next9, %guard.return8, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call = call i64 @__ores_module_1.root_parent()
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %node.read1 = load i64, ptr %node.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %node.read1, 2
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %logic.left.i1 = icmp ne i64 %cmp.bool3, 0
  br i1 %logic.left.i1, label %logic.merge, label %logic.rhs

logic.rhs:                                        ; preds = %guard.next
  %node.read4 = load i64, ptr %node.slot, align 4
  %cmp.eq.i15 = icmp eq i64 %node.read4, 3
  %cmp.bool6 = zext i1 %cmp.eq.i15 to i64
  %logic.right.i1 = icmp ne i64 %cmp.bool6, 0
  %logic.right.bool = zext i1 %logic.right.i1 to i64
  br label %logic.merge

logic.merge:                                      ; preds = %logic.rhs, %guard.next
  %logic.value = phi i64 [ 1, %guard.next ], [ %logic.right.bool, %logic.rhs ]
  %return.guard.cond.i17 = icmp ne i64 %logic.value, 0
  br i1 %return.guard.cond.i17, label %guard.return8, label %guard.next9

guard.return8:                                    ; preds = %logic.merge
  store i64 1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next9:                                      ; preds = %logic.merge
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
  %cmp.eq.i1 = icmp eq i64 %node.read, 3
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next6, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call = call i64 @switch_action()
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %node.read1 = load i64, ptr %node.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %node.read1, 5
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  %call7 = call i64 @lock_action()
  store i64 %call7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @node_string(i64 %state, i64 %node) {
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

exit.cleanup:                                     ; preds = %guard.next21, %guard.return20, %guard.return12, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call = call i64 @__ores_module_2.dark_mode()
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %node.read1 = load i64, ptr %node.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %node.read1, 3
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  %state.read = load i64, ptr %state.slot, align 4
  %call7 = call i64 @switch_string(i64 %state.read)
  store i64 %call7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %node.read8 = load i64, ptr %node.slot, align 4
  %cmp.eq.i19 = icmp eq i64 %node.read8, 4
  %cmp.bool10 = zext i1 %cmp.eq.i19 to i64
  %return.guard.cond.i111 = icmp ne i64 %cmp.bool10, 0
  br i1 %return.guard.cond.i111, label %guard.return12, label %guard.next13

guard.return12:                                   ; preds = %guard.next6
  %state.read14 = load i64, ptr %state.slot, align 4
  %call15 = call i64 @theme_string(i64 %state.read14)
  store i64 %call15, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next13:                                     ; preds = %guard.next6
  %node.read16 = load i64, ptr %node.slot, align 4
  %cmp.eq.i117 = icmp eq i64 %node.read16, 5
  %cmp.bool18 = zext i1 %cmp.eq.i117 to i64
  %return.guard.cond.i119 = icmp ne i64 %cmp.bool18, 0
  br i1 %return.guard.cond.i119, label %guard.return20, label %guard.next21

guard.return20:                                   ; preds = %guard.next13
  %state.read22 = load i64, ptr %state.slot, align 4
  %call23 = call i64 @lock_string(i64 %state.read22)
  store i64 %call23, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next21:                                     ; preds = %guard.next13
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @switch_string(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @is_dark(i64 %state.read)
  %return.guard.cond.i1 = icmp ne i64 %call, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @__ores_module_2.on()
  store i64 %call1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %call2 = call i64 @__ores_module_2.off()
  store i64 %call2, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @theme_string(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @is_dark(i64 %state.read)
  %return.guard.cond.i1 = icmp ne i64 %call, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @__ores_module_2.theme_dark()
  store i64 %call1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %call2 = call i64 @__ores_module_2.theme_light()
  store i64 %call2, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @lock_string(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @is_locked(i64 %state.read)
  %return.guard.cond.i1 = icmp ne i64 %call, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @__ores_module_2.unlock()
  store i64 %call1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %call2 = call i64 @__ores_module_2.lock()
  store i64 %call2, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_text_len(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %state.read = load i64, ptr %state.slot, align 4
  %node.read = load i64, ptr %node.slot, align 4
  %call = call i64 @node_string(i64 %state.read, i64 %node.read)
  %call1 = call i64 @__ores_module_2.len(i64 %call)
  ret i64 %call1
}

define i64 @axp_guest_node_text_byte(i64 %state, i64 %node, i64 %pos) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %state.read = load i64, ptr %state.slot, align 4
  %node.read = load i64, ptr %node.slot, align 4
  %call = call i64 @node_string(i64 %state.read, i64 %node.read)
  %pos.read = load i64, ptr %pos.slot, align 4
  %call1 = call i64 @__ores_module_2.byte(i64 %call, i64 %pos.read)
  ret i64 %call1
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

define i64 @__ores_module_1.toggle() {
entry:
  ret i64 5
}

define i64 @__ores_module_1.root_parent() {
entry:
  ret i64 -1
}

define i64 @__ores_module_2.dark_mode() {
entry:
  ret i64 1
}

define i64 @__ores_module_2.off() {
entry:
  ret i64 2
}

define i64 @__ores_module_2.on() {
entry:
  ret i64 3
}

define i64 @__ores_module_2.theme_light() {
entry:
  ret i64 4
}

define i64 @__ores_module_2.theme_dark() {
entry:
  ret i64 5
}

define i64 @__ores_module_2.lock() {
entry:
  ret i64 6
}

define i64 @__ores_module_2.unlock() {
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
  store i64 9, ptr %return.snapshot.slot, align 4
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
  store i64 1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %id.read13 = load i64, ptr %id.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %id.read13, 4
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 12, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %id.read19 = load i64, ptr %id.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %id.read19, 5
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 11, ptr %return.snapshot.slot, align 4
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
  store i64 68, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 97, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 2
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 114, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 107, ptr %return.snapshot.slot, align 4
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
  store i64 109, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 111, ptr %return.snapshot.slot, align 4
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

exit.cleanup:                                     ; preds = %guard.next6, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 100, ptr %return.snapshot.slot, align 4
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
  store i64 48, ptr %return.snapshot.slot, align 4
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

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 49, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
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

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 84, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 104, ptr %return.snapshot.slot, align 4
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
  store i64 109, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 4
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 58, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_4_1(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_4_1(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 7
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next24, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 108, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 8
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 105, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 9
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 103, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 10
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 104, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 11
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 116, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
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

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 84, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 104, ptr %return.snapshot.slot, align 4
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
  store i64 109, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 4
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 58, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_5_1(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_5_1(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 7
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next18, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 100, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 8
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 97, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 9
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 114, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 10
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 107, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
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
  store i64 76, ptr %return.snapshot.slot, align 4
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
  store i64 99, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 107, ptr %return.snapshot.slot, align 4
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
  store i64 85, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 110, ptr %return.snapshot.slot, align 4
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
  store i64 111, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 4
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 99, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 107, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64) #0

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64) #0

attributes #0 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #1 = { cold noreturn nounwind memory(inaccessiblemem: write) }

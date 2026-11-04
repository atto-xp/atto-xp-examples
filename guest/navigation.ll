; ModuleID = 'oreslang-source'
source_filename = "oreslang-source"

define i64 @route_details() {
entry:
  ret i64 1000
}

define i64 @is_details(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @route_details()
  %cmp.ge.i1 = icmp sge i64 %state.read, %call
  %cmp.bool = zext i1 %cmp.ge.i1 to i64
  ret i64 %cmp.bool
}

define i64 @visits(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @is_details(i64 %state.read)
  %return.guard.cond.i1 = icmp ne i64 %call, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %sub.ok
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %state.read1 = load i64, ptr %state.slot, align 4
  %call2 = call i64 @route_details()
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %state.read1, i64 %call2)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

guard.next:                                       ; preds = %entry
  %state.read3 = load i64, ptr %state.slot, align 4
  store i64 %state.read3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

sub.trap:                                         ; preds = %guard.return
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.return
  store i64 %sub.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @action_open() {
entry:
  ret i64 1
}

define i64 @action_back() {
entry:
  ret i64 2
}

define i64 @action_clear() {
entry:
  ret i64 3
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

define i64 @open_details(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @visits(i64 %state.read)
  %cmp.ge.i1 = icmp sge i64 %call, 999
  %cmp.bool = zext i1 %cmp.ge.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %add.ok14, %add.ok
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @route_details()
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call1, i64 999)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

guard.next:                                       ; preds = %entry
  %call2 = call i64 @route_details()
  %state.read3 = load i64, ptr %state.slot, align 4
  %call4 = call i64 @visits(i64 %state.read3)
  %add.checked5 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call2, i64 %call4)
  %add.value6 = extractvalue { i64, i1 } %add.checked5, 0
  %add.overflow7 = extractvalue { i64, i1 } %add.checked5, 1
  br i1 %add.overflow7, label %add.trap8, label %add.ok9

add.trap:                                         ; preds = %guard.return
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.return
  store i64 %add.value, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

add.trap8:                                        ; preds = %guard.next
  call void @llvm.trap()
  unreachable

add.ok9:                                          ; preds = %guard.next
  %add.checked10 = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %add.value6, i64 1)
  %add.value11 = extractvalue { i64, i1 } %add.checked10, 0
  %add.overflow12 = extractvalue { i64, i1 } %add.checked10, 1
  br i1 %add.overflow12, label %add.trap13, label %add.ok14

add.trap13:                                       ; preds = %add.ok9
  call void @llvm.trap()
  unreachable

add.ok14:                                         ; preds = %add.ok9
  store i64 %add.value11, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_update(i64 %state, i64 %action) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %action.slot = alloca i64, align 8
  store i64 %action, ptr %action.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %action.read = load i64, ptr %action.slot, align 4
  %call = call i64 @action_open()
  %cmp.eq.i1 = icmp eq i64 %action.read, %call
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %logic.left.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %logic.left.i1, label %logic.rhs, label %logic.merge

exit.cleanup:                                     ; preds = %guard.next35, %guard.return34, %guard.return17, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

logic.rhs:                                        ; preds = %entry
  %state.read = load i64, ptr %state.slot, align 4
  %call1 = call i64 @is_details(i64 %state.read)
  %bool.not.i1 = icmp eq i64 %call1, 0
  %bool.not = zext i1 %bool.not.i1 to i64
  %logic.right.i1 = icmp ne i64 %bool.not, 0
  %logic.right.bool = zext i1 %logic.right.i1 to i64
  br label %logic.merge

logic.merge:                                      ; preds = %logic.rhs, %entry
  %logic.value = phi i64 [ 0, %entry ], [ %logic.right.bool, %logic.rhs ]
  %return.guard.cond.i1 = icmp ne i64 %logic.value, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

guard.return:                                     ; preds = %logic.merge
  %state.read2 = load i64, ptr %state.slot, align 4
  %call3 = call i64 @open_details(i64 %state.read2)
  store i64 %call3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %logic.merge
  %action.read4 = load i64, ptr %action.slot, align 4
  %call5 = call i64 @action_back()
  %cmp.eq.i16 = icmp eq i64 %action.read4, %call5
  %cmp.bool7 = zext i1 %cmp.eq.i16 to i64
  %logic.left.i18 = icmp ne i64 %cmp.bool7, 0
  br i1 %logic.left.i18, label %logic.rhs9, label %logic.merge10

logic.rhs9:                                       ; preds = %guard.next
  %state.read11 = load i64, ptr %state.slot, align 4
  %call12 = call i64 @is_details(i64 %state.read11)
  %logic.right.i113 = icmp ne i64 %call12, 0
  %logic.right.bool14 = zext i1 %logic.right.i113 to i64
  br label %logic.merge10

logic.merge10:                                    ; preds = %logic.rhs9, %guard.next
  %logic.value15 = phi i64 [ 0, %guard.next ], [ %logic.right.bool14, %logic.rhs9 ]
  %return.guard.cond.i116 = icmp ne i64 %logic.value15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %logic.merge10
  %state.read19 = load i64, ptr %state.slot, align 4
  %call20 = call i64 @visits(i64 %state.read19)
  store i64 %call20, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %logic.merge10
  %action.read21 = load i64, ptr %action.slot, align 4
  %call22 = call i64 @action_clear()
  %cmp.eq.i123 = icmp eq i64 %action.read21, %call22
  %cmp.bool24 = zext i1 %cmp.eq.i123 to i64
  %logic.left.i125 = icmp ne i64 %cmp.bool24, 0
  br i1 %logic.left.i125, label %logic.rhs26, label %logic.merge27

logic.rhs26:                                      ; preds = %guard.next18
  %state.read28 = load i64, ptr %state.slot, align 4
  %call29 = call i64 @is_details(i64 %state.read28)
  %logic.right.i130 = icmp ne i64 %call29, 0
  %logic.right.bool31 = zext i1 %logic.right.i130 to i64
  br label %logic.merge27

logic.merge27:                                    ; preds = %logic.rhs26, %guard.next18
  %logic.value32 = phi i64 [ 0, %guard.next18 ], [ %logic.right.bool31, %logic.rhs26 ]
  %return.guard.cond.i133 = icmp ne i64 %logic.value32, 0
  br i1 %return.guard.cond.i133, label %guard.return34, label %guard.next35

guard.return34:                                   ; preds = %logic.merge27
  %call36 = call i64 @route_details()
  store i64 %call36, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next35:                                     ; preds = %logic.merge27
  %state.read37 = load i64, ptr %state.slot, align 4
  store i64 %state.read37, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @axp_guest_node_count(i64 %state) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @is_details(i64 %state.read)
  %return.guard.cond.i1 = icmp ne i64 %call, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 6, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  store i64 4, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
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

exit.cleanup:                                     ; preds = %guard.next23, %guard.return22, %guard.return8, %guard.return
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
  %logic.left.i1 = icmp ne i64 %cmp.bool3, 0
  br i1 %logic.left.i1, label %logic.merge, label %logic.rhs

logic.rhs:                                        ; preds = %guard.next
  %node.read4 = load i64, ptr %node.slot, align 4
  %cmp.eq.i15 = icmp eq i64 %node.read4, 2
  %cmp.bool6 = zext i1 %cmp.eq.i15 to i64
  %logic.right.i1 = icmp ne i64 %cmp.bool6, 0
  %logic.right.bool = zext i1 %logic.right.i1 to i64
  br label %logic.merge

logic.merge:                                      ; preds = %logic.rhs, %guard.next
  %logic.value = phi i64 [ 1, %guard.next ], [ %logic.right.bool, %logic.rhs ]
  %return.guard.cond.i17 = icmp ne i64 %logic.value, 0
  br i1 %return.guard.cond.i17, label %guard.return8, label %guard.next9

guard.return8:                                    ; preds = %logic.merge
  %call10 = call i64 @__ores_module_1.text()
  store i64 %call10, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next9:                                      ; preds = %logic.merge
  %node.read11 = load i64, ptr %node.slot, align 4
  %cmp.eq.i112 = icmp eq i64 %node.read11, 3
  %cmp.bool13 = zext i1 %cmp.eq.i112 to i64
  %logic.left.i114 = icmp ne i64 %cmp.bool13, 0
  br i1 %logic.left.i114, label %logic.rhs15, label %logic.merge16

logic.rhs15:                                      ; preds = %guard.next9
  %state.read = load i64, ptr %state.slot, align 4
  %call17 = call i64 @is_details(i64 %state.read)
  %logic.right.i118 = icmp ne i64 %call17, 0
  %logic.right.bool19 = zext i1 %logic.right.i118 to i64
  br label %logic.merge16

logic.merge16:                                    ; preds = %logic.rhs15, %guard.next9
  %logic.value20 = phi i64 [ 0, %guard.next9 ], [ %logic.right.bool19, %logic.rhs15 ]
  %return.guard.cond.i121 = icmp ne i64 %logic.value20, 0
  br i1 %return.guard.cond.i121, label %guard.return22, label %guard.next23

guard.return22:                                   ; preds = %logic.merge16
  %call24 = call i64 @__ores_module_1.row()
  store i64 %call24, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next23:                                     ; preds = %logic.merge16
  %call25 = call i64 @__ores_module_1.button()
  store i64 %call25, ptr %return.snapshot.slot, align 4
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

exit.cleanup:                                     ; preds = %guard.next5, %guard.return4, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call = call i64 @__ores_module_1.root_parent()
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %node.read1 = load i64, ptr %node.slot, align 4
  %cmp.le.i1 = icmp sle i64 %node.read1, 3
  %cmp.bool2 = zext i1 %cmp.le.i1 to i64
  %return.guard.cond.i13 = icmp ne i64 %cmp.bool2, 0
  br i1 %return.guard.cond.i13, label %guard.return4, label %guard.next5

guard.return4:                                    ; preds = %guard.next
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next5:                                      ; preds = %guard.next
  store i64 3, ptr %return.snapshot.slot, align 4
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
  %call = call i64 @is_details(i64 %state.read)
  %logic.left.i1 = icmp ne i64 %call, 0
  br i1 %logic.left.i1, label %logic.rhs, label %logic.merge

exit.cleanup:                                     ; preds = %guard.next30, %guard.return29, %guard.return14, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

logic.rhs:                                        ; preds = %entry
  %node.read = load i64, ptr %node.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %node.read, 4
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %logic.right.i1 = icmp ne i64 %cmp.bool, 0
  %logic.right.bool = zext i1 %logic.right.i1 to i64
  br label %logic.merge

logic.merge:                                      ; preds = %logic.rhs, %entry
  %logic.value = phi i64 [ 0, %entry ], [ %logic.right.bool, %logic.rhs ]
  %return.guard.cond.i1 = icmp ne i64 %logic.value, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

guard.return:                                     ; preds = %logic.merge
  %call1 = call i64 @action_back()
  store i64 %call1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %logic.merge
  %state.read2 = load i64, ptr %state.slot, align 4
  %call3 = call i64 @is_details(i64 %state.read2)
  %logic.left.i14 = icmp ne i64 %call3, 0
  br i1 %logic.left.i14, label %logic.rhs5, label %logic.merge6

logic.rhs5:                                       ; preds = %guard.next
  %node.read7 = load i64, ptr %node.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %node.read7, 5
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %logic.right.i110 = icmp ne i64 %cmp.bool9, 0
  %logic.right.bool11 = zext i1 %logic.right.i110 to i64
  br label %logic.merge6

logic.merge6:                                     ; preds = %logic.rhs5, %guard.next
  %logic.value12 = phi i64 [ 0, %guard.next ], [ %logic.right.bool11, %logic.rhs5 ]
  %return.guard.cond.i113 = icmp ne i64 %logic.value12, 0
  br i1 %return.guard.cond.i113, label %guard.return14, label %guard.next15

guard.return14:                                   ; preds = %logic.merge6
  %call16 = call i64 @action_clear()
  store i64 %call16, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next15:                                     ; preds = %logic.merge6
  %state.read17 = load i64, ptr %state.slot, align 4
  %call18 = call i64 @is_details(i64 %state.read17)
  %bool.not.i1 = icmp eq i64 %call18, 0
  %bool.not = zext i1 %bool.not.i1 to i64
  %logic.left.i119 = icmp ne i64 %bool.not, 0
  br i1 %logic.left.i119, label %logic.rhs20, label %logic.merge21

logic.rhs20:                                      ; preds = %guard.next15
  %node.read22 = load i64, ptr %node.slot, align 4
  %cmp.eq.i123 = icmp eq i64 %node.read22, 3
  %cmp.bool24 = zext i1 %cmp.eq.i123 to i64
  %logic.right.i125 = icmp ne i64 %cmp.bool24, 0
  %logic.right.bool26 = zext i1 %logic.right.i125 to i64
  br label %logic.merge21

logic.merge21:                                    ; preds = %logic.rhs20, %guard.next15
  %logic.value27 = phi i64 [ 0, %guard.next15 ], [ %logic.right.bool26, %logic.rhs20 ]
  %return.guard.cond.i128 = icmp ne i64 %logic.value27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %logic.merge21
  %call31 = call i64 @action_open()
  store i64 %call31, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %logic.merge21
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @details_label(i64 %node) {
entry:
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %node.read = load i64, ptr %node.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %node.read, 1
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next20, %guard.return19, %guard.return12, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call = call i64 @__ores_module_2.details_title()
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %node.read1 = load i64, ptr %node.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %node.read1, 2
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  %call7 = call i64 @__ores_module_2.details_body()
  store i64 %call7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %node.read8 = load i64, ptr %node.slot, align 4
  %cmp.eq.i19 = icmp eq i64 %node.read8, 4
  %cmp.bool10 = zext i1 %cmp.eq.i19 to i64
  %return.guard.cond.i111 = icmp ne i64 %cmp.bool10, 0
  br i1 %return.guard.cond.i111, label %guard.return12, label %guard.next13

guard.return12:                                   ; preds = %guard.next6
  %call14 = call i64 @__ores_module_2.back()
  store i64 %call14, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next13:                                     ; preds = %guard.next6
  %node.read15 = load i64, ptr %node.slot, align 4
  %cmp.eq.i116 = icmp eq i64 %node.read15, 5
  %cmp.bool17 = zext i1 %cmp.eq.i116 to i64
  %return.guard.cond.i118 = icmp ne i64 %cmp.bool17, 0
  br i1 %return.guard.cond.i118, label %guard.return19, label %guard.next20

guard.return19:                                   ; preds = %guard.next13
  %call21 = call i64 @__ores_module_2.clear()
  store i64 %call21, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next20:                                     ; preds = %guard.next13
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @home_label(i64 %node) {
entry:
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %node.read = load i64, ptr %node.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %node.read, 1
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next6, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call = call i64 @__ores_module_2.home_title()
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %node.read1 = load i64, ptr %node.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %node.read1, 3
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  %call7 = call i64 @__ores_module_2.open()
  store i64 %call7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @label(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @is_details(i64 %state.read)
  %return.guard.cond.i1 = icmp ne i64 %call, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %node.read = load i64, ptr %node.slot, align 4
  %call1 = call i64 @details_label(i64 %node.read)
  store i64 %call1, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %node.read2 = load i64, ptr %node.slot, align 4
  %call3 = call i64 @home_label(i64 %node.read2)
  store i64 %call3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define i64 @shows_visits(i64 %state, i64 %node) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
  %node.slot = alloca i64, align 8
  store i64 %node, ptr %node.slot, align 4
  %node.read = load i64, ptr %node.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %node.read, 2
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %logic.left.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %logic.left.i1, label %logic.rhs, label %logic.merge

logic.rhs:                                        ; preds = %entry
  %state.read = load i64, ptr %state.slot, align 4
  %call = call i64 @is_details(i64 %state.read)
  %bool.not.i1 = icmp eq i64 %call, 0
  %bool.not = zext i1 %bool.not.i1 to i64
  %logic.right.i1 = icmp ne i64 %bool.not, 0
  %logic.right.bool = zext i1 %logic.right.i1 to i64
  br label %logic.merge

logic.merge:                                      ; preds = %logic.rhs, %entry
  %logic.value = phi i64 [ 0, %entry ], [ %logic.right.bool, %logic.rhs ]
  ret i64 %logic.value
}

define i64 @prefix_len() {
entry:
  %call = call i64 @__ores_module_2.visits_prefix()
  %call1 = call i64 @__ores_module_2.len(i64 %call)
  ret i64 %call1
}

define i64 @visits_text_byte(i64 %state, i64 %pos) {
entry:
  %state.slot = alloca i64, align 8
  store i64 %state, ptr %state.slot, align 4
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
  %call1 = call i64 @__ores_module_2.visits_prefix()
  %pos.read2 = load i64, ptr %pos.slot, align 4
  %call3 = call i64 @__ores_module_2.byte(i64 %call1, i64 %pos.read2)
  store i64 %call3, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %state.read = load i64, ptr %state.slot, align 4
  %call4 = call i64 @visits(i64 %state.read)
  %pos.read5 = load i64, ptr %pos.slot, align 4
  %call6 = call i64 @prefix_len()
  %sub.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 %pos.read5, i64 %call6)
  %sub.value = extractvalue { i64, i1 } %sub.checked, 0
  %sub.overflow = extractvalue { i64, i1 } %sub.checked, 1
  br i1 %sub.overflow, label %sub.trap, label %sub.ok

sub.trap:                                         ; preds = %guard.next
  call void @llvm.trap()
  unreachable

sub.ok:                                           ; preds = %guard.next
  %call7 = call i64 @__ores_module_1.dec_byte(i64 %call4, i64 %sub.value)
  store i64 %call7, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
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
  %call = call i64 @shows_visits(i64 %state.read, i64 %node.read)
  %return.guard.cond.i1 = icmp ne i64 %call, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %add.ok
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %call1 = call i64 @prefix_len()
  %state.read2 = load i64, ptr %state.slot, align 4
  %call3 = call i64 @visits(i64 %state.read2)
  %call4 = call i64 @__ores_module_1.dec_len(i64 %call3)
  %add.checked = call { i64, i1 } @llvm.sadd.with.overflow.i64(i64 %call1, i64 %call4)
  %add.value = extractvalue { i64, i1 } %add.checked, 0
  %add.overflow = extractvalue { i64, i1 } %add.checked, 1
  br i1 %add.overflow, label %add.trap, label %add.ok

guard.next:                                       ; preds = %entry
  %state.read5 = load i64, ptr %state.slot, align 4
  %node.read6 = load i64, ptr %node.slot, align 4
  %call7 = call i64 @label(i64 %state.read5, i64 %node.read6)
  %call8 = call i64 @__ores_module_2.len(i64 %call7)
  store i64 %call8, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

add.trap:                                         ; preds = %guard.return
  call void @llvm.trap()
  unreachable

add.ok:                                           ; preds = %guard.return
  store i64 %add.value, ptr %return.snapshot.slot, align 4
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
  %call = call i64 @shows_visits(i64 %state.read, i64 %node.read)
  %return.guard.cond.i1 = icmp ne i64 %call, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  %state.read1 = load i64, ptr %state.slot, align 4
  %pos.read = load i64, ptr %pos.slot, align 4
  %call2 = call i64 @visits_text_byte(i64 %state.read1, i64 %pos.read)
  store i64 %call2, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %state.read3 = load i64, ptr %state.slot, align 4
  %node.read4 = load i64, ptr %node.slot, align 4
  %call5 = call i64 @label(i64 %state.read3, i64 %node.read4)
  %pos.read6 = load i64, ptr %pos.slot, align 4
  %call7 = call i64 @__ores_module_2.byte(i64 %call5, i64 %pos.read6)
  store i64 %call7, ptr %return.snapshot.slot, align 4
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

define i64 @__ores_module_1.root_parent() {
entry:
  %neg.checked = call { i64, i1 } @llvm.ssub.with.overflow.i64(i64 0, i64 1)
  %neg.value = extractvalue { i64, i1 } %neg.checked, 0
  %neg.overflow = extractvalue { i64, i1 } %neg.checked, 1
  br i1 %neg.overflow, label %neg.trap, label %neg.ok

neg.trap:                                         ; preds = %entry
  call void @llvm.trap()
  unreachable

neg.ok:                                           ; preds = %entry
  ret i64 %neg.value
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

define i64 @__ores_module_2.home_title() {
entry:
  ret i64 1
}

define i64 @__ores_module_2.details_title() {
entry:
  ret i64 2
}

define i64 @__ores_module_2.visits_prefix() {
entry:
  ret i64 3
}

define i64 @__ores_module_2.details_body() {
entry:
  ret i64 4
}

define i64 @__ores_module_2.open() {
entry:
  ret i64 5
}

define i64 @__ores_module_2.back() {
entry:
  ret i64 6
}

define i64 @__ores_module_2.clear() {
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
  store i64 4, ptr %return.snapshot.slot, align 4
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
  store i64 8, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %id.read13 = load i64, ptr %id.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %id.read13, 4
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 36, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %id.read19 = load i64, ptr %id.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %id.read19, 5
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 12, ptr %return.snapshot.slot, align 4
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
  store i64 12, ptr %return.snapshot.slot, align 4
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

exit.cleanup:                                     ; preds = %guard.next18, %guard.return17, %guard.return11, %guard.return5, %guard.return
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
  store i64 111, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 2
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 109, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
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
  store i64 68, ptr %return.snapshot.slot, align 4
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
  store i64 116, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 97, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 4
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 105, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 108, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 115, ptr %return.snapshot.slot, align 4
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
  store i64 86, ptr %return.snapshot.slot, align 4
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
  store i64 115, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 3
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 105, ptr %return.snapshot.slot, align 4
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
  store i64 115, ptr %return.snapshot.slot, align 4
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
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 4
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 111, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 112, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 101, ptr %return.snapshot.slot, align 4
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

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 110, ptr %return.snapshot.slot, align 4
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
  store i64 100, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 10
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 32, ptr %return.snapshot.slot, align 4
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
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 12
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 104, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 13
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 105, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_4_2(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_4_2(i64 %pos) {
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
  store i64 115, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 15
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 16
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 115, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 17
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 99, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 18
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 114, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 19
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 20
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_4_3(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_4_3(i64 %pos) {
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
  store i64 110, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 22
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 46, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 23
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 24
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 90, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 25
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 195, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 26
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 164, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 27
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 104, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_4_4(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_4_4(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 28
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 108, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 29
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 101, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 30
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 114, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 31
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 32
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 240, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 33
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 159, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 34
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 142, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_4_5(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_4_5(i64 %pos) {
entry:
  %pos.slot = alloca i64, align 8
  store i64 %pos, ptr %pos.slot, align 4
  %return.snapshot.slot = alloca i64, align 8
  %pos.read = load i64, ptr %pos.slot, align 4
  %cmp.eq.i1 = icmp eq i64 %pos.read, 35
  %cmp.bool = zext i1 %cmp.eq.i1 to i64
  %return.guard.cond.i1 = icmp ne i64 %cmp.bool, 0
  br i1 %return.guard.cond.i1, label %guard.return, label %guard.next

exit.cleanup:                                     ; preds = %guard.next, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 137, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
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
  store i64 79, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 112, ptr %return.snapshot.slot, align 4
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
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 100, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 101, ptr %return.snapshot.slot, align 4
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

exit.cleanup:                                     ; preds = %guard.next24, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 116, ptr %return.snapshot.slot, align 4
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
  store i64 105, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 10
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 108, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 11
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 115, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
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
  store i64 66, ptr %return.snapshot.slot, align 4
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

exit.cleanup:                                     ; preds = %guard.next36, %guard.return35, %guard.return29, %guard.return23, %guard.return17, %guard.return11, %guard.return5, %guard.return
  %return.snapshot = load i64, ptr %return.snapshot.slot, align 4
  ret i64 %return.snapshot

guard.return:                                     ; preds = %entry
  store i64 67, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 1
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 108, ptr %return.snapshot.slot, align 4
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
  store i64 97, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 4
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 114, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  %pos.read25 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i126 = icmp eq i64 %pos.read25, 5
  %cmp.bool27 = zext i1 %cmp.eq.i126 to i64
  %return.guard.cond.i128 = icmp ne i64 %cmp.bool27, 0
  br i1 %return.guard.cond.i128, label %guard.return29, label %guard.next30

guard.return29:                                   ; preds = %guard.next24
  store i64 32, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next30:                                     ; preds = %guard.next24
  %pos.read31 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i132 = icmp eq i64 %pos.read31, 6
  %cmp.bool33 = zext i1 %cmp.eq.i132 to i64
  %return.guard.cond.i134 = icmp ne i64 %cmp.bool33, 0
  br i1 %return.guard.cond.i134, label %guard.return35, label %guard.next36

guard.return35:                                   ; preds = %guard.next30
  store i64 118, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next36:                                     ; preds = %guard.next30
  %pos.read37 = load i64, ptr %pos.slot, align 4
  %call = call i64 @__ores_module_2.text_7_1(i64 %pos.read37)
  store i64 %call, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

define internal i64 @__ores_module_2.text_7_1(i64 %pos) {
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
  store i64 105, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next:                                       ; preds = %entry
  %pos.read1 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i12 = icmp eq i64 %pos.read1, 8
  %cmp.bool3 = zext i1 %cmp.eq.i12 to i64
  %return.guard.cond.i14 = icmp ne i64 %cmp.bool3, 0
  br i1 %return.guard.cond.i14, label %guard.return5, label %guard.next6

guard.return5:                                    ; preds = %guard.next
  store i64 115, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next6:                                      ; preds = %guard.next
  %pos.read7 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i18 = icmp eq i64 %pos.read7, 9
  %cmp.bool9 = zext i1 %cmp.eq.i18 to i64
  %return.guard.cond.i110 = icmp ne i64 %cmp.bool9, 0
  br i1 %return.guard.cond.i110, label %guard.return11, label %guard.next12

guard.return11:                                   ; preds = %guard.next6
  store i64 105, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next12:                                     ; preds = %guard.next6
  %pos.read13 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i114 = icmp eq i64 %pos.read13, 10
  %cmp.bool15 = zext i1 %cmp.eq.i114 to i64
  %return.guard.cond.i116 = icmp ne i64 %cmp.bool15, 0
  br i1 %return.guard.cond.i116, label %guard.return17, label %guard.next18

guard.return17:                                   ; preds = %guard.next12
  store i64 116, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next18:                                     ; preds = %guard.next12
  %pos.read19 = load i64, ptr %pos.slot, align 4
  %cmp.eq.i120 = icmp eq i64 %pos.read19, 11
  %cmp.bool21 = zext i1 %cmp.eq.i120 to i64
  %return.guard.cond.i122 = icmp ne i64 %cmp.bool21, 0
  br i1 %return.guard.cond.i122, label %guard.return23, label %guard.next24

guard.return23:                                   ; preds = %guard.next18
  store i64 115, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup

guard.next24:                                     ; preds = %guard.next18
  store i64 0, ptr %return.snapshot.slot, align 4
  br label %exit.cleanup
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.ssub.with.overflow.i64(i64, i64) #0

; Function Attrs: cold noreturn nounwind memory(inaccessiblemem: write)
declare void @llvm.trap() #1

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.sadd.with.overflow.i64(i64, i64) #0

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare { i64, i1 } @llvm.smul.with.overflow.i64(i64, i64) #0

attributes #0 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #1 = { cold noreturn nounwind memory(inaccessiblemem: write) }

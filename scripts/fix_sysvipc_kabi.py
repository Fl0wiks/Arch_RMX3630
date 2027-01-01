#!/usr/bin/env python3
"""Move SYSVIPC task_struct fields off the kABI slots used by Oplus rootguard.

Oplus oplus_secure_harden.ko (rootguard) writes current->android_kabi_reserved4..8
on every syscall (syscallno, uid, euid, gid, egid). The DroidSpaces 6_7_8 patch put
sysvsem in slot 6 and sysvshm in slots 7+8, so rootguard zeroed shm_clist for root
tasks and exit_shm() NULL-dereferenced.

New layout:
  slot 1      : pf_io_worker (unchanged)
  slots 2+3   : struct sysv_shm sysvshm (16 bytes, free on this device)
  slots 4..8  : ANDROID_KABI_RESERVE (left alone for rootguard)
  sysvsem     : moved to a small hash table in ipc/sem.c keyed by task_struct *
"""
import os
import sys

K = os.path.expanduser("~/rmx3630-build/kernel")


def patch(path, pairs):
    p = os.path.join(K, path)
    s = open(p).read()
    for old, new in pairs:
        if new in s and old not in s:
            print(f"[skip] {path}: already patched")
            continue
        n = s.count(old)
        if n != 1:
            print(f"[FAIL] {path}: expected 1 match, got {n} for:\n{old[:200]}")
            sys.exit(1)
        s = s.replace(old, new)
    open(p, "w").write(s)
    print(f"[ok] {path}")


# 1. include/linux/sched.h
patch("include/linux/sched.h", [(
"""\tANDROID_KABI_RESERVE(2);
\tANDROID_KABI_RESERVE(3);
\tANDROID_KABI_RESERVE(4);
\tANDROID_KABI_RESERVE(5);

#ifdef CONFIG_SYSVIPC
\tANDROID_KABI_USE(6, struct sysv_sem sysvsem);
\t_ANDROID_KABI_REPLACE(ANDROID_KABI_RESERVE(7); ANDROID_KABI_RESERVE(8), struct sysv_shm sysvshm);
#else
\tANDROID_KABI_RESERVE(6);
\tANDROID_KABI_RESERVE(7);
\tANDROID_KABI_RESERVE(8);
#endif
""",
"""#ifdef CONFIG_SYSVIPC
\t_ANDROID_KABI_REPLACE(ANDROID_KABI_RESERVE(2); ANDROID_KABI_RESERVE(3), struct sysv_shm sysvshm);
#else
\tANDROID_KABI_RESERVE(2);
\tANDROID_KABI_RESERVE(3);
#endif
\tANDROID_KABI_RESERVE(4);
\tANDROID_KABI_RESERVE(5);
\tANDROID_KABI_RESERVE(6);
\tANDROID_KABI_RESERVE(7);
\tANDROID_KABI_RESERVE(8);
""")])

# 2. include/linux/sem.h
patch("include/linux/sem.h", [(
"""extern int copy_semundo(unsigned long clone_flags, struct task_struct *tsk);
extern void exit_sem(struct task_struct *tsk);
""",
"""extern int copy_semundo(unsigned long clone_flags, struct task_struct *tsk);
extern void exit_sem(struct task_struct *tsk);
extern struct sem_undo_list *sysv_sem_get(struct task_struct *task);
""")])

# 3. ipc/sem.c
SEM_HT = """struct sem_undo_list {
\trefcount_t\t\trefcnt;
\tspinlock_t\t\tlock;
\tstruct list_head\tlist_proc;
};

struct sysv_sem_entry {
\tstruct hlist_node\tnode;
\tstruct task_struct\t*task;
\tstruct sem_undo_list\t*undo_list;
};

static DEFINE_HASHTABLE(sysv_sem_ht, 8);
static DEFINE_SPINLOCK(sysv_sem_lock);

struct sem_undo_list *sysv_sem_get(struct task_struct *task)
{
\tstruct sysv_sem_entry *entry;
\tstruct sem_undo_list *undo_list = NULL;
\tunsigned long flags;

\tspin_lock_irqsave(&sysv_sem_lock, flags);
\thash_for_each_possible(sysv_sem_ht, entry, node, (unsigned long)task) {
\t\tif (entry->task == task) {
\t\t\tundo_list = entry->undo_list;
\t\t\tbreak;
\t\t}
\t}
\tspin_unlock_irqrestore(&sysv_sem_lock, flags);

\treturn undo_list;
}

static int sysv_sem_set(struct task_struct *task, struct sem_undo_list *undo_list)
{
\tstruct sysv_sem_entry *entry;
\tunsigned long flags;

\tif (!undo_list)
\t\treturn 0;

\tentry = kmalloc(sizeof(*entry), GFP_KERNEL_ACCOUNT);
\tif (!entry)
\t\treturn -ENOMEM;

\tentry->task = task;
\tentry->undo_list = undo_list;

\tspin_lock_irqsave(&sysv_sem_lock, flags);
\thash_add(sysv_sem_ht, &entry->node, (unsigned long)task);
\tspin_unlock_irqrestore(&sysv_sem_lock, flags);

\treturn 0;
}

static struct sem_undo_list *sysv_sem_clear(struct task_struct *task)
{
\tstruct sysv_sem_entry *entry;
\tstruct sem_undo_list *undo_list = NULL;
\tunsigned long flags;

\tspin_lock_irqsave(&sysv_sem_lock, flags);
\thash_for_each_possible(sysv_sem_ht, entry, node, (unsigned long)task) {
\t\tif (entry->task == task) {
\t\t\thash_del(&entry->node);
\t\t\tundo_list = entry->undo_list;
\t\t\tbreak;
\t\t}
\t}
\tspin_unlock_irqrestore(&sysv_sem_lock, flags);

\tif (undo_list)
\t\tkfree(entry);

\treturn undo_list;
}
"""

patch("ipc/sem.c", [
(
"""#include <linux/rhashtable.h>
""",
"""#include <linux/rhashtable.h>
#include <linux/hashtable.h>
"""),
(
"""struct sem_undo_list {
\trefcount_t\t\trefcnt;
\tspinlock_t\t\tlock;
\tstruct list_head\tlist_proc;
};
""",
SEM_HT),
(
"""\tundo_list = current->sysvsem.undo_list;
\tif (!undo_list) {
\t\tundo_list = kzalloc(sizeof(*undo_list), GFP_KERNEL_ACCOUNT);
\t\tif (undo_list == NULL)
\t\t\treturn -ENOMEM;
\t\tspin_lock_init(&undo_list->lock);
\t\trefcount_set(&undo_list->refcnt, 1);
\t\tINIT_LIST_HEAD(&undo_list->list_proc);

\t\tcurrent->sysvsem.undo_list = undo_list;
\t}
""",
"""\tundo_list = sysv_sem_get(current);
\tif (!undo_list) {
\t\tundo_list = kzalloc(sizeof(*undo_list), GFP_KERNEL_ACCOUNT);
\t\tif (undo_list == NULL)
\t\t\treturn -ENOMEM;
\t\tspin_lock_init(&undo_list->lock);
\t\trefcount_set(&undo_list->refcnt, 1);
\t\tINIT_LIST_HEAD(&undo_list->list_proc);

\t\tif (sysv_sem_set(current, undo_list)) {
\t\t\tkfree(undo_list);
\t\t\treturn -ENOMEM;
\t\t}
\t}
"""),
(
"""\tif (clone_flags & CLONE_SYSVSEM) {
\t\terror = get_undo_list(&undo_list);
\t\tif (error)
\t\t\treturn error;
\t\trefcount_inc(&undo_list->refcnt);
\t\ttsk->sysvsem.undo_list = undo_list;
\t} else
\t\ttsk->sysvsem.undo_list = NULL;

\treturn 0;
""",
"""\tif (clone_flags & CLONE_SYSVSEM) {
\t\terror = get_undo_list(&undo_list);
\t\tif (error)
\t\t\treturn error;
\t\trefcount_inc(&undo_list->refcnt);
\t\terror = sysv_sem_set(tsk, undo_list);
\t\tif (error) {
\t\t\trefcount_dec(&undo_list->refcnt);
\t\t\treturn error;
\t\t}
\t}

\treturn 0;
"""),
(
"""\tulp = tsk->sysvsem.undo_list;
\tif (!ulp)
\t\treturn;
\ttsk->sysvsem.undo_list = NULL;
""",
"""\tulp = sysv_sem_clear(tsk);
\tif (!ulp)
\t\treturn;
"""),
])

# 4. kernel/kcmp.c
patch("kernel/kcmp.c", [
(
"""#include <linux/file.h>
""",
"""#include <linux/file.h>
#include <linux/sem.h>
"""),
(
"""\t\tret = kcmp_ptr(task1->sysvsem.undo_list,
\t\t\t       task2->sysvsem.undo_list,
\t\t\t       KCMP_SYSVSEM);
""",
"""\t\tret = kcmp_ptr(sysv_sem_get(task1),
\t\t\t       sysv_sem_get(task2),
\t\t\t       KCMP_SYSVSEM);
"""),
])

print("all patches applied")

#!/usr/bin/env bash
set -uo pipefail
K="$HOME/rmx3630-build/kernel-209"
echo "=== gpu_scheduler.h signatures ==="
grep -n "drm_sched_init\|drm_sched_entity_init\|drm_sched_job_init\|drm_sched_job_arm\|drm_sched_job_add_dependency\|drm_sched_job_add_implicit_dependencies\|drm_sched_resubmit_jobs\|drm_sched_fini\|drm_sched_entity_fini\|drm_sched_entity_destroy\|drm_sched_wqueue\|drm_sched_job_cleanup\|drm_sched_increase_karma\|drm_sched_stop\|drm_sched_start\|drm_sched_pause\|drm_sched_resume" "$K/include/drm/gpu_scheduler.h"
echo "=== drm_gem_shmem_helper.h ==="
grep -n "drm_gem_shmem_" "$K/include/drm/drm_gem_shmem_helper.h"
echo "=== iosys_map exists? ==="
ls "$K/include/linux/iosys-map.h" 2>&1
echo "=== drm_dev_enter ==="
grep -rn "drm_dev_enter" "$K/include/drm/drm_drv.h" | head
echo "=== drm_gem_shmem_object fields ==="
sed -n '/struct drm_gem_shmem_object {/,/};/p' "$K/include/drm/drm_gem_shmem_helper.h"
echo "=== drm_sched_init decl ==="
grep -n -A12 "int drm_sched_init" "$K/include/drm/gpu_scheduler.h"
echo "=== drm_sched_entity_init decl ==="
grep -n -A10 "void drm_sched_entity_init" "$K/include/drm/gpu_scheduler.h"
echo "=== drm_sched_job_init decl ==="
grep -n -A8 "void drm_sched_job_init\|int drm_sched_job_init" "$K/include/drm/gpu_scheduler.h"
echo "=== drm_sched_job_arm decl ==="
grep -n -A6 "drm_sched_job_arm" "$K/include/drm/gpu_scheduler.h"
echo "=== drm_sched_job_add_dependency decl ==="
grep -n -A6 "drm_sched_job_add_dependency" "$K/include/drm/gpu_scheduler.h"

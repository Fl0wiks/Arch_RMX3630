#!/usr/bin/env bash
set -uo pipefail
P="$HOME/pf61"
echo "=== drm_gem_shmem calls ==="
grep -n "drm_gem_shmem_[a-z_]*" "$P"/*.c "$P"/*.h | sed 's/.*\(drm_gem_shmem_[a-z_]*\).*/\1/' | sort | uniq -c
echo "=== dma_resv calls ==="
grep -n "dma_resv_[a-z_]*" "$P"/*.c "$P"/*.h | sed 's/.*\(dma_resv_[a-z_]*\).*/\1/' | sort | uniq -c
echo "=== drm_sched calls ==="
grep -n "drm_sched_[a-z_]*" "$P"/*.c "$P"/*.h | sed 's/.*\(drm_sched_[a-z_]*\).*/\1/' | sort | uniq -c
echo "=== io_pgtable / iommu ==="
grep -n "io_pgtable\|iommu_\|IO_PGTABLE" "$P"/*.c "$P"/*.h | head -40
echo "=== dev_pm_opp / devfreq ==="
grep -n "dev_pm_opp_[a-z_]*\|devfreq_[a-z_]*\|dev_pm_opp_of_[a-z_]*" "$P"/*.c "$P"/*.h | sed 's/.*\(dev_pm_opp_[a-z_]*\|devfreq_[a-z_]*\).*/\1/' | sort | uniq -c
echo "=== drm_dev / drm_gem / other drm ==="
grep -n "drm_dev_[a-z_]*\|drm_gem_[a-z_]*\|drm_mm_[a-z_]*\|drm_prime_[a-z_]*\|drm_sched_[a-z_]*" "$P"/*.c "$P"/*.h | sed 's/.*\(drm_[a-z_]*_[a-z_]*\).*/\1/' | sort | uniq -c
echo "=== iosys_map ==="
grep -n "iosys_map\|IOSYS_MAP" "$P"/*.c "$P"/*.h
echo "=== shmem fields ==="
grep -n "shmem->\|bo->base\.\|->base\.base\|->vaddr\|->vmap" "$P"/*.c "$P"/*.h | head -60

#!/usr/bin/env bash
set -uo pipefail
K="$HOME/rmx3630-build/kernel-209"
echo "=== drm_gem.h ==="
grep -n "drm_gem_objects_lookup\|drm_gem_object_lookup\|drm_gem_lock_reservations\|drm_gem_unlock_reservations\|drm_gem_create_mmap_offset\|drm_gem_handle_create\|drm_gem_object_put\|drm_gem_object_get\|drm_gem_prime_handle_to_fd\|drm_gem_prime_fd_to_handle\|drm_gem_prime_mmap\|struct drm_gem_object {" "$K/include/drm/drm_gem.h" | head -30
echo "=== drm_gem_object resv field ==="
sed -n '/struct drm_gem_object {/,/};/p' "$K/include/drm/drm_gem.h" | grep -n "resv\|vma_node\|funcs\|size\|filp\|dev" | head -20
echo "=== dma-resv.h ==="
grep -n "dma_resv_wait_timeout\|dma_resv_reserve\|dma_resv_add_\|dma_resv_get_excl\|dma_resv_get_fences\|DMA_RESV_USAGE\|enum dma_resv_usage" "$K/include/linux/dma-resv.h" | head -40
echo "=== drm_syncobj.h ==="
grep -n "drm_syncobj_find_fence\|drm_syncobj_replace_fence\|drm_syncobj_find\|drm_syncobj_put" "$K/include/drm/drm_syncobj.h" | head
echo "=== drm_drv.h ==="
grep -n "drm_dev_unregister\|drm_dev_unplug\|drm_dev_enter\|drm_dev_exit\|drm_dev_alloc\|drm_dev_register\|drm_dev_put" "$K/include/drm/drm_drv.h" | head -20
echo "=== drm_gem_shmem_helper.h ==="
grep -n "drm_gem_shmem_madvise\|drm_gem_shmem_purge\|drm_gem_shmem_free\|drm_gem_shmem_vmap\|drm_gem_shmem_vunmap\|drm_gem_shmem_get_pages_sgt\|drm_gem_shmem_mmap\|drm_gem_shmem_dumb_create\|drm_gem_shmem_prime_import_sg_table\|drm_gem_shmem_pin\|drm_gem_shmem_unpin\|drm_gem_shmem_get_pages\|drm_gem_shmem_put_pages\|drm_gem_shmem_create\|drm_gem_shmem_is_purgeable\|drm_gem_shmem_print_info" "$K/include/drm/drm_gem_shmem_helper.h"
echo "=== drm_gem_shmem_helper.c madvise ==="
grep -n -A15 "int drm_gem_shmem_madvise" "$K/drivers/gpu/drm/drm_gem_shmem_helper.c"
echo "=== pm_opp.h ==="
grep -n "dev_pm_opp_set_regulators\|dev_pm_opp_set_opp\|dev_pm_opp_set_rate\|dev_pm_opp_of_add_table\|dev_pm_opp_get_opp_count\|dev_pm_opp_find_freq_floor\|dev_pm_opp_get_voltage\|dev_pm_opp_put\|dev_pm_opp_disable\|dev_pm_opp_enable\|dev_pm_opp_adjust_voltage\|dev_pm_opp_get_suspend_opp" "$K/include/linux/pm_opp.h" | head -30
echo "=== devfreq.h ==="
grep -n "devfreq_add_device\|devfreq_remove_device\|devfreq_suspend_device\|devfreq_resume_device\|devfreq_recommended_opp\|devfreq_update_status\|devfreq_cooling_em_register\|devfreq_cooling_unregister\|devfreq_get_dev_status\|dev_pm_devfreq" "$K/include/linux/devfreq.h" | head -30
echo "=== io-pgtable.h ==="
grep -n "struct io_pgtable_ops\|map_pages\|unmap_pages\|->map\|->unmap\|IO_PGTABLE_QUIRK\|ARM_MALI_LPAE\|iova_to_phys" "$K/include/linux/io-pgtable.h" | head -40
echo "=== scatterlist for_each_sgtable_dma_sg ==="
grep -n "for_each_sgtable_dma_sg\|for_each_sgtable_sg" "$K/include/linux/scatterlist.h"
echo "=== drm_mm ==="
grep -n "drm_mm_insert_node_generic\|drm_mm_init\|drm_mm_takedown\|drm_mm_remove_node\|drm_mm_node_allocated\|drm_mm_for_each_node" "$K/include/drm/drm_mm.h" | head -20
echo "=== drm_gem_shmem_object fields 6.1 ==="
curl -sS -m 30 "https://raw.githubusercontent.com/torvalds/linux/v6.1/include/drm/drm_gem_shmem_helper.h" | sed -n '/struct drm_gem_shmem_object {/,/};/p' | grep -n "vaddr\|vmap\|madv\|pages\|sgt\|base" | head -30

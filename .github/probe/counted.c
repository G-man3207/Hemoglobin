#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <stdio.h>
#include <stdlib.h>
kern_return_t mach_vm_page_range_query(vm_map_t, mach_vm_offset_t, mach_vm_size_t, mach_vm_address_t, mach_vm_size_t *);
int main(int n, char **a) { static int d[4096]; for (int i = 1; i < n; i++) { mach_port_t t; if (task_for_pid(mach_task_self(), atoi(a[i]), &t)) { printf("    %s: no way in\n", a[i]); continue; }
  task_vm_info_data_t v; mach_msg_type_number_t c = TASK_VM_INFO_COUNT; task_info(t, TASK_VM_INFO, (task_info_t)&v, &c); mach_vm_address_t at = 0; mach_vm_size_t size; double dirty = 0, again = 0, idle = 0, mb = vm_page_size / 1048576.0;
  for (;;) { vm_region_submap_info_data_64_t r; natural_t depth = 64; c = VM_REGION_SUBMAP_INFO_COUNT_64; if (mach_vm_region_recurse(t, &at, &size, &depth, (vm_region_recurse_info_t)&r, &c)) break; if (at >= 0x7000000000ull) break;
    if (r.share_mode != SM_EMPTY && !r.external_pager) for (mach_vm_size_t o = 0; o < size; o += 4096 * vm_page_size) { mach_vm_size_t left = (size - o) / vm_page_size, k = left < 4096 ? left : 4096; if (mach_vm_page_range_query(t, at + o, k * vm_page_size, (mach_vm_address_t)d, &k)) continue;
      for (mach_vm_size_t p = 0; p < k; p++) { int f = d[p]; if (!(f & 1)) continue; if (f & 0x800) { if (f & 8) again += mb; else idle += mb; } else if (f & 8) dirty += mb; } }
    at += size; }
  printf("    %s: counted %.1f MB, dirty %.1f, used again and not counted %.1f, given back and still there %.1f, resident %.1f\n", a[i], v.phys_footprint / 1048576.0, dirty, again, idle, v.resident_size / 1048576.0); } return 0; }

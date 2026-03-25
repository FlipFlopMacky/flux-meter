//
//  NetworkStats64.c
//  FluxMeter
//
//  sysctl + IFMIB_IFDATA で 64ビットのネットワーク統計を取得
//  4GB オーバーフローを回避
//

#include <sys/sysctl.h>
#include <net/if.h>
#include <net/if_mib.h>
#include <net/if_var.h>
#include <ifaddrs.h>
#include <string.h>

#define CTL_NET 4
#define PF_LINK 18
#define NETLINK_GENERIC 0
#define IFMIB_IFDATA 2
#define IFDATA_GENERAL 1

void get_network_stats_64(uint64_t *bytes_in, uint64_t *bytes_out) {
    *bytes_in = 0;
    *bytes_out = 0;

    struct ifaddrs *ifaddr = NULL;
    if (getifaddrs(&ifaddr) != 0) return;

    for (struct ifaddrs *ifa = ifaddr; ifa != NULL; ifa = ifa->ifa_next) {
        if (ifa->ifa_addr == NULL || ifa->ifa_addr->sa_family != AF_LINK)
            continue;

        const char *name = ifa->ifa_name;
        if (strncmp(name, "lo", 2) == 0)
            continue;

        unsigned int idx = if_nametoindex(name);
        if (idx == 0) continue;

        int mib[6] = { CTL_NET, PF_LINK, NETLINK_GENERIC, IFMIB_IFDATA, (int)idx, IFDATA_GENERAL };
        struct ifmibdata ifmd;
        size_t len = sizeof(ifmd);

        if (sysctl(mib, 6, &ifmd, &len, NULL, 0) == 0) {
            *bytes_in += ifmd.ifmd_data.ifi_ibytes;
            *bytes_out += ifmd.ifmd_data.ifi_obytes;
        }
    }

    freeifaddrs(ifaddr);
}

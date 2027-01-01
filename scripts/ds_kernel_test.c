#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <errno.h>
#include <fcntl.h>
#include <sched.h>
#include <signal.h>
#include <stddef.h>
#include <sys/mount.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <sys/utsname.h>
#include <sys/wait.h>
#include <sys/prctl.h>
#include <sys/xattr.h>
#include <sys/socket.h>
#include <sys/ipc.h>
#include <sys/msg.h>
#include <sys/shm.h>
#include <sys/sem.h>
#include <net/if.h>
#include <mqueue.h>
#include <linux/netlink.h>
#include <linux/rtnetlink.h>
#include <linux/if_link.h>
#include <linux/veth.h>
#include <linux/if_arp.h>
#include <linux/seccomp.h>
#include <linux/filter.h>

static int fails = 0;

static void report(const char *name, int ok, const char *detail) {
    printf("TEST %-28s %s%s%s\n", name, ok ? "OK" : "FAIL",
           detail && *detail ? " " : "", detail ? detail : "");
    if (!ok) fails++;
}

static int check_ns(int flag, const char *name) {
    pid_t p = fork();
    if (p == 0) {
        if (unshare(flag) == 0) _exit(0);
        _exit(errno ? errno : 1);
    }
    int st = 0;
    waitpid(p, &st, 0);
    int code = WIFEXITED(st) ? WEXITSTATUS(st) : -1;
    char d[64] = "";
    if (code > 0) snprintf(d, sizeof(d), "(%s)", strerror(code));
    report(name, code == 0, d);
    return code == 0;
}

static void mkdir_p(const char *p) { mkdir(p, 0755); }

static int mount_ok(const char *src, const char *tgt, const char *fstype,
                    unsigned long flags, const char *data) {
    mkdir_p(tgt);
    if (mount(src, tgt, fstype, flags, data) == 0) return 1;
    printf("  mount %s on %s failed: %s\n", fstype, tgt, strerror(errno));
    return 0;
}

struct nlreq {
    struct nlmsghdr n;
    struct ifinfomsg i;
    char buf[1024];
};

static struct rtattr *nl_addattr(struct nlmsghdr *n, size_t maxlen, int type,
                                 const void *data, int alen) {
    int len = RTA_LENGTH(alen);
    struct rtattr *rta;
    if (NLMSG_ALIGN(n->nlmsg_len) + RTA_ALIGN(len) > maxlen) return NULL;
    rta = (struct rtattr *)((char *)n + NLMSG_ALIGN(n->nlmsg_len));
    rta->rta_type = type;
    rta->rta_len = len;
    if (alen) memcpy(RTA_DATA(rta), data, alen);
    n->nlmsg_len = NLMSG_ALIGN(n->nlmsg_len) + RTA_ALIGN(len);
    return rta;
}

static struct rtattr *nl_nest_start(struct nlmsghdr *n, size_t maxlen, int type) {
    return nl_addattr(n, maxlen, type, NULL, 0);
}

static void nl_nest_end(struct nlmsghdr *n, struct rtattr *nest) {
    nest->rta_len = (char *)n + NLMSG_ALIGN(n->nlmsg_len) - (char *)nest;
}

static int nl_talk(struct nlmsghdr *n) {
    int fd = socket(AF_NETLINK, SOCK_RAW, NETLINK_ROUTE);
    if (fd < 0) return -errno;
    struct sockaddr_nl sa = { .nl_family = AF_NETLINK };
    n->nlmsg_flags |= NLM_F_REQUEST | NLM_F_ACK;
    n->nlmsg_seq = 1;
    if (sendto(fd, n, n->nlmsg_len, 0, (struct sockaddr *)&sa, sizeof(sa)) < 0) {
        int e = -errno; close(fd); return e;
    }
    char buf[4096];
    int len = recv(fd, buf, sizeof(buf), 0);
    close(fd);
    if (len < 0) return -errno;
    struct nlmsghdr *h = (struct nlmsghdr *)buf;
    if (h->nlmsg_type == NLMSG_ERROR) {
        struct nlmsgerr *e = (struct nlmsgerr *)NLMSG_DATA(h);
        return e->error;
    }
    return 0;
}

static int create_veth(const char *a, const char *b) {
    struct nlreq req;
    memset(&req, 0, sizeof(req));
    req.n.nlmsg_len = NLMSG_LENGTH(sizeof(struct ifinfomsg));
    req.n.nlmsg_type = RTM_NEWLINK;
    req.n.nlmsg_flags = NLM_F_CREATE | NLM_F_EXCL;
    req.i.ifi_family = AF_UNSPEC;
    nl_addattr(&req.n, sizeof(req), IFLA_IFNAME, a, strlen(a) + 1);
    struct rtattr *li = nl_nest_start(&req.n, sizeof(req), IFLA_LINKINFO);
    nl_addattr(&req.n, sizeof(req), IFLA_INFO_KIND, "veth", 5);
    struct rtattr *id = nl_nest_start(&req.n, sizeof(req), IFLA_INFO_DATA);
    struct rtattr *peer = nl_nest_start(&req.n, sizeof(req), VETH_INFO_PEER);
    struct ifinfomsg pi;
    memset(&pi, 0, sizeof(pi));
    pi.ifi_family = AF_UNSPEC;
    memcpy((char *)&req.n + NLMSG_ALIGN(req.n.nlmsg_len), &pi, sizeof(pi));
    req.n.nlmsg_len = NLMSG_ALIGN(req.n.nlmsg_len) + sizeof(pi);
    nl_addattr(&req.n, sizeof(req), IFLA_IFNAME, b, strlen(b) + 1);
    nl_nest_end(&req.n, peer);
    nl_nest_end(&req.n, id);
    nl_nest_end(&req.n, li);
    return nl_talk(&req.n);
}

static int create_kind(const char *name, const char *kind, int link_ifindex,
                       int macvlan_mode) {
    struct nlreq req;
    memset(&req, 0, sizeof(req));
    req.n.nlmsg_len = NLMSG_LENGTH(sizeof(struct ifinfomsg));
    req.n.nlmsg_type = RTM_NEWLINK;
    req.n.nlmsg_flags = NLM_F_CREATE | NLM_F_EXCL;
    req.i.ifi_family = AF_UNSPEC;
    if (link_ifindex) req.i.ifi_index = 0;
    nl_addattr(&req.n, sizeof(req), IFLA_IFNAME, name, strlen(name) + 1);
    if (link_ifindex) nl_addattr(&req.n, sizeof(req), IFLA_LINK, &link_ifindex, sizeof(link_ifindex));
    struct rtattr *li = nl_nest_start(&req.n, sizeof(req), IFLA_LINKINFO);
    nl_addattr(&req.n, sizeof(req), IFLA_INFO_KIND, kind, strlen(kind) + 1);
    if (macvlan_mode >= 0) {
        struct rtattr *id = nl_nest_start(&req.n, sizeof(req), IFLA_INFO_DATA);
        nl_addattr(&req.n, sizeof(req), IFLA_MACVLAN_MODE, &macvlan_mode, sizeof(macvlan_mode));
        nl_nest_end(&req.n, id);
    }
    nl_nest_end(&req.n, li);
    return nl_talk(&req.n);
}

int main(void) {
    struct utsname u;
    uname(&u);
    printf("KERNEL %s %s\n", u.release, u.version);

    mkdir_p("/proc"); mkdir_p("/sys"); mkdir_p("/dev"); mkdir_p("/tmp");
    mount_ok("proc", "/proc", "proc", 0, NULL);
    mount_ok("sysfs", "/sys", "sysfs", 0, NULL);
    mount_ok("devtmpfs", "/dev", "devtmpfs", 0, NULL);
    report("devtmpfs /dev/null", access("/dev/null", F_OK) == 0, "");
    report("devtmpfs mount (2nd)", mount_ok("devtmpfs", "/tmp/dev2", "devtmpfs", 0, NULL), "");
    report("devpts mount", mount_ok("devpts", "/dev/pts", "devpts", 0, NULL), "");
    report("mqueue mount", mount_ok("mqueue", "/dev/mqueue", "mqueue", 0, NULL), "");
    report("cgroup2 mount", mount_ok("cgroup2", "/sys/fs/cgroup", "cgroup2", 0, NULL), "");

    char buf[512] = "";
    int fd = open("/sys/fs/cgroup/cgroup.controllers", O_RDONLY);
    if (fd >= 0) { int n = read(fd, buf, sizeof(buf) - 1); if (n > 0) buf[n] = 0; close(fd); }
    report("cgroup2 controllers", strstr(buf, "memory") && strstr(buf, "cpu") && strstr(buf, "cpuset"), buf);

    check_ns(CLONE_NEWNS, "ns mnt");
    check_ns(CLONE_NEWUTS, "ns uts");
    check_ns(CLONE_NEWIPC, "ns ipc");
    check_ns(CLONE_NEWPID, "ns pid");
    check_ns(CLONE_NEWNET, "ns net");
    check_ns(CLONE_NEWUSER, "ns user");
    check_ns(CLONE_NEWCGROUP, "ns cgroup");

    int msg = msgget(IPC_PRIVATE, 0600 | IPC_CREAT);
    report("SYSVIPC msgget", msg >= 0, msg >= 0 ? "" : strerror(errno));
    if (msg >= 0) msgctl(msg, IPC_RMID, NULL);
    int shm = shmget(IPC_PRIVATE, 4096, 0600 | IPC_CREAT);
    report("SYSVIPC shmget", shm >= 0, shm >= 0 ? "" : strerror(errno));
    if (shm >= 0) shmctl(shm, IPC_RMID, NULL);
    int sem = semget(IPC_PRIVATE, 1, 0600 | IPC_CREAT);
    report("SYSVIPC semget", sem >= 0, sem >= 0 ? "" : strerror(errno));
    if (sem >= 0) semctl(sem, 0, IPC_RMID);

    struct mq_attr attr = { .mq_maxmsg = 4, .mq_msgsize = 64 };
    mqd_t mq = mq_open("/dstest", O_CREAT | O_RDWR, 0600, &attr);
    report("POSIX mqueue mq_open", mq != (mqd_t)-1, mq != (mqd_t)-1 ? "" : strerror(errno));
    if (mq != (mqd_t)-1) { mq_close(mq); mq_unlink("/dstest"); }

    struct sock_filter filter[] = { BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ALLOW) };
    struct sock_fprog prog = { .len = 1, .filter = filter };
    prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0);
    int sr = prctl(PR_SET_SECCOMP, SECCOMP_MODE_FILTER, &prog);
    report("seccomp filter", sr == 0, sr == 0 ? "" : strerror(errno));

    mkdir_p("/tmp/lower"); mkdir_p("/tmp/upper"); mkdir_p("/tmp/work"); mkdir_p("/tmp/merged");
    report("overlayfs mount", mount_ok("overlay", "/tmp/merged", "overlay", 0,
           "lowerdir=/tmp/lower,upperdir=/tmp/upper,workdir=/tmp/work"), "");

    report("tmpfs mount", mount_ok("tmpfs", "/tmp/t", "tmpfs", 0, NULL), "");
    int tf = open("/tmp/t/f", O_CREAT | O_RDWR, 0600);
    if (tf >= 0) close(tf);
    int xr = setxattr("/tmp/t/f", "trusted.test", "1", 1, 0);
    report("tmpfs trusted xattr", xr == 0, xr == 0 ? "" : strerror(errno));

    int r = create_veth("veth0", "veth1");
    report("netlink veth pair", r == 0, r == 0 ? "" : strerror(-r));
    r = create_kind("br0", "bridge", 0, -1);
    report("netlink bridge", r == 0, r == 0 ? "" : strerror(-r));
    int lower = if_nametoindex("veth0");
    r = create_kind("mac0", "macvlan", lower, MACVLAN_MODE_BRIDGE);
    report("netlink macvlan", r == 0, r == 0 ? "" : strerror(-r));

    printf("RESULT %s (%d failures)\n", fails == 0 ? "ALL_OK" : "FAILURES", fails);
    fflush(stdout);
    return fails ? 1 : 0;
}

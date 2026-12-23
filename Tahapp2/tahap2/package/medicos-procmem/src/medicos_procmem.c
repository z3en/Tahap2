// SPDX-License-Identifier: GPL-2.0
/*
 * medicos_procmem: /proc/medicos_topmem
 * Menampilkan N proses dengan memori (RSS) terbesar, disertai token kelompok.
 */
#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/init.h>
#include <linux/proc_fs.h>
#include <linux/seq_file.h>
#include <linux/sched.h>
#include <linux/sched/signal.h>
#include <linux/sched/task.h>
#include <linux/rcupdate.h>
#include <linux/mm.h>

#define PROC_NAME "medicos_topmem"
#define MAX_N     16

static int top_n = 5;
module_param_named(n, top_n, int, 0444);
MODULE_PARM_DESC(n, "Jumlah proses teratas yang ditampilkan (1-16)");

static char *token = "TOKEN-BELUM-DIISI";
module_param(token, charp, 0444);
MODULE_PARM_DESC(token, "Token unik kelompok");

struct entry {
	pid_t pid;
	unsigned long rss_kb;
	char comm[TASK_COMM_LEN];
};

static int medicos_show(struct seq_file *m, void *v)
{
	struct entry top[MAX_N];
	struct task_struct *p;
	int count = 0, i, j, limit;

	limit = clamp(top_n, 1, MAX_N);

	rcu_read_lock();
	for_each_process(p) {
		struct mm_struct *mm;
		unsigned long rss = 0;

		/* task_lock menjaga p->mm dari pelepasan saat proses exit */
		task_lock(p);
		mm = p->mm;
		if (mm)
			rss = get_mm_rss(mm) << (PAGE_SHIFT - 10);
		task_unlock(p);

		if (!rss)
			continue;

		/* cari posisi sisip, urutan menurun menurut RSS */
		for (i = 0; i < count && top[i].rss_kb >= rss; i++)
			;
		if (i >= limit)
			continue;
		if (count < limit)
			count++;
		for (j = count - 1; j > i; j--)
			top[j] = top[j - 1];

		top[i].pid = p->pid;
		top[i].rss_kb = rss;
		get_task_comm(top[i].comm, p);
	}
	rcu_read_unlock();

	seq_printf(m, "MedicOS: %d proses dengan memori terbesar (RSS)\n", limit);
	seq_printf(m, "token: %s\n", token);
	seq_printf(m, "%-4s %-7s %-10s %s\n", "No", "PID", "RSS(kB)", "Nama");
	for (i = 0; i < count; i++)
		seq_printf(m, "%-4d %-7d %-10lu %s\n", i + 1, top[i].pid,
			   top[i].rss_kb, top[i].comm);

	return 0;
}

static int medicos_open(struct inode *inode, struct file *file)
{
	return single_open(file, medicos_show, NULL);
}

static const struct proc_ops medicos_ops = {
	.proc_open    = medicos_open,
	.proc_read    = seq_read,
	.proc_lseek   = seq_lseek,
	.proc_release = single_release,
};

static int __init medicos_init(void)
{
	if (!proc_create(PROC_NAME, 0444, NULL, &medicos_ops))
		return -ENOMEM;
	pr_info("medicos_procmem: /proc/%s siap (token=%s)\n", PROC_NAME, token);
	return 0;
}

static void __exit medicos_exit(void)
{
	remove_proc_entry(PROC_NAME, NULL);
	pr_info("medicos_procmem: dilepas\n");
}

module_init(medicos_init);
module_exit(medicos_exit);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Kelompok MedicOS");
MODULE_DESCRIPTION("MedicOS: /proc/medicos_topmem, N proses dengan memori terbesar");

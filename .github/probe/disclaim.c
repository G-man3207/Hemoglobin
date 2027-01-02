#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
extern int responsibility_spawnattrs_setdisclaim(posix_spawnattr_t *a, int on); extern char **environ;
int main(int argc, char **argv) {
    posix_spawnattr_t a; posix_spawnattr_init(&a); int e = responsibility_spawnattrs_setdisclaim(&a, 1); if (e) fprintf(stderr, "disclaim: %d\n", e);
    pid_t p; e = posix_spawn(&p, argv[1], NULL, &a, argv + 1, environ); if (e) return 99;
    int s; waitpid(p, &s, 0); return WIFEXITED(s) ? WEXITSTATUS(s) : 98;
}

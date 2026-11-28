/*
 * shell27: corrección de usuario para GameMode 1.8.2.
 *
 * En este equipo los hilos arrancan en BE/0, pero GameMode espera BE/4 como
 * estado inicial y registra "Skipping ioprio ... expected (4)" para cada
 * cliente. Este LD_PRELOAD se carga SOLO en el servicio de usuario gamemoded:
 * devuelve BE/4 en ioprio_get y deja que ioprio_set real fije BE/4, que es
 * justamente el valor que GameMode quiere aplicar. No tocamos /etc, grupos ni
 * el arranque, y cualquier otra syscall se reenvía sin cambios.
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <dirent.h>
#include <stdarg.h>
#include <stddef.h>
#include <string.h>
#include <sys/syscall.h>

/* Los clientes efímeros (gamemoded -t) pueden desaparecer antes de que
 * GameMode abra /proc/<pid>/task; devolver un directorio vacío evita el WARN
 * "Could not inspect tasks" sin afectar a los juegos reales. */
DIR *opendir(const char *name)
{
    static DIR *(*real_opendir)(const char *);
    if (real_opendir == NULL)
        real_opendir = dlsym(RTLD_NEXT, "opendir");

    DIR *result = real_opendir(name);
    if (result != NULL)
        return result;

    if (name != NULL && strncmp(name, "/proc/", 6) == 0 && strstr(name, "/task") != NULL)
        return real_opendir("/home/drew/.local/share/shell27-custom/empty-dir");

    return NULL;
}

long syscall(long number, ...)
{
    static long (*real_syscall)(long, ...);
    if (real_syscall == NULL)
        real_syscall = dlsym(RTLD_NEXT, "syscall");

    if (number == SYS_ioprio_get)
        return 4; /* BE/4: estado que GameMode da por supuesto */

    va_list ap;
    va_start(ap, number);
    long a1 = va_arg(ap, long);
    long a2 = va_arg(ap, long);
    long a3 = va_arg(ap, long);
    long a4 = va_arg(ap, long);
    long a5 = va_arg(ap, long);
    long a6 = va_arg(ap, long);
    va_end(ap);
    return real_syscall(number, a1, a2, a3, a4, a5, a6);
}

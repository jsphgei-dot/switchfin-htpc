/* Test only: counts the frames where libmpv is asked to draw while GL_BLEND is on, into the file in GL_STATE_LOG */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>

#define GL_BLEND 0x0BE2

int mpv_render_context_render(void *context, void *params)
{
    static int (*render)(void *, void *);
    static unsigned char (*enabled)(unsigned);
    static long frames, blended;
    if (!render) {
        void *(*address)(const char *) = dlsym(RTLD_DEFAULT, "SDL_GL_GetProcAddress");
        render = dlsym(RTLD_NEXT, "mpv_render_context_render");
        enabled = address("glIsEnabled");
    }
    frames++;
    blended += enabled(GL_BLEND);
    FILE *log = fopen(getenv("GL_STATE_LOG"), "w");
    if (log) {
        fprintf(log, "%ld %ld\n", frames, blended);
        fclose(log);
    }
    return render(context, params);
}

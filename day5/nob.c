#define NOB_IMPLEMENTATION
#include "nob.h"

int main(int argc, char **argv) {
    GO_REBUILD_URSELF(argc, argv);
    Cmd cmd = {0};

    nob_cc(&cmd);
    nob_cc_flags(&cmd);
    cmd_append(&cmd, "-ggdb");
    nob_cc_output(&cmd, "day5");
    nob_cc_inputs(&cmd, "day5.c");
    if (!cmd_run(&cmd)) return 1;

    return 0;
}

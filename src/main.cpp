#define TB_IMPL
#include "termbox2.h"

#include <cstdio>

int main() {
    if (tb_init() != TB_OK) {
        return 1;
    }

    tb_clear();

    tb_printf(
        2, 2,
        TB_WHITE,
        TB_DEFAULT,
        "Hello, termbox2!"
    );

    tb_printf(
        2, 3,
        TB_GREEN,
        TB_DEFAULT,
        "Width: %d, Height: %d",
        tb_width(),
        tb_height()
    );

    tb_present();

    struct tb_event event;
    tb_poll_event(&event);

    tb_shutdown();

    return 0;
}

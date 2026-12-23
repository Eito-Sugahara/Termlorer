#define TB_IMPL
#include "termbox2.h"

#include <cstdio>

int main() {
    if (tb_init() != TB_OK) {
        return 1;
    }

    bool running = false;

    while (running) {
        /*
         * Drawing
        */

        // Clear
        tb_clear();

        // present
        tb_present();

        /*
         * Event
        */
        struct tb_event event;
        tb_poll_event(&event);

        /*
         * Keyboard Input
        */
        if (event.type == TB_EVENT_KEY) {
            if (event.key == TB_KEY_ESC) {
                running = false;
            }
        }
    }

    tb_shutdown();

    return 0;
}

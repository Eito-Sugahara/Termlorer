#define TB_IMPL
#include "termbox2.h"

#include <cstdio>
#include <filesystem>
#include <iostream>
#include <string>

const char* footer_text[] = {
    "←: Parent directory  →: Into this directory  Esc: Cancel moving  Q: Enter cd"
};

int main() {
    if (tb_init() != TB_OK) {
        return 1;
    }

    const int width = tb_width();
    const int height = tb_height();

    std::filesystem::path pre_path = std::filesystem::current_path();
    std::filesystem::path current_path = pre_path;

    bool is_quit = false;

    bool running = true;

    while (running) {
        /*
         * Drawing
        */

        // Clear
        tb_clear();

        // Title Bar
        for (int x = 0; x < (width - 9) / 2; x++)
            tb_set_cell(x, 0, ' ', TB_DEFAULT | TB_REVERSE, TB_DEFAULT);
        tb_print((width - 9) / 2, 0, TB_DEFAULT | TB_REVERSE, TB_DEFAULT, "Termlorer");
        for (int x = (width - 9) / 2 + 9; x < width; x++)
            tb_set_cell(x, 0, ' ', TB_DEFAULT | TB_REVERSE, TB_DEFAULT);

        // Footer
        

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
                is_quit = false;
                running = false;
            }
            if (event.ch == 'q') {
                is_quit = true;
                running = false;
            }
        }
    }

    tb_shutdown();

    if (is_quit) std::cout << current_path.string();
    else std::cout << pre_path.string();

    return 0;
}

#define TB_IMPL
#include "termbox2.h"

#include <cstdio>
#include <filesystem>
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>

namespace fs = std::filesystem;

std::string footer_text[] = {
    "←: Parent directory  →: Into this directory  Esc: Cancel moving  Q: Enter cd"
};

int footer_text_size[] = {
    76
};

void getFoldersAndFiles(const fs::path& p, std::vector<std::string>& ls_folders, std::vector<std::string>& ls_files) {
    ls_folders.clear();
    ls_files.clear();
    for (const auto& entry : fs::directory_iterator(p)) {
        if (entry.is_directory()) ls_folders.push_back(entry.path().filename().string());
        else ls_files.push_back(entry.path().filename().string());
    }
    std::sort(ls_folders.begin(), ls_folders.end());
    std::sort(ls_files.begin(), ls_files.end());
}

size_t getStringCount(const std::string& s) {
    size_t count = 0;
    for (size_t i = 0; i < s.size();) {
        unsigned char c = s[i];

        size_t length = 1;

        if ((c & 0xE0) == 0xC0) length = 2;
        else if ((c & 0xF0) == 0xE0) length = 3;
        else if ((c & 0xF8) == 0xF0) length = 4;

        i += length;
        ++count;
    }
    return count;
}

int main() {
    if (tb_init() != TB_OK) {
        return 1;
    }

    fs::path pre_path = fs::current_path();
    fs::path current_path = pre_path;

    bool is_quit = false;

    bool running = true;

    std::vector<std::string> ls_files = {};
    std::vector<std::string> ls_folders = {};
    int selected_index = 0;
    int dy = 0;

    getFoldersAndFiles(current_path, ls_folders, ls_files);

    while (running) {
        const int width = tb_width();
        const int height = tb_height();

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
        
        // Path bar
        int path_size = static_cast<int>(getStringCount(current_path.string()));
        tb_print((width - path_size) / 2, 1, TB_DEFAULT | TB_REVERSE, TB_DEFAULT, current_path.string().c_str());

        // Preview
        int view_rows = std::max(0, height - 3);
        int total_items = static_cast<int>(ls_folders.size() + ls_files.size());

        if (total_items == 0) {
            selected_index = 0;
            dy = 0;
        } else {
            selected_index = std::clamp(selected_index, 0, total_items - 1);
        }

        if (total_items == 0 || view_rows == 0 || total_items <= view_rows) {
            dy = 0;
        } else {
            if (selected_index < dy) {
                dy = selected_index;
            } else if (selected_index >= dy + view_rows) {
                dy = selected_index - view_rows + 1;
            }
            dy = std::clamp(dy, 0, total_items - view_rows);
        }

        int y = 2;

        for (int row = 0; row < view_rows; row++) {
            int i = dy + row;
            if (i >= total_items) break;

            if (i < static_cast<int>(ls_folders.size())) {
                if (selected_index == i) {
                    tb_print(5, y, TB_GREEN | TB_REVERSE, TB_DEFAULT, "Folder: ");
                    tb_print(13, y, TB_DEFAULT | TB_REVERSE, TB_DEFAULT, ls_folders[i].c_str());
                } else {
                    tb_print(5, y, TB_GREEN, TB_DEFAULT, "Folder: ");
                    tb_print(13, y, TB_DEFAULT, TB_DEFAULT, ls_folders[i].c_str());
                }
            } else {
                int file_index = i - static_cast<int>(ls_folders.size());
                if (selected_index == i) {
                    tb_print(5, y, TB_BLUE | TB_REVERSE, TB_DEFAULT, "File: ");
                    tb_print(13, y, TB_DEFAULT | TB_REVERSE, TB_DEFAULT, ls_files[file_index].c_str());
                } else {
                    tb_print(5, y, TB_BLUE, TB_DEFAULT, "File: ");
                    tb_print(13, y, TB_DEFAULT, TB_DEFAULT, ls_files[file_index].c_str());
                }
            }

            y++;
        }

        // Footer
        int footer_size = footer_text_size[0];
        for (int x = 0; x < (width - footer_size) / 2; x++)
            tb_set_cell(x, height - 1, ' ', TB_DEFAULT | TB_REVERSE, TB_DEFAULT);
        tb_print((width - footer_size) / 2, height - 1, TB_DEFAULT | TB_REVERSE, TB_DEFAULT, footer_text[0].c_str());
        for (int x = (width - footer_size) / 2 + footer_size; x < width; x++)
            tb_set_cell(x, height - 1, ' ', TB_DEFAULT | TB_REVERSE, TB_DEFAULT);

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
            // Quiting
            if (event.key == TB_KEY_ESC) {
                is_quit = false;
                running = false;
            }
            if (event.ch == 'q') {
                is_quit = true;
                running = false;
            }

            // Dir moving
            if (event.key == TB_KEY_ARROW_LEFT) {
                if (current_path != "/") {
                    std::string folder_name = current_path.filename().string();
                    current_path = current_path.parent_path();
                    getFoldersAndFiles(current_path, ls_folders, ls_files);
                    auto it = std::find(ls_folders.begin(), ls_folders.end(), folder_name);
                    if (it != ls_folders.end()) {
                        selected_index = static_cast<int>(std::distance(ls_folders.begin(), it));
                    } else {
                        selected_index = 0;
                    }
                }
            }
            if (event.key == TB_KEY_ARROW_RIGHT) {
                if (selected_index < ls_folders.size()) {
                    current_path = current_path.string() + "/" + ls_folders[selected_index];
                    selected_index = 0;
                    getFoldersAndFiles(current_path, ls_folders, ls_files);
                }
            }
            
            // Selecting
            if (event.key == TB_KEY_ARROW_UP) {
                const int total_items = static_cast<int>(ls_folders.size() + ls_files.size());
                if (total_items > 0) {
                    selected_index = selected_index == 0 ? total_items - 1 : selected_index - 1;
                }
            }
            if (event.key == TB_KEY_ARROW_DOWN) {
                const int total_items = static_cast<int>(ls_folders.size() + ls_files.size());
                if (total_items > 0) {
                    selected_index = selected_index == total_items - 1 ? 0 : selected_index + 1;
                }
            }
        }
    }

    tb_shutdown();

    if (is_quit) std::cout << current_path.string();
    else std::cout << pre_path.string();

    return 0;
}

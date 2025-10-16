/* SPDX-License-Identifier: BSD-2-Clause */
module si18n::loader;

import std::io::file, std::core::mem::allocator;
import std::collections::list;

struct TranslationHeader @packed {
    char[4] magic;
    char[2] language_code;
    ushort entry_count;
}

struct VariationHeader @packed {
    char[4] magic;
    char[2] country_code;
}

fn String[]? translations(Allocator alloc, String path)
{
    File trn = file::open(path, "r")!;

    TranslationHeader header;
    trn.read(@as_char_view(header))!;

    if (&header.magic != "TRNS") return {};

    String[] arr = allocator::new_array(alloc, String, header.entry_count);

    for (int i = 0; i < header.entry_count; i++) {
        ushort len;
        trn.read(@as_char_view(len))!;

        arr[i] = (String) allocator::new_array(alloc, char, len);
        if (len == 0) continue;

        trn.read(arr[i])!;
    }

    return arr;
}

fn void? load_on_top(Allocator alloc, String path, String code, String[] old)
{
    File trn = file::open(path, "r")!;

    TranslationHeader header;
    trn.read(@as_char_view(header))!;

    if (&header.magic != "TRNS") return;

    for (int i = 0; i < header.entry_count; i++) {
        ushort len;
        trn.read(@as_char_view(len))!;

        if (len == 0) continue;
        allocator::free(alloc, old[i]);
        old[i] = (String) allocator::new_array(alloc, char, len);

        trn.read(old[i])!;
    }

    while (!trn.eof()) {
        VariationHeader vheader;
        bool load = false;
        trn.read(@as_char_view(vheader))!;
        
        if (&vheader.magic != "VARI") { return; }
        else if (&vheader.country_code == code) { load = true; }

        for (int i = 0; i < header.entry_count; i++) {
            ushort len;
            trn.read(@as_char_view(len))!;

            if (len == 0) { continue; }
            else if (load) {
                allocator::free(alloc, old[i]);
                old[i] = (String) allocator::new_array(alloc, char, len);

                trn.read(old[i])!;
            } else {
                trn.seek(len, CURSOR)!;
            }
        }
    }
}
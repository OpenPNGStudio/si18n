/* SPDX-License-Identifier: BSD-2-Clause */
module compiler::compile;

import std::io::file, std::encoding::json, std::collections::object;
import std::sort, std::io::path;

faultdef WRONG_LANGUAGE_CODE, WRONG_COUNTRY_CODE, NOT_OBJECT, NOT_STRING;

struct TranslationHeader @packed {
    char[4] magic;
    char[2] language_code;
    ushort entry_count;
}

struct VariationHeader @packed {
    char[4] magic;
    char[2] country_code;
}

fn void? template(String in_path, String out_path)
{
    TranslationHeader header = {
        .magic = "TRNS",
        .language_code = "en",
        .entry_count = 0,
    };

    File in = file::open(in_path, "r")!;
    File out = file::open(out_path, "w")!;

    @pool() {
        Path in_p = path::temp(in_path)!;
        String basename = in_p.basename();
        usz index = basename.index_of_char('.')!;

        if (index != 2) return WRONG_LANGUAGE_CODE?;
        header.language_code = basename[0:2];

        Object *root = json::tparse(&in)!;
        if (!root.is_map()) return NOT_OBJECT?;

        Object *base = root.get("base")!;
        if (!base.is_map()) return NOT_OBJECT?;

        String[] keys = base.map.tkeys();
        header.entry_count = (ushort) keys.len;

        out.write(@as_char_view(header))!;

        sort::quicksort(keys);

        foreach (key : keys) {
            ushort len = (ushort) key.len;
            out.write(@as_char_view(len))!;
            out.write(key)!;
        }

        if (try Object *variants = root.get("variants")) {
            if (!variants.is_map()) return NOT_OBJECT?;

            variants.map.@each(; String key, Object *value) {
                if (!value.is_map()) return NOT_OBJECT?;

                if (key.len != 2) return WRONG_COUNTRY_CODE?;

                VariationHeader vheader = {
                    .magic = "VARI",
                    .country_code = key[0:2],
                };

                out.write(@as_char_view(vheader))!;

                foreach (base_key : keys) {
                    if (try Object* val = value.get(base_key)) {
                        if (!val.is_string()) return NOT_STRING?;
                        String v = val.s;
                        ushort len = (ushort) v.len;

                        out.write(@as_char_view(len))!;
                        out.write(v)!;
                    } else {
                        ushort tmp = 0;
                        out.write(@as_char_view(tmp))!;
                    }
                }
            };
        }
    };

    out.close()!;
}

fn void? with_template(String in_path, String template_path, String out_path)
{
    TranslationHeader header = {
        .magic = "TRNS",
        .language_code = "en",
        .entry_count = 0,
    };

    File in = file::open(in_path, "r")!;
    File templ = file::open(template_path, "r")!;
    File out = file::open(out_path, "w")!;

    @pool() {
        Path in_p = path::temp(in_path)!;
        String basename = in_p.basename();
        usz index = basename.index_of_char('.')!;

        if (index != 2) return WRONG_LANGUAGE_CODE?;
        header.language_code = basename[0:2];

        Object *root = json::tparse(&in)!;
        if (!root.is_map()) return NOT_OBJECT?;

        Object *base = root.get("base")!;
        if (!base.is_map()) return NOT_OBJECT?;

        Object *templ_root = json::tparse(&templ)!;
        if (!templ_root.is_map()) return NOT_OBJECT?;

        Object *templ_base = templ_root.get("base")!;
        if (!templ_base.is_map()) return NOT_OBJECT?;

        String[] keys = templ_base.map.tkeys();
        header.entry_count = (ushort) keys.len;

        out.write(@as_char_view(header))!;

        sort::quicksort(keys);

        foreach (key : keys) {
            if (try Object *translation = base.get(key)) {
                if (!translation.is_string()) return NOT_STRING?;
                String s = translation.s;
                ushort len = (ushort) s.len;
                out.write(@as_char_view(len))!;
                out.write(s)!;
            } else {
                ushort tmp = 0;
                out.write(@as_char_view(tmp))!;
            }
        }

        if (try Object *variants = root.get("variants")) {
            if (!variants.is_map()) return NOT_OBJECT?;

            variants.map.@each(; String key, Object *value) {
                if (!value.is_map()) return NOT_OBJECT?;

                if (key.len != 2) return WRONG_COUNTRY_CODE?;

                VariationHeader vheader = {
                    .magic = "VARI",
                    .country_code = key[0:2],
                };

                out.write(@as_char_view(vheader))!;

                foreach (base_key : keys) {
                    if (try Object* val = value.get(base_key)) {
                        if (!val.is_string()) return NOT_STRING?;
                        String v = val.s;
                        ushort len = (ushort) v.len;

                        out.write(@as_char_view(len))!;
                        out.write(v)!;
                    } else {
                        ushort tmp = 0;
                        out.write(@as_char_view(tmp))!;
                    }
                }
            };
        }
    };
}
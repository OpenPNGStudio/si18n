/* SPDX-License-Identifier: BSD-2-Clause */
module si18n;

import std::io, std::core::string, std::collections::map;
import si18n::config, si18n::loader, si18n::locale;

String[] translations;
HashMap{String,String*} lookup_table;
HashMap{void*,String*} ptr_lookup;

fn void? init()
{
    lookup_table.init(mem);
    ptr_lookup.init(mem);

    @pool() {
        String path = string::tformat("%s/%s.trn", config::cfg.translations_path, config::cfg.default_translation);
        translations = loader::translations(mem, path)!;

        foreach (i, str : translations) {
            lookup_table[str] = translations.ptr + i;
        }

        if (config::cfg.autoload_translations) {
            String lang_code = locale::get_language_code();
            String country_code = locale::get_country_code();
            path = string::tformat("%s/%s.trn", config::cfg.translations_path, lang_code);
            loader::load_on_top(mem, path, country_code, translations)!;
        }
    };
}

/* pointer to easily cache index */
fn String get(ZString str)
{
    if (try String *s = ptr_lookup[str]) return *s;
    if (try String *s = lookup_table[str.str_view()]) {
        ptr_lookup[str] = s;
        return *s;
    }

    return str.str_view();
}

fn String get_slow(ZString str)
{
    if (try String *s = lookup_table[str.str_view()]) return *s;
    return str.str_view();
}
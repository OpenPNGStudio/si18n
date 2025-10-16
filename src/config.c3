/* SPDX-License-Identifier: BSD-2-Clause */
module si18n::config;

struct Config {
    String translations_path;
    String default_translation;
    bool autoload_translations;
}

Config cfg;
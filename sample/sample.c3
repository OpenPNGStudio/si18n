/* SPDX-License-Identifier: BSD-2-Clause */
module sample;

import std::io;
import si18n, si18n::config;

fn void main()
{
    config::cfg.autoload_translations = true;
    config::cfg.default_translation = "en";
    config::cfg.translations_path = "./build";

    si18n::init()!!;

    io::printn(si18n::get("forest"));
    io::printn(si18n::get("color"));
    io::printn(si18n::get("gray"));
}
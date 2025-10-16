/* SPDX-License-Identifier: BSD-2-Clause */
module si18n::locale;

import libc;

fn String get_language_code() {
    $if env::WIN32:
    $error("Windows not yet supported");
    $else
    if (ZString lang = libc::getenv("LANG")) {
        return (String) lang[0:2];
    }
    $endif

    return "??";
}

fn String get_country_code() {
    $if env::WIN32:
    $error("Windows not yet supported");
    $else
    if (ZString lang = libc::getenv("LANG")) {
        return (String) lang[3:2];
    }
    $endif

    return "??";
}
/* SPDX-License-Identifier: BSD-2-Clause */
module compiler;

import std::io, std::os;

fn void main(String[] args)
{
    String in, out, lang;

    if (args.len < 3 || args.len > 4) {
        usage();
    }

    if (args.len == 3) {
        in = args[1];
        out = args[2];
    } else {
        in = args[1];
        lang = args[2];
        out = args[3];
    }

    if (lang) {
        abort("compiling against template not yet implemented");
    } else {
        compile::template(in, out)!!;
    }
}

fn void usage() @noreturn
{
    io::fprintfn(io::stderr(), "usage: compiler: template [translation] outfile");
    os::exit(1);
}
/* SPDX-License-Identifier: BSD-2-Clause */
module compiler::strcmp;

import std::math;

fn int stringcmp(String a, String b) @local
{
    int res;
    foreach (i, c : a[:math::min(a.len, b.len)]) {
        if (c > b[i]) {
            return 1;
        } else if (c < b[i]) {
            return -1;
        }
    }

    return compare_to(a.len, b.len);
}

fn int String.compare_to(self, String other) => stringcmp(self, other);
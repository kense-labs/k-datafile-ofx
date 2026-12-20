namespace datafile_ofx_core;

import std;

fn find_ofx(hay: const u8[:], start: i64, needle: const u8[:]) -> i64 {
    if needle.len == 0 || start + needle.len > hay.len { return -1; }
    for i in start..(hay.len - needle.len + 1) {
        var ok = true;
        for j in 0..needle.len {
            if hay[i + j] != needle[j] { ok = false; break; }
        }
        if ok { return i; }
    }
    return -1;
}

fn parse_amt(s: const u8[:], pos: i64) -> i64, bool {
    var p = pos;
    if p >= s.len { return 0, false; }
    var neg = false;
    if s[p] == 45 { neg = true; p += 1; }
    if p >= s.len || s[p] < 48 || s[p] > 57 { return 0, false; }
    var v: i64 = 0;
    while p < s.len && s[p] >= 48 && s[p] <= 57 {
        v = v * 10 + (s[p] as i64 - 48);
        p += 1;
    }
    return if neg { -v } else { v }, true;
}

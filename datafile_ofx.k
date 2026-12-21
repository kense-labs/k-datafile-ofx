namespace datafile_ofx;

import std;
import .internal.datafile_ofx_core;

struct OfxStatement {
    ok:         bool = false,
    rc:         i64  = 0,
    tx_count:   i64  = 0,
    net_amount: i64  = 0,
}

inline fn ofx_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "missing_ofx_open_or_close_tag"; }
    if rc == 2 { return "malformed_trnamt_value"; }
    return "empty_ofx_statement";
}

inline fn read_statement(doc: const u8[:]) -> OfxStatement {
    if datafile_ofx_core::find_ofx(doc, 0, "<OFX>") < 0 {
        return OfxStatement { ok: false, rc: 1, .. };
    }
    if datafile_ofx_core::find_ofx(doc, 0, "</OFX>") < 0 {
        return OfxStatement { ok: false, rc: 1, .. };
    }
    var pos: i64 = 0;
    var cnt: i64 = 0;
    var net: i64 = 0;
    while pos < doc.len {
        let hit = datafile_ofx_core::find_ofx(doc, pos, "<TRNAMT>");
        if hit < 0 { break; }
        let v, ok = datafile_ofx_core::parse_amt(doc, hit + 8);
        if !ok { return OfxStatement { ok: false, rc: 2, tx_count: cnt, net_amount: net }; }
        net += v;
        cnt += 1;
        pos = hit + 8;
    }
    if cnt == 0 {
        return OfxStatement { ok: false, rc: 3, .. };
    }
    return OfxStatement { ok: true, rc: 0, tx_count: cnt, net_amount: net };
}

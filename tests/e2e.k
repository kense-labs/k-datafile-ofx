import std;
import datafile_ofx from "..";

fn main() {
    let doc = "<OFX><STMTTRN><TRNAMT>500</TRNAMT></STMTTRN><STMTTRN><TRNAMT>-120</TRNAMT></STMTTRN></OFX>";
    let r = datafile_ofx::read_statement(doc);
    assert(r.ok && r.tx_count == 2 && r.net_amount == 380);

    let trunc = "<OFX><STMTTRN><TRNAMT>500</TRNAMT>";
    let rt = datafile_ofx::read_statement(trunc);
    assert(!rt.ok && rt.rc == 1);
    assert(datafile_ofx::ofx_diagnostic(rt.rc) == "missing_ofx_open_or_close_tag");

    let b1_open = datafile_ofx::read_statement("</OFX>");
    assert(!b1_open.ok && b1_open.rc == 1);
    let b3 = datafile_ofx::read_statement("<OFX></OFX>");
    assert(!b3.ok && b3.rc == 3);
    assert(datafile_ofx::ofx_diagnostic(0) == "ok");
    assert(datafile_ofx::ofx_diagnostic(2) == "malformed_trnamt_value");
    assert(datafile_ofx::ofx_diagnostic(3) == "empty_ofx_statement");
    print("E2E OK");
}

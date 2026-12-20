import std;
import datafile_ofx from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let docs: const u8[:][16] = [
        "<OFX><TRNAMT>100</OFX>",
        "<OFX><TRNAMT>100<TRNAMT>-40</OFX>",
        "<OFX><TRNAMT>0</OFX>",
        "<OFX><TRNAMT>-500</OFX>",
        "<OFX><TRNAMT>100",
        "<TRNAMT>100</OFX>",
        "<OFX></OFX>",
        "<OFX><TRNAMT>abc</OFX>",
        "",
        "<OFX><TRNAMT>10<TRNAMT>20<TRNAMT>30</OFX>",
        "<OFX><STMTTRN><TRNAMT>99</STMTTRN></OFX>",
        "<OFX><TRNAMT></OFX>",
        "<OFX><TRNAMT>-1</OFX>",
        "<OFX><TRNAMT>1<TRNAMT>-1</OFX>",
        "<OFX><TRNAMT>42",
        "<XML><TRNAMT>42</XML>",
    ];
    let exps: const bool[16] = [
        true, true, true, true,
        false, false, false, false, false,
        true, true, false, true, true, false, false,
    ];
    for i in 0..16 {
        let r = datafile_ofx::read_statement(docs[i]);
        let post = if exps[i] { r.rc == 0 && r.tx_count >= 1 } else { r.rc > 0 };
        law(i, exps[i], r.ok, post);
    }
}

namespace text_case;
import std;
import .internal.folds;
import .internal.text_utf8;
fn case_diagnostic(offset: i64) -> const u8[:] { return if offset < 0 { "ok" } else { "invalid UTF-8" }; }
fn locate(cp: i64) -> i64 {
    var lo = 0; var hi = folds::rows.len / 4;
    while lo < hi {
        let i = (lo + hi) / 2; let key = folds::rows[i * 4];
        if cp == key { return i * 4; }
        if cp < key { hi = i; } else { lo = i + 1; }
    }
    return -1;
}
fn fold_case(src: const u8[:], turkic: bool, out: u8[>..]&, origins: i64[>..]&) -> i64 {
    var d = text_utf8::Decoder { .. };
    if !text_utf8::feed(d, src) || !text_utf8::finish(d) { return text_utf8::offset(d); }
    var offset = 0;
    each_utf8(src) { cp =>
        let at = locate(cp);
        if turkic && (cp == 73 || cp == 304) { push_utf8(out, if cp == 73 { 305 } else { 105 }); origins.push(offset); }
        else if at < 0 { push_utf8(out, cp); origins.push(offset); }
        else { for i in 3 { let mapped = folds::rows[at + i + 1]; if mapped != 0 { push_utf8(out, mapped); origins.push(offset); } } }
        offset += if cp < 128 { 1 } else { if cp < 2048 { 2 } else { if cp < 65536 { 3 } else { 4 } } };
    }
    return -1;
}

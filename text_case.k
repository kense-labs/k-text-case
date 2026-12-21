namespace text_case;
import std;
import .internal.folds;
import .internal.text_utf8;

simd fn is_ascii_all(s: const u8[:]) -> bool {
    var acc: u8 = 0;
    for i in s.len { acc |= s[i]; }
    return (acc & 128) == 0;
}

simd fn ascii_lower_copy(dst: u8[:], src: const u8[:]) {
    let n = if dst.len < src.len { dst.len } else { src.len };
    for i in n {
        let c = src[i];
        dst[i] = if c >= 65 && c <= 90 { c + 32 } else { c };
    }
}

simd fn ascii_upper_copy(dst: u8[:], src: const u8[:]) {
    let n = if dst.len < src.len { dst.len } else { src.len };
    for i in n {
        let c = src[i];
        dst[i] = if c >= 97 && c <= 122 { c - 32 } else { c };
    }
}

inline fn case_diagnostic(offset: i64) -> const u8[:] { return if offset < 0 { "ok" } else { "invalid UTF-8" }; }

inline fn locate(cp: i64) -> i64 {
    var lo = 0; var hi = folds::rows.len >> 2;
    while lo < hi {
        let i = (lo + hi) >> 1; let idx = i << 2;
        if idx >= 0 && idx < folds::rows.len {
            let key = folds::rows[idx];
            if cp == key { return idx; }
            if cp < key { hi = i; } else { lo = i + 1; }
        }
    }
    return -1;
}

inline fn fold_case(src: const u8[:], turkic: bool, out: u8[>..]&, origins: i64[>..]&) -> i64 {
    if !turkic && src.len >= 16 && is_ascii_all(src) {
        let base = out.len; out.resize(base + src.len, 0);
        if base >= 0 && base <= out.len { ascii_lower_copy(out[base..], src); }
        let ob = origins.len; origins.resize(ob + src.len, 0);
        if ob >= 0 && ob <= origins.len { let m = origins[ob..]; for i in m.len { m[i] = i; } }
        return -1;
    }
    var d = text_utf8::Decoder { .. };
    if !text_utf8::feed(d, src) || !text_utf8::finish(d) { return text_utf8::offset(d); }
    var offset = 0;
    each_utf8(src) { cp =>
        if turkic && (cp == 73 || cp == 304) { push_utf8(out, if cp == 73 { 305 } else { 105 }); origins.push(offset); }
        else if cp < 128 { out.push((if cp >= 65 && cp <= 90 { cp + 32 } else { cp }) as u8); origins.push(offset); }
        else {
            let at = locate(cp);
            if at < 0 { push_utf8(out, cp); origins.push(offset); }
            else { for i in 3 { let idx = at + i + 1; if idx >= 0 && idx < folds::rows.len { let mapped = folds::rows[idx]; if mapped != 0 { push_utf8(out, mapped); origins.push(offset); } } } }
        }
        offset += if cp < 128 { 1 } else { if cp < 2048 { 2 } else { if cp < 65536 { 3 } else { 4 } } };
    }
    return -1;
}

inline fn fold_str(src: const u8[:], turkic: bool, out: u8[>..]&) -> i64 {
    if !turkic && src.len >= 16 && is_ascii_all(src) {
        let base = out.len; out.resize(base + src.len, 0);
        if base >= 0 && base <= out.len { ascii_lower_copy(out[base..], src); }
        return -1;
    }
    var d = text_utf8::Decoder { .. };
    if !text_utf8::feed(d, src) || !text_utf8::finish(d) { return text_utf8::offset(d); }
    each_utf8(src) { cp =>
        if turkic && (cp == 73 || cp == 304) { push_utf8(out, if cp == 73 { 305 } else { 105 }); }
        else if cp < 128 { out.push((if cp >= 65 && cp <= 90 { cp + 32 } else { cp }) as u8); }
        else {
            let at = locate(cp);
            if at < 0 { push_utf8(out, cp); }
            else { for i in 3 { let idx = at + i + 1; if idx >= 0 && idx < folds::rows.len { let mapped = folds::rows[idx]; if mapped != 0 { push_utf8(out, mapped); } } } }
        }
    }
    return -1;
}

inline fn eq_ignore_case(a: const u8[:], b: const u8[:], turkic: bool) -> bool {
    if !turkic && is_ascii_all(a) && is_ascii_all(b) {
        if a.len != b.len { return false; }
        for i in a.len {
            let ca = if a[i] >= 65 && a[i] <= 90 { a[i] + 32 } else { a[i] };
            let cb = if b[i] >= 65 && b[i] <= 90 { b[i] + 32 } else { b[i] };
            if ca != cb { return false; }
        }
        return true;
    }
    var fa: u8[>..] = [];
    var fb: u8[>..] = [];
    if fold_str(a, turkic, fa) >= 0 { return false; }
    if fold_str(b, turkic, fb) >= 0 { return false; }
    return fa == fb;
}

inline fn to_ascii_lower(src: const u8[:], out: u8[>..]&) {
    let base = out.len; out.resize(base + src.len, 0);
    if base >= 0 && base <= out.len { ascii_lower_copy(out[base..], src); }
}

inline fn to_ascii_upper(src: const u8[:], out: u8[>..]&) {
    let base = out.len; out.resize(base + src.len, 0);
    if base >= 0 && base <= out.len { ascii_upper_copy(out[base..], src); }
}

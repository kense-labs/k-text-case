import std;
import text_case from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let texts = ["K", "ß", "文", "I", "İ", "Σ", "\xcc\x81", "\xff", "\xc0"];
    let folded = ["k", "ss", "文", "i", "i̇", "σ", "\xcc\x81", "", ""];
    var k = 0;
    for i in 9 { for j in 9 { for mode in 2 {
        let input = str(texts[i], texts[j]); var out = str("!"); var map: i64[>..] = [];
        let rc = text_case::fold_case(input, mode == 1, out, map);
        let valid = i < 7 && j < 7; var expected = str("!"); var count = 0; var ok = true;
        if valid {
            let seq = [i, j]; for a, p in seq {
                if mode == 1 && a == 3 { expected.append("ı"); } else if mode == 1 && a == 4 { expected.append("i"); } else { expected.append(folded[a]); }
                let n = if a == 1 || (a == 4 && mode == 0) { 2 } else { 1 };
                for t in n { ok = ok && count < map.len && map[count] == (if p == 0 { 0 } else { texts[i].len }); count += 1; }
            }
        }
        law(k, valid, rc == -1, ok && out[..] == expected[..] && map.len == count && (valid || rc == (if i >= 7 { 0 } else { texts[i].len }))); k += 1;
    } } }
    law(k, true, text_case::eq_ignore_case("Straße", "STRASSE", false), text_case::eq_ignore_case("İ", "i", true));
    var lo = str(""); text_case::to_ascii_lower("AbC", lo);
    var up = str(""); text_case::to_ascii_upper("AbC", up);
    law(k + 1, true, lo[..] == "abc", up[..] == "ABC");
}

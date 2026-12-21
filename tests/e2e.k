import std;
import text_case from "..";
fn main() {
    var out = str(""); var indices: i64[>..] = [];
    assert(text_case::fold_case("Straße中文Σςİ", false, out, indices) == -1 && out[..] == "strasse中文σσi̇");
    let offsets = [0, 1, 2, 3, 4, 4, 6, 7, 10, 13, 15, 17, 17]; assert(indices.len == offsets.len);
    for i in offsets.len { assert(indices[i] == offsets[i]); }
    var alt = str(""); var ids: i64[>..] = [];
    assert(text_case::fold_case("Iİﬃ𐐀", true, alt, ids) == -1 && alt[..] == "ıiffi𐐨" && ids[5] == 6);
    assert(text_case::case_diagnostic(text_case::fold_case("中K\xf0\x9f", false, alt, ids)) == "invalid UTF-8" && ids.len == 6);
    assert(text_case::fold_case("中\xed\xa0\x80", true, out, indices) == 3 && indices.len == 13);
    assert(text_case::fold_case("", false, out, indices) == -1 && out[..] == "strasse中文σσi̇");
    var ascii_out = str(""); var ascii_ids: i64[>..] = [];
    assert(text_case::fold_case("Hello WORLD 0123456789 ABCDEF!", false, ascii_out, ascii_ids) == -1 && ascii_out[..] == "hello world 0123456789 abcdef!" && ascii_ids.len == 30);
    print("E2E OK");
}

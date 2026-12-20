import std;
import etl_cdc from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var st = etl_cdc::CdcStream { count: 3, .. };
    st.lsn[0] = 1; st.op[0] = 1;
    st.lsn[1] = 2; st.op[1] = 3;
    st.lsn[2] = 3; st.op[2] = 2;
    var idx: i64 = 0;
    for cur in 0..4 {
        for lim in 0..4 {
            let exp = lim > 0;
            var we: i64 = 0;
            var wd: i64 = 0;
            var wc = cur;
            if exp {
                for l in 1..4 {
                    if l > cur && we < lim {
                        we += 1;
                        if l == 2 { wd += 1; }
                        wc = l;
                    }
                }
            }
            let r = etl_cdc::read_changes(st, cur, lim);
            let post = if exp { r.rc == 0 && r.emitted == we && r.deletes == wd && r.next_cursor == wc } else { r.rc > 0 && r.next_cursor == cur };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}

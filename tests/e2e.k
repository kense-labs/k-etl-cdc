import std;
import etl_cdc from "..";

fn main() {
    var st = etl_cdc::CdcStream { count: 3, .. };
    st.lsn[0] = 10; st.op[0] = 1;
    st.lsn[1] = 20; st.op[1] = 3;
    st.lsn[2] = 30; st.op[2] = 2;

    let r1 = etl_cdc::read_changes(st, 0, 2);
    assert(r1.ok && r1.emitted == 2 && r1.deletes == 1 && r1.next_cursor == 20);
    let r2 = etl_cdc::read_changes(st, r1.next_cursor, 5);
    assert(r2.ok && r2.emitted == 1 && r2.next_cursor == 30);

    let bad = etl_cdc::read_changes(st, -1, 2);
    assert(!bad.ok && bad.rc == 1);
    assert(etl_cdc::cdc_diagnostic(bad.rc) == "invalid CDC cursor or fetch limit");
    // edge coverage
    var bad_op_st = etl_cdc::CdcStream { count: 1, .. };
    bad_op_st.lsn[0] = 10; bad_op_st.op[0] = 99;
    let inv = etl_cdc::read_changes(bad_op_st, 0, 2);
    assert(!inv.ok && inv.rc == 1);
    print("E2E OK");
}

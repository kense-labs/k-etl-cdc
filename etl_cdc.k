namespace etl_cdc;

import std;
import .internal.etl_cdc_core;

struct CdcStream {
    count: i64     = 0,
    lsn:   i64[16] = [0; 16],
    op:    i64[16] = [0; 16],
}

struct CdcBatch {
    ok:          bool = false,
    rc:          i64  = 0,
    emitted:     i64  = 0,
    deletes:     i64  = 0,
    next_cursor: i64  = 0,
}

fn cdc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "invalid CDC cursor or fetch limit";
}

fn read_changes(log: CdcStream&, cursor: i64, limit: i64) -> CdcBatch {
    if cursor < 0 || limit <= 0 || log.count < 0 || log.count > 16 {
        return CdcBatch { ok: false, rc: 1, emitted: 0, deletes: 0, next_cursor: cursor };
    }
    var emitted: i64 = 0;
    var dels:    i64 = 0;
    var next_c = cursor;
    for i in 0..log.count {
        if !etl_cdc_core::valid_cdc_op(log.op[(i) & 15]) {
            return CdcBatch { ok: false, rc: 1, emitted: 0, deletes: 0, next_cursor: cursor };
        }
        if log.lsn[i] > cursor && emitted < limit {
            emitted += 1;
            if log.op[(i) & 15] == 3 { dels += 1; }
            next_c = log.lsn[(i) & 15];
        }
    }
    return CdcBatch { ok: true, rc: 0, emitted: emitted, deletes: dels, next_cursor: next_c };
}

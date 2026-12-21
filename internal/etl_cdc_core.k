namespace etl_cdc_core;

import std;

// op: 1=INS, 2=UPD, 3=DEL
inline fn valid_cdc_op(op: i64) -> bool {
    return op >= 1 && op <= 3;
}

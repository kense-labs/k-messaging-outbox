namespace messaging_outbox;
import std;
import .internal.messaging_outbox_core;

struct OutboxTable {
    keys:     u64[16] = [0; 16],
    seqs:     i64[16] = [0; 16],
    count:    i64     = 0,
    capacity: i64     = 16,
}

struct EnqueueResult {
    ok:        bool = false,
    rc:        i64  = 0,
    seq:       i64  = 0,
    duplicate: bool = false,
}

inline fn new_outbox(capacity: i64) -> OutboxTable {
    var cap = if capacity < 1 { 1 } else if capacity > 16 { 16 } else { capacity };
    return OutboxTable { capacity: cap, .. };
}

inline fn outbox_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "active_transaction_required"; }
    if rc == 2 { return "empty_idempotency_key"; }
    if rc == 3 { return "outbox_capacity_full"; }
    return "unknown_outbox_error";
}

inline fn enqueue_once(ob: OutboxTable&, in_tx: bool, idem_key: const u8[:]) -> EnqueueResult {
    if !in_tx {
        return EnqueueResult { ok: false, rc: 1, .. };
    }
    if idem_key.len == 0 {
        return EnqueueResult { ok: false, rc: 2, .. };
    }
    let kh = messaging_outbox_core::key_hash(idem_key);
    for i in ob.count {
        if ob.keys[(i) & 15] == kh {
            return EnqueueResult { ok: true, rc: 0, seq: ob.seqs[(i) & 15], duplicate: true };
        }
    }
    if ob.count >= ob.capacity {
        return EnqueueResult { ok: false, rc: 3, .. };
    }
    let seq = ob.count + 1;
    ob.keys[(ob.count) & 15] = kh;
    ob.seqs[(ob.count) & 15] = seq;
    ob.count += 1;
    return EnqueueResult { ok: true, rc: 0, seq: seq, duplicate: false };
}

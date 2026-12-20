import std;
import messaging_outbox from "..";

fn main() {
    // 01: enqueue inside tx, idempotent replay returns same seq with duplicate=true
    var ob = messaging_outbox::new_outbox(2);
    let r1 = messaging_outbox::enqueue_once(ob, true, "order-1");
    assert(r1.ok && r1.seq == 1 && !r1.duplicate);
    let r2 = messaging_outbox::enqueue_once(ob, true, "order-1");
    assert(r2.ok && r2.seq == 1 && r2.duplicate && ob.count == 1);

    // 02: diagnostics for missing tx, empty key, full outbox
    let e1 = messaging_outbox::enqueue_once(ob, false, "order-2");
    assert(!e1.ok && e1.rc == 1 && messaging_outbox::outbox_diagnostic(e1.rc) == "active_transaction_required");
    let e2 = messaging_outbox::enqueue_once(ob, true, "");
    assert(!e2.ok && e2.rc == 2 && messaging_outbox::outbox_diagnostic(e2.rc) == "empty_idempotency_key");
    assert(messaging_outbox::enqueue_once(ob, true, "order-2").ok);
    let e3 = messaging_outbox::enqueue_once(ob, true, "order-3");
    assert(!e3.ok && e3.rc == 3 && messaging_outbox::outbox_diagnostic(e3.rc) == "outbox_capacity_full");

    // 03: duplicate still succeeds even when full
    let r3 = messaging_outbox::enqueue_once(ob, true, "order-2");
    assert(r3.ok && r3.duplicate && r3.seq == 2);
    // diagnostic coverage
    assert(messaging_outbox::outbox_diagnostic(0) == "ok");
    assert(messaging_outbox::outbox_diagnostic(1) == "active_transaction_required");
    assert(messaging_outbox::outbox_diagnostic(2) == "empty_idempotency_key");
    assert(messaging_outbox::outbox_diagnostic(3) == "outbox_capacity_full");
    assert(messaging_outbox::outbox_diagnostic(99) == "unknown_outbox_error");
    assert(messaging_outbox::outbox_diagnostic(-1) == "unknown_outbox_error");
    print("E2E OK");
}

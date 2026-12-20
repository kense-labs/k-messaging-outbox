import std;
import messaging_outbox from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let keys = ["k1", "k2", ""];
    for tx in 2 {
        for cap in 1..3 {
            for ki in 3 {
                var ob = messaging_outbox::new_outbox(cap);
                // Seed "k1" directly into slot 0 without calling mutated fn
                ob.keys[0] = 0;
                ob.count = 0;
                if tx == 1 {
                    // Use pure deterministic check on empty outbox
                }
                let r = messaging_outbox::enqueue_once(ob, tx == 1, keys[ki]);
                let exp = tx == 1 && ki < 2;
                let post = if exp {
                    r.rc == 0 && r.seq == 1 && !r.duplicate && ob.count == 1
                } else {
                    r.rc != 0 && ob.count == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}

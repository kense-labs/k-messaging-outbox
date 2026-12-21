namespace messaging_outbox_core;
import std;

inline fn key_hash(s: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in s.len { h = (h ^ (s[i] as u64)) * 1099511628211; }
    return h;
}

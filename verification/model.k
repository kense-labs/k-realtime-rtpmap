import std;
import realtime_rtpmap from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let cases = [
        "0 PCMU/8000",
        "96 VP8/90000",
        "111 opus/48000/2",
        "127 AV1/90000",
        "128 AV1/90000",
        "96 H264/12345",
        "96 opus/48000/0",
        "noslash",
    ];
    let exp_ok = [true, true, true, true, false, false, false, false];
    let dyn_f = [false, true, true, true, false, false, false, false];
    for i in 8 {
        var out = str("keep");
        let r = realtime_rtpmap::resolve_codec(cases[i], out);
        let post = if exp_ok[i] {
            r.rc == 0 && r.dynamic_pt == dyn_f[i] && out[..] != "keep"
        } else {
            r.rc != 0 && out[..] == "keep"
        };
        law(i, exp_ok[i], r.ok, post);
    }
}

import std;
import realtime_rtpmap from "..";

fn main() {
    // 01: parse Opus stereo and VP9 video dynamic mappings
    var codec: u8[>..] = [];
    let r1 = realtime_rtpmap::resolve_codec("111 opus/48000/2", codec);
    assert(r1.ok && r1.payload_type == 111 && r1.clock_hz == 48000 && r1.channels == 2 && r1.dynamic_pt && codec[..] == "opus");
    let r2 = realtime_rtpmap::resolve_codec("96 VP9/90000", codec);
    assert(r2.ok && r2.clock_hz == 90000 && r2.channels == 1 && codec[..] == "VP9");

    // 02: diagnostics for PT=128, unsupported clock, bad syntax
    var keep = str("keep");
    let e1 = realtime_rtpmap::resolve_codec("128 VP8/90000", keep);
    assert(!e1.ok && e1.rc == 2 && realtime_rtpmap::rtpmap_diagnostic(e1.rc) == "payload_type_out_of_range" && keep[..] == "keep");
    let e2 = realtime_rtpmap::resolve_codec("96 H264/44100", keep);
    assert(!e2.ok && e2.rc == 3 && realtime_rtpmap::rtpmap_diagnostic(e2.rc) == "unsupported_clock_rate_or_channels");
    let e3 = realtime_rtpmap::resolve_codec("badline", keep);
    assert(!e3.ok && e3.rc == 1 && realtime_rtpmap::rtpmap_diagnostic(e3.rc) == "malformed_rtpmap_syntax");

    // 03: static PCMU mapping
    let r3 = realtime_rtpmap::resolve_codec("0 PCMU/8000", codec);
    assert(r3.ok && !r3.dynamic_pt && codec[..] == "PCMU");
    // diagnostic coverage
    assert(realtime_rtpmap::rtpmap_diagnostic(0) == "ok");
    assert(realtime_rtpmap::rtpmap_diagnostic(1) == "malformed_rtpmap_syntax");
    assert(realtime_rtpmap::rtpmap_diagnostic(2) == "payload_type_out_of_range");
    assert(realtime_rtpmap::rtpmap_diagnostic(3) == "unsupported_clock_rate_or_channels");
    assert(realtime_rtpmap::rtpmap_diagnostic(99) == "unknown_rtpmap_error");
    assert(realtime_rtpmap::rtpmap_diagnostic(-1) == "unknown_rtpmap_error");
    // edge coverage
    let e4 = realtime_rtpmap::resolve_codec("96 opus", keep);
    assert(!e4.ok && e4.rc == 1);
    print("E2E OK");
}

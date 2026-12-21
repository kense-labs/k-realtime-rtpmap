namespace realtime_rtpmap;
import std;
import .internal.realtime_rtpmap_core;

struct CodecMapping {
    ok:           bool = false,
    rc:           i64  = 0,
    payload_type: i64  = 0,
    clock_hz:     i64  = 0,
    channels:     i64  = 1,
    dynamic_pt:   bool = false,
}

fn rtpmap_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_rtpmap_syntax"; }
    if rc == 2 { return "payload_type_out_of_range"; }
    if rc == 3 { return "unsupported_clock_rate_or_channels"; }
    return "unknown_rtpmap_error";
}

// Parse "<pt> <codec>/<clock>[/<channels>]"
fn resolve_codec(line: const u8[:], codec_out: u8[>..]&) -> CodecMapping {
    var sp: i64 = -1;
    for i in line.len { if line[i] == 32 { sp = i; break; } }
    if sp <= 0 || sp + 1 >= line.len {
        return CodecMapping { ok: false, rc: 1, .. };
    }
    let pt = realtime_rtpmap_core::parse_u(realtime_rtpmap_core::_k_sub(line[..], 0, sp));
    if pt < 0 || pt > 127 {
        return CodecMapping { ok: false, rc: 2, .. };
    }
    let rest = realtime_rtpmap_core::_k_sub(line[..], sp + 1, line.len);
    var s1: i64 = -1;
    var s2: i64 = -1;
    for i in rest.len {
        if rest[i] == 47 {
            if s1 < 0 { s1 = i; }
            else if s2 < 0 { s2 = i; }
            else { return CodecMapping { ok: false, rc: 1, .. }; }
        }
    }
    if s1 <= 0 || s1 + 1 >= rest.len {
        return CodecMapping { ok: false, rc: 1, .. };
    }
    let codec = rest[..s1];
    let hz_str = if s2 >= 0 { realtime_rtpmap_core::_k_sub(rest, s1 + 1, s2) } else { realtime_rtpmap_core::_k_sub(rest, s1 + 1, rest.len) };
    let hz = realtime_rtpmap_core::parse_u(hz_str);
    var ch: i64 = 1;
    if s2 >= 0 {
        ch = realtime_rtpmap_core::parse_u(rest[s2 + 1..]);
    }
    if !realtime_rtpmap_core::valid_clock(hz) || ch < 1 || ch > 8 {
        return CodecMapping { ok: false, rc: 3, payload_type: pt, .. };
    }
    codec_out.clear();
    codec_out.append(codec);
    return CodecMapping {
        ok:           true,
        rc:           0,
        payload_type: pt,
        clock_hz:     hz,
        channels:     ch,
        dynamic_pt:   pt >= 96,
    };
}

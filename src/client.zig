const std = @import("std");
const net = std.net;

pub fn main() !void {
    const address = try net.Address.parseIpAndPort("127.0.0.1:3039");
    std.debug.print("Running client...\n", .{});

    const stream = try net.tcpConnectToAddress(address);
    defer stream.close();

    const buf: []u8 = undefined;
    // const reader = stream.reader(buf);
    std.debug.print("buffer: {any}", .{buf});
}

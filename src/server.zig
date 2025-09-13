const std = @import("std");
const net = std.net;
const posix = std.posix;

pub fn main() !void {
    const port = 3039;
    const address = try net.Address.parseIp("127.0.0.1", port);

    const listen_fd = try posix.socket(address.any.family, posix.SOCK.STREAM, posix.IPPROTO.TCP);
    defer posix.close(listen_fd);

    try posix.setsockopt(listen_fd, posix.SOL.SOCKET, posix.SO.REUSEADDR, &std.mem.toBytes(@as(c_int, 1)));
    try posix.bind(listen_fd, &address.any, address.getOsSockLen());
    try posix.listen(listen_fd, 128);

    std.debug.print("Running server at port {}\n", .{port});

    var buf: [256]u8 = undefined;
    while (true) {
        var client_address: net.Address = undefined;
        var client_address_len: posix.socklen_t = @sizeOf(net.Address);

        const socket = try posix.accept(listen_fd, &client_address.any, &client_address_len, 0);
        defer posix.close(socket);

        std.debug.print("{f} connected\n", .{client_address});

        const read = posix.read(listen_fd, &buf) catch |err| {
            std.debug.print("error reading request: {}\n", .{err});
            continue;
        };

        if (read == 0) {
            continue;
        }

        var pos: usize = 0;
        const message = buf[0..read];
        while (pos < message.len) {
            const written = try posix.write(socket, message[pos..]);
            if (written == 0) {
                std.debug.print("connection closed", .{});
                break;
            }
            pos += written;
        }
    }
}

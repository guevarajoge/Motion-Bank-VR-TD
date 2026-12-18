#!/usr/bin/perl
# Pose -> OSC relay. Serves web/ on http://localhost:8765, receives pose packets from the page
# over a WebSocket and forwards them as UDP OSC, one message per bone ("/h:<Bone>" x y z),
# the same format as replay_chunks_osc.py.
#
# Usage: perl relay.pl <main-laptop-ip-or-name> [port=6161]
# Only uses modules that ship with macOS perl.
use strict; use warnings; $| = 1;
use IO::Socket::INET; use IO::Select; use Digest::SHA qw(sha1); use MIME::Base64;
use File::Basename qw(dirname); use Cwd qw(abs_path);

my $host = shift or die "usage: perl relay.pl <main-laptop-ip> [port]\n";
my $port = shift || 6161;
my $dir = dirname(abs_path($0));
my $web = dirname(abs_path($0)) . "/web";
my $HTTP = 8765;

my $udp = IO::Socket::INET->new(Proto => 'udp', PeerAddr => $host, PeerPort => $port)
  or die "cannot resolve $host: $@\n";
my $srv = IO::Socket::INET->new(LocalAddr => '127.0.0.1', LocalPort => $HTTP, Listen => 5, ReuseAddr => 1)
  or die "cannot listen on $HTTP: $@\n";
print "Open Safari at  http://localhost:$HTTP   (sending OSC to $host:$port, Ctrl+C to stop)\n";

my %mime = (html => 'text/html', mjs => 'text/javascript', js => 'text/javascript',
            wasm => 'application/wasm', task => 'application/octet-stream',
            mp4 => 'video/mp4', webm => 'video/webm', mov => 'video/quicktime');
my $sel = IO::Select->new($srv);
my (%buf, %isws);
my ($sent, $t0) = (0, time);

while (1) {
  for my $s ($sel->can_read(1)) {
    if ($s == $srv) { my $c = $srv->accept; $sel->add($c); $buf{$c} = ''; next; }
    my $n = sysread($s, my $chunk, 65536);
    if (!$n) { drop($s); next; }
    $buf{$s} .= $chunk;
    $isws{$s} ? ws_frames($s) : http($s);
  }
  if (time - $t0 >= 5) { my $line = sprintf "%.1f packets/s to %s:%d", $sent / (time - $t0), $host, $port; print "$line\n";
    if (open my $st, ">", "$dir/status.txt") { print $st scalar(localtime) . "  $line\n"; close $st; }  # watchdog: cat status.txt
    ($sent, $t0) = (0, time); }
}

sub drop { my $s = shift; $sel->remove($s); delete $buf{$s}; delete $isws{$s}; close $s; }

sub http {
  my $s = shift;
  return unless $buf{$s} =~ /\r\n\r\n/;
  my ($path) = $buf{$s} =~ m{^GET (\S+)};
  if ($buf{$s} =~ /^Sec-WebSocket-Key:\s*(\S+)/mi) {
    my $acc = encode_base64(sha1($1 . '258EAFA5-E914-47DA-95CA-C5AB0DC85B11'), '');
    syswrite $s, "HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: $acc\r\n\r\n";
    $isws{$s} = 1; $buf{$s} = ''; print "page connected\n"; return;
  }
  $path =~ s/\?.*// if defined $path;
  $path = "/index.html" if !defined $path || $path eq "/";
  my $f = "$web$path";
  if ($path =~ /\.\./ || !-f $f) { syswrite $s, "HTTP/1.1 404 Not Found\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"; return drop($s); }
  my ($ext) = $f =~ /\.(\w+)$/;
  open my $fh, '<:raw', $f or return drop($s);
  local $/; my $body = <$fh>; close $fh;
  my $hdr = "HTTP/1.1 200 OK\r\nContent-Type: " . ($mime{$ext} || 'application/octet-stream') .
            "\r\nContent-Length: " . length($body) . "\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n";
  my $out = $hdr . $body;
  while (length $out) { my $w = syswrite($s, $out); last unless $w; substr($out, 0, $w) = ''; }
  drop($s);
}

sub ws_frames {
  my $s = shift;
  while (length($buf{$s}) >= 2) {
    my ($b0, $b1) = unpack 'CC', $buf{$s};
    my ($op, $len, $off) = ($b0 & 0x0f, $b1 & 0x7f, 2);
    if ($len == 126) { return if length($buf{$s}) < 4;  $len = unpack 'x2n', $buf{$s}; $off = 4; }
    elsif ($len == 127) { return if length($buf{$s}) < 10; $len = unpack 'x6N', $buf{$s}; $off = 10; }
    my $masked = $b1 & 0x80;
    my $need = $off + ($masked ? 4 : 0) + $len;
    return if length($buf{$s}) < $need;
    my $mask = $masked ? substr($buf{$s}, $off, 4) : "\0\0\0\0";
    my $data = substr($buf{$s}, $off + ($masked ? 4 : 0), $len);
    substr($buf{$s}, 0, $need) = '';
    $data ^= substr($mask x (int($len / 4) + 1), 0, $len);
    if ($op == 8) { print "page disconnected\n"; return drop($s); }
    if ($op == 9) { syswrite $s, pack('CC', 0x8a, length $data) . $data; next; }
    if ($op == 1) { print "page: $data\n"; next; }
    next unless $op == 2;
    # packet = sequence of [uint32 length][OSC message]; send each message as its own datagram
    my $p = 0;
    while ($p + 4 <= length $data) {
      my $n = unpack 'N', substr($data, $p, 4);
      $udp->send(substr($data, $p + 4, $n));
      $p += 4 + $n;
    }
    $sent++;
  }
}

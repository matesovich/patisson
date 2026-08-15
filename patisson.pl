#!/usr/bin/perl
use IO::Socket::INET;
use List::Util qw(shuffle);
#ports scanning

sub go_fuck {
	print "$_[1]\n";
	goto $_[0] ;
}
$tmo=2;
l0:
print "Enter address:_ ";
$addr=<STDIN>; chomp($addr);
system("ping -c1 $addr > /dev/null 2>&1") && go_fuck("l0", "Address is unreachable\n");
$reg=qr/^\d{1,5}$/;
l1:
print "Enter min port number:_ ";
$min = <STDIN>; chomp($min);
unless($min=~$reg){
	go_fuck("l1", "Incorrect port number\n");
}
l2:
print "Enter max port number:_ ";
$max = <STDIN>; chomp($max);
unless(($max=~$reg) && ($max<65536)){
	go_fuck("l2", "Incorrect port number\n");
}
@ports=shuffle($min..$max);
unless(@ports) {
	go_fuck("l1", "Incorrect port numbers\n");
} else {
	print "OK_\n";
}

foreach my $port (@ports) {
	$socket=IO::Socket::INET->new(PeerAddr=>$addr, PeerPort=>$port,
	Proto=>'tcp', Timeout=>$tmo);
	if($socket) {
		$socket->autoflush(1);
		print "Port $port is open\n";
		local $SIG{ALRM} = sub {die "too long response"};
		eval{
			alarm($tmo);
			eval {$ban=<$socket>};
			alarm(0);
			if ($ban) {
				$ban=~s/[\r\n]/' '/g;
				print "---> $ban\n";
			} else {
				alarm($tmo);
				print $socket, "HEAD / HTTP/1.0\r\n\r\n";
				eval{
					alarm($tmo);
					while($line=<$socket>){
						print $line;
					}
					alarm(0);
				};
			};
		};
		if ($@ eq "alarm\n") {
			warn "Превышено время ожидания\n";
		}
		close($socket);
	}
}

print "Input H/h to scan another host; P/p to scan another ports:_ ";
$answ=<STDIN>;
if ($answ=~/^h{1}/i) {
	goto l0;
} elsif ($answ=~/^p{1}/i) {
	goto l1;
} else {
	exit;
}

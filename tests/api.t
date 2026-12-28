#!/usr/bin/perl
# Both variants of the REST API must give the results of the command line.
# usage: prove tests/api.t, with the executables in PATH

use strict;
use warnings;
use utf8;

use Test::More;
use Encode ();
use HTTP::Tiny;
use IPC::Open2;
use JSON::PP;

my $port = $ENV{PORT} || 3999;
my $pid = fork // die;
exec 'encode-arabic-server', '--port', $port or die if $pid == 0;
END { kill TERM => $pid if $pid }

my $http = HTTP::Tiny->new(timeout => 30);

sub escape { join '', map { sprintf '%%%02X', ord } split //, Encode::encode('UTF-8', $_[0]) }

sub get {
    my $r = $http->get("http://127.0.0.1:$port/$_[0]");
    return $r->{status}, eval { decode_json $r->{content} }, $r->{headers}{'content-type'};
}

sub cli {   # bytes in, bytes out
    my ($input, @args) = @_;
    my $child = open2(my $out, my $in, 'encode-arabic', @args);
    binmode $_ for $in, $out;
    print $in $input; close $in;
    local $/; my $data = <$out>; waitpid $child, 0;
    return $data;
}

for (1 .. 50) { last if $http->get("http://127.0.0.1:$port/")->{status} == 404; select undef, undef, undef, 0.1 }

my $notation = "yUladu ^gamI`u an-nAsi 'a.hrAraN\nwa-qad wuhibUW `aqlaN & \"+%";
my $arabic   = "يُولَدُ جَمِيعُ النَّاسِ\nأَحراراً ١٢٣";
my @bytes    = qw(winarabic cp1256 windows-1256 isoarabic iso_8859_6 macarabic macfarsi dosarabic cp864 dosfarsi cp1006 asmo449 isiri3342);
my %bytes    = map { $_ => 1 } @bytes;
my @both     = qw(utf-8 buckwalter Tim parkinson dil habash soudi hsb);     # the letter case does not matter
my @readable = qw(arabtex lagally tex zdmg arabtex_zdmg);

for my $variant ('servant', 'scotty') {

    my $api = "$variant/api/v1";

    for my $name (@both, @readable, @bytes) {
        my $given = $bytes{$name} ? "\xC7\xE1 abc" : $notation;
        my ($status, $data, $type) = get("$api/decode/$name?text=" . escape($given));
        my $wanted = Encode::decode('UTF-8', cli($bytes{$name} ? $given : Encode::encode('UTF-8', $given), 'decode', $name));
        is_deeply [$status, $data], [200, { status => 200, result => $wanted }], "$variant decode $name";
        like $type, qr{^application/json}, "$variant content type" if $name eq 'tex';
    }

    for my $name (@both, @bytes) {
        my ($status, $data) = get("$api/encode/$name?text=" . escape($arabic));
        my $wanted = cli(Encode::encode('UTF-8', $arabic), 'encode', $name);
        $wanted = Encode::decode('UTF-8', $wanted) unless $bytes{$name};
        # characters missing in the encoding remain in the API, the command line cuts them to their lowest byte
        $data->{result} =~ s/([^\x00-\xFF])/chr(ord($1) & 0xFF)/ge if $bytes{$name};
        is_deeply [$status, $data], [200, { status => 200, result => $wanted }], "$variant encode $name";
    }

    is_deeply [(get("$api/recode/tex/tim?text=" . escape("iqra'")))[0, 1]], [200, { status => 200, result => 'AiqraO' }],
        "$variant recode";
    is_deeply [(get("$api/recode/tex/tim?lines&prefix=al-&suffix=u&text=" . escape("kitAb\nqalam")))[1]],
        [{ status => 200, result => cli("kitAb\nqalam", qw(recode -l -p al- -s u tex tim)) }], "$variant options";
    is_deeply [(get("$api/decode/tex?text="))[1]], [{ status => 200, result => '' }], "$variant empty text";
    is_deeply [(get("$api/encodings"))[1]], [{ status => 200, result => [split /\n/, cli('', 'encodings')] }],
        "$variant encodings";
    is_deeply [(get("$api$_"))[1]], [(get('servant/api/v1'))[1]], "$variant overview '$_'" for '', '/';

    my %wrong = ('decode/tex' => 400, 'decode/nothing?text=a' => 400, 'encode/tex?text=a' => 400, 'decode/cp1256?text=%D8%A7' => 400,
                 'recode/tex?text=a' => 404, 'nothing' => 404, '../../' => 404);
    for my $path (sort keys %wrong) {
        my ($status, $data) = get("$api/$path");
        is $status, $wrong{$path}, "$variant $path";
        is_deeply [$data->{status}, defined $data->{reason}], [$wrong{$path}, 1], "$variant $path: " . ($data->{reason} // 'NO REASON');
    }
}

is_deeply [(get("servant/api/v1/$_"))[0, 1]], [(get("scotty/api/v1/$_"))[0, 1]], "the same answer: $_"
    for 'decode/tex', 'decode/nothing?text=a', 'encode/tex?text=a', 'decode/cp1256?text=%D8%A7', 'nothing', 'decode/tim?text=%FF%C7';

done_testing;

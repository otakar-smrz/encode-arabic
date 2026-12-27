use Module::Build;

use strict;
use warnings;

my $build = Module::Build->new(
    module_name         => 'Encode::Arabic',
    license             => 'perl',
    dist_author         => 'Otakar Smrz <otakar-smrz users.sf.net>',
    dist_version_from   => 'lib/Encode/Arabic.pm',
    requires            => {
                               'perl'          => 5.008,
                           },
    recommends          => {    # only for the web interface, Encode::Arabic::CGI
                               'CGI'              => 0,
                               'CGI::Application' => 0,
                               'CGI::Fast'        => 0,
                           },
    configure_requires  => {
                               'Module::Build' => 0.38,
                           },
    build_requires      => {
                               'Test::More'    => 0,
                           },
    add_to_cleanup      => [ 'Encode-Arabic-*' ],
);

$build->create_build_script();

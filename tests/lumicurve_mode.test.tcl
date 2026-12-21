package require tcltest
namespace import ::tcltest::*
foreach {name version} {lambda 1.0 de1_event 1.0 de1_logging 1.2 de1_gui 1.3 de1_comms 1.1 de1_bluetooth 1.1 de1_profile 2.0} {package provide $name $version}
namespace eval ::logging {proc ble_log_enabled {args} {return 0}; proc format_map_asc_bin {args} {return $args}}
namespace eval ::gui::notify {proc scale_event {args} {}}
proc msg {args} {}
proc lambda {arguments body} {list apply [list $arguments $body]}
proc ifexists {name {default ""}} {upvar 1 $name value; if {[info exists value]} {return $value}; return $default}
proc is_bengle_model {} {return 0}
set ::test_app_dir [file normalize [file join [file dirname [info script]] .. de1plus]]
proc homedir {} {return $::test_app_dir}
set ::has_bluetooth 0
source [file join $::test_app_dir event.tcl]
source [file join $::test_app_dir de1_de1.tcl]
source [file join $::test_app_dir device_scale.tcl]
source [file join $::test_app_dir bluetooth.tcl]
source [file join $::test_app_dir de1_comms.tcl]
rename ::device::scale::process_weight_update ::device::scale::process_weight_update_real
proc ::device::scale::process_weight_update {weight {event_time 0}} {lappend ::weights [list $weight $event_time]}
rename scanning_restart real_scanning_restart
proc scanning_restart {} {incr ::scans; set ::scanning 1}
rename after real_after
proc after {args} {lappend ::scheduled $args; return timer-test}
proc ble {args} {lappend ::ble_calls $args; if {[lindex $args 0] eq "connect"} {return ble-test}; return 1}
rename clock real_clock
proc clock {command args} {
    if {$command eq "milliseconds"} {return $::now}
    real_clock $command {*}$args
}
set ::now 100000
proc reset_lab {} {
    set ::android 0
    set ::lumicurve::blocked {}
    set ::de1(ble_protocol_version) 1
    set ::de1(previouscmd) {}
    set ::device::scale::_tare_last_requested 0
    set ::device::scale::_tare_awaiting_zero False
    set ::device::scale::_tare_holdoff 1000
    set ::now 100000
    set ::settings(scale_type) lumicurve
    set ::settings(scale_bluetooth_address) C0:FF:EE:12:34:56
    set ::settings(scale_bluetooth_name) LC-3456
    set ::settings(bluetooth_address) de1-address
    set ::de1(scale_device_handle) 0
    set ::de1(device_handle) 0
    set ::de1(suuid) A000
    set ::de1(scale_connectivity) ble
    set ::de1(in_fw_update_mode) 0
    set ::de1(cmdstack) {}
    set ::de1(wrote) 0
    set ::de1(bluetooth_scale_connection_attempts_tried) 0
    set ::de1(scale_max_connection_retry_attempts) 10
    set ::currently_connecting_scale_handle 0
    set ::device::scale::_handled_disconnect_handle ""
    set ::device::scale::_watchdog_id ""
    set ::scanning -1
    set ::ble_scanner scanner-test
    set ::scans 0
    set ::ble_calls {}
    set ::scheduled {}
    set ::weights {}
    set ::peripheral_device_list {}
    set ::has_bluetooth 1
    ::lumicurve::reset
    ::lumicurve::scan_backoff_reset
    set ::scheduled {}
}
proc advertisement {mode {battery 54}} {
    set payload [binary format c $battery][binary format H* c0ffee123456][binary format c $mode][binary format x12]
    return [binary format H* 020106][binary format cc [expr {[string length $payload] + 1}] 255]$payload
}
proc observe {mode} {
    ::lumicurve::observe $::settings(scale_bluetooth_address) [dict create name LC-3456 scandata [advertisement $mode]]
}
proc frame {mode {weight 106}} {binary format ccssisss 1 14 $mode 12 $weight 0 0 0}
proc qualify_basic {} {
    observe 0
    incr ::now 500
    observe 0
}
proc gatt_event {event state short access value {handle ble-test}} {
    lassign [dict get {2A24 {180A 7 8} 2A26 {180A 7 9} FFF3 {FFF0 1 3} FFF1 {FFF0 1 2} FFF2 {FFF0 1 4}} $short] service si ci
    de1_ble_handler $event [dict create handle $handle state $state address $::settings(scale_bluetooth_address) \
        suuid $service sinstance $si cuuid $short cinstance $ci access $access value $value]
}
proc link {state {handle ble-test}} {
    de1_ble_handler connection [dict create handle $handle state $state address $::settings(scale_bluetooth_address)]
}
proc start_lab {{chars {2A24 2A26 FFF1 FFF2 FFF3}}} {
    qualify_basic
    ble_connect_to_scale
    foreach short $chars {gatt_event characteristic discovery $short d {}}
    link connected
}
proc identify {{model CK850} {revision 053.24}} {
    gatt_event characteristic connected 2A24 r $model
    gatt_event characteristic connected 2A26 r $revision
}
proc connect_lab {{model CK850} {revision 053.24}} {
    start_lab
    identify $model $revision
    gatt_event descriptor connected FFF3 w {}
    if {$::lumicurve::phase ne "stream" || $::de1(wrote) || $::de1(cmdstack) ne {}} {
        error "Identification or subscription did not complete"
    }
    set ::ble_calls {}
}
proc stamp {} {expr {$::now / 1000.0}}
proc sample_lab {{status 0} {weight 106}} {
    gatt_event characteristic connected FFF3 c [frame $status $weight]
}

test lumicurve-ad-modes-1 {all defined modes use the existing protocol enum} -body {
    set result {}; foreach mode {0 1 2 3 4 5 6} {lappend result [::lumicurve::advertised_mode [advertisement $mode] C0:FF:EE:12:34:56]}; set result
} -result {0 1 2 3 4 5 6}

test lumicurve-ad-malformed-1 {missing, truncated, wrong MAC fail closed, reserved low bits remain non-basic} -body {
    set result {}
    foreach record [list {} [binary format H* 020106] [string range [advertisement 0] 0 end-1] [advertisement 7] [advertisement 0 255]] {
        lappend result [::lumicurve::advertised_mode $record C0:FF:EE:12:34:56]
    }
    lappend result [::lumicurve::advertised_mode [advertisement 0] C0:FF:EE:12:34:57]
} -result {-1 -1 -1 7 -1 -1}

test lumicurve-no-broadcast-1 {saved address cannot bypass the gate at startup} -setup reset_lab -body {
    ble_connect_to_scale
    list $::ble_calls $::scans
} -result {{} 1}

test lumicurve-nonbasic-1 {non-basic advertisements never cause a connection} -setup reset_lab -body {
    foreach mode {1 2 3 4 5 6} {observe $mode; ble_connect_to_scale}
    set ::ble_calls
} -result {}

test lumicurve-basic-1 {fresh basic-mode advertisement allows one connection, no blind reconnect} -setup reset_lab -body {
    qualify_basic; ble_connect_to_scale; ble_connect_to_scale
    set ::ble_calls
} -result {{connect C0:FF:EE:12:34:56 de1_ble_handler false}}

test lumicurve-stale-ad-1 {old observations cannot authorize a saved-address reconnect} -setup reset_lab -body {
    dict set ::lumicurve::advertisements $::settings(scale_bluetooth_address) [list 0 [expr {[clock milliseconds] - 2000}] [expr {[clock milliseconds] - 2500}] 2]
    ble_connect_to_scale; set ::ble_calls
} -result {}

test lumicurve-missing-scandata-1 {old runtimes cannot authorize a connection} -setup reset_lab -body {
    observe 0; ::lumicurve::observe $::settings(scale_bluetooth_address) [dict create name LC-3456]
    ble_connect_to_scale; set ::ble_calls
} -result {}

test lumicurve-pending-mode-change-1 {mode change cancels a pending connection and clears authorization} -setup reset_lab -body {
    qualify_basic; ble_connect_to_scale; observe 1
    list $::de1(scale_device_handle) $::currently_connecting_scale_handle [::lumicurve::may_connect] [llength [lsearch -all -index 0 $::ble_calls connect]] [lsearch -exact $::ble_calls {close ble-test}]
} -result {0 0 0 1 1}

test lumicurve-scanner-selection-1 {scan discovers LC names but only connects the chosen scale} -setup reset_lab -body {
    de1_ble_handler scan [dict create handle scanner state scanning address C0:FF:EE:12:34:57 name LC-3457 type 2 rssi -60 scandata [advertisement 0]]
    list [dict get [lindex $::peripheral_device_list 0] devicefamily] $::ble_calls
} -result {lumicurve {}}

test lumicurve-scanner-basic-1 {the real scan handler connects on stable fresh mode-zero broadcasts} -setup reset_lab -body {
    observe 0; incr ::now 500
    de1_ble_handler scan [dict create handle scanner state scanning address $::settings(scale_bluetooth_address) name LC-3456 type 2 rssi -60 scandata [advertisement 0]]
    set ::ble_calls
} -result {{connect C0:FF:EE:12:34:56 de1_ble_handler false}}

test lumicurve-no-control-before-fff3-1 {advertising basic mode is insufficient to send control commands} -setup {reset_lab; connect_lab} -body {
    ::lumicurve::command 6c020300
    list $::ble_calls $::weights
} -result {{} {}}

test lumicurve-signed-weight-1 {FFF3 decodes positive and negative signed weight in grams} -setup {reset_lab; connect_lab} -body {
    sample_lab
    incr ::now 100; sample_lab 0 -36
    list $::weights [::lumicurve::can_control] $::de1(scale_timestamp)
} -result {{{10.6 100.5} {-3.6 100.6}} 1 12}

test lumicurve-invalid-frame-1 {short, wrong-command and length-mismatch frames cannot authorize control} -setup {reset_lab; connect_lab} -body {
    foreach packet [list [string range [frame 0] 0 12] [string replace [frame 0] 0 0 [binary format c 2]] [string replace [frame 0] 1 1 [binary format c 12]]] {
        ::lumicurve::notify ble-test $packet [stamp]
    }
    list $::weights [::lumicurve::can_control]
} -result {{} 0}

test lumicurve-mode-change-1 {mode change disconnects immediately and invalidates queued writes} -setup {reset_lab; connect_lab} -body {
    sample_lab
    set ::de1(wrote) 1
    ::lumicurve::command 6c020300
    sample_lab 1 200
    list $::de1(scale_device_handle) $::de1(cmdstack) $::weights [::lumicurve::may_connect] [::lumicurve::can_control]
} -result {0 {} {{10.6 100.5}} 0 0}

test lumicurve-new-basic-after-release-1 {reconnection needs a new basic advertisement} -setup {reset_lab; connect_lab} -body {
    sample_lab 1
    set ::ble_calls {}
    ble_connect_to_scale; observe 1; ble_connect_to_scale
    set before $::ble_calls
    qualify_basic; ble_connect_to_scale
    list $before $::ble_calls
} -result {{} {{connect C0:FF:EE:12:34:56 de1_ble_handler false}}}

test lumicurve-control-packets-1 {timer and tare use only the documented FFF1 commands} -setup {reset_lab; connect_lab} -body {
    sample_lab
    set result {}
    foreach action {scale_timer_start scale_timer_stop scale_timer_reset} {
        $action; gatt_event characteristic connected FFF1 w {}
    }
    ::device::scale::tare
    foreach call $::ble_calls {if {[lindex $call 0] eq "write"} {lappend result [binary encode hex [lindex $call end]]}}
    set result
} -result {6c020200 6c020201 6c020202 6c020300}

test lumicurve-stale-write-1 {a queued command rechecks mode freshness before writing} -setup {reset_lab; connect_lab} -body {
    sample_lab
    set ::lumicurve::last_sample [expr {[clock milliseconds] - 4000}]
    ::lumicurve::perform $::lumicurve::generation ble-test FFF1 $::now 6c020300
    list $::ble_calls $::de1(wrote)
} -result {{} 0}

test lumicurve-target-change-1 {old notifications and writes cannot operate a newly selected scale} -setup {reset_lab; connect_lab} -body {
    set ::settings(scale_bluetooth_address) C0:FF:EE:12:34:57
    sample_lab
    ::lumicurve::command 6c020300
    list $::weights [expr {{close ble-test} in $::ble_calls}] [lsearch -index 0 -exact $::ble_calls write]
} -result {{} 1 -1}

test lumicurve-watchdog-1 {loss of current mode notifications releases the link} -setup {reset_lab; connect_lab} -body {
    set ::lumicurve::last_sample [expr {[clock milliseconds] - 4000}]
    ::lumicurve::watchdog $::lumicurve::generation
    list $::de1(scale_device_handle) [::lumicurve::may_connect]
} -result {0 0}

test lumicurve-old-timeout-1 {an earlier connection timeout cannot close a later session} -setup {reset_lab; connect_lab} -body {
    ::lumicurve::timeout [expr {$::lumicurve::generation - 1}] old
    set ::de1(scale_device_handle)
} -result ble-test

test lumicurve-keep-scanning-1 {being connected to the DE1 does not stop waiting for basic mode} -setup reset_lab -body {
    set ::scanning 1; set ::de1(device_handle) machine
    stop_scanner; list $::scanning $::ble_calls
} -result {1 {}}

test other-scale-connection-1 {other scale types retain their normal connection path} -setup reset_lab -body {
    set ::settings(scale_type) decentscale
    ble_connect_to_scale; set ::ble_calls
} -result {{connect C0:FF:EE:12:34:56 de1_ble_handler false}}

test lumicurve-scan-wait-1 {do not stop or restart a shared DE1 scan} -setup reset_lab -body {
    set ::scanning 1
    observe 1
    incr ::now 60000
    stop_scanner
    ::lumicurve::ensure_scan
    list $::scanning $::scans $::ble_calls $::scheduled
} -result {1 0 {} {{30000 stop_scanner}}}

test lumicurve-scan-wait-gate-1 {a long scan still requires fresh stable basic-mode advertisements} -setup reset_lab -body {
    qualify_basic
    set ::scanning 1; set ::de1(device_handle) machine
    incr ::now 60000
    stop_scanner
    ble_connect_to_scale
    set stale $::ble_calls
    observe 1; ble_connect_to_scale
    set nonbasic $::ble_calls
    qualify_basic; ble_connect_to_scale
    list $stale $nonbasic $::ble_calls
} -result {{} {} {{connect C0:FF:EE:12:34:56 de1_ble_handler false}}}

test lumicurve-scan-wait-selection-1 {return to the native stop path when selection changes} -setup reset_lab -body {
    set ::scanning 1; set ::de1(device_handle) machine
    incr ::now 60000
    stop_scanner
    set before $::ble_calls
    set ::settings(scale_type) decentscale
    stop_scanner
    ::lumicurve::ensure_scan
    list $before $::scans $::ble_calls $::scanning
} -result {{} 0 {{stop scanner-test}} 0}

test lumicurve-connected-scan-1 {native scan stops once both devices are connected} -setup reset_lab -body {
    set ::scanning 1; set ::de1(scale_device_handle) scale; set ::de1(device_handle) machine
    incr ::now 60000
    stop_scanner
    list $::scanning $::ble_calls $::scheduled
} -result {0 {{stop scanner-test}} {}}

test other-scale-scan-1 {other scale types keep their original scanner lifecycle} -setup reset_lab -body {
    set ::settings(scale_type) decentscale
    set ::scanning 1
    incr ::now 60000
    stop_scanner
    list $::scanning $::ble_calls $::scheduled
} -result {1 {} {{30000 stop_scanner}}}

proc absent_scale_scan {} {
    # DE1 connected, Lumicurve selected but never seen: run stop_scanner until it gives up.
    set ::scanning 1; set ::de1(device_handle) machine
    set kept 0
    while {$::scanning == 1} {
        stop_scanner
        if {$::scanning == 1} { incr kept; incr ::now 30000 }
    }
    return $kept
}

test lumicurve-scan-backoff-1 {an absent scale stops the scan after 60 s and rests 30 s} -setup reset_lab -body {
    set kept [absent_scale_scan]
    set ::scans 0
    incr ::now 10000; ::lumicurve::ensure_scan
    set resting $::scans
    incr ::now 20000; ::lumicurve::ensure_scan
    list $kept $::ble_calls [lindex $::scheduled end] $resting $::scans
} -result {2 {{stop scanner-test}} {30000 ::lumicurve::ensure_scan} 0 1}

test lumicurve-scan-backoff-2 {the rest doubles up to 5 minutes} -setup reset_lab -body {
    set rests {}
    for {set i 0} {$i < 6} {incr i} {
        absent_scale_scan
        lappend rests [expr {$::lumicurve::scan_rest / 1000}]
        set ::now $::lumicurve::scan_rest_until
    }
    set rests
} -result {30 60 120 240 300 300}

test lumicurve-scan-backoff-3 {a basic-mode advertisement ends the rest} -setup reset_lab -body {
    absent_scale_scan
    observe 0
    set ::scans 0
    ::lumicurve::ensure_scan
    list $::lumicurve::scan_rest $::lumicurve::scan_rest_until $::scans
} -result {0 0 1}

test lumicurve-scan-backoff-4 {DE1 wake ends the rest} -setup reset_lab -body {
    absent_scale_scan
    ::lumicurve::machine_state {this_state Sleep}
    ::lumicurve::machine_state {this_state Idle}
    list $::lumicurve::scan_rest $::lumicurve::scan_rest_until
} -result {0 0}

test lumicurve-scan-backoff-5 {a user search during the rest stops normally} -setup reset_lab -body {
    absent_scale_scan
    set ::ble_calls {}
    set ::scanning 1
    stop_scanner
    list $::scanning $::ble_calls
} -result {0 {{stop scanner-test}}}

# iOS (iWish): the scan address is a peripheral UUID, and scandata holds only the
# manufacturer record that the bridge rebuilds from CoreBluetooth's parsed fields.
set ::ios_uuid 6F1C2B3A-4D5E-4F60-8172-93A4B5C6D7E8
proc ios_advertisement {mode {battery 54}} {
    set payload [binary format c $battery][binary format H* c0ffee123456][binary format c $mode][binary format x12]
    return [binary format cc [expr {[string length $payload] + 1}] 255]$payload
}
proc ios_scan {mode {name LC-3456}} {
    de1_ble_handler scan [dict create address $::ios_uuid name $name rssi -60 services {} mfr {} scandata [ios_advertisement $mode]]
}

test lumicurve-ios-match-1 {a UUID address is checked by the name against the MAC in the advertisement} -body {
    list [::lumicurve::name_matches LC-3456 $::ios_uuid] [::lumicurve::name_matches Decent $::ios_uuid] \
        [::lumicurve::advertised_mode [ios_advertisement 0] $::ios_uuid LC-3456] \
        [::lumicurve::advertised_mode [ios_advertisement 2] $::ios_uuid LC-3456] \
        [::lumicurve::advertised_mode [ios_advertisement 0] $::ios_uuid LC-3457] \
        [::lumicurve::advertised_mode [ios_advertisement 0] $::ios_uuid]
} -result {1 0 0 2 -1 -1}

test lumicurve-ios-scan-1 {iOS scan events list the scale and connect on fresh basic mode} -setup reset_lab -body {
    set ::settings(scale_bluetooth_address) $::ios_uuid
    ios_scan 0
    set first $::ble_calls
    incr ::now 500
    ios_scan 0
    list [dict get [lindex $::peripheral_device_list 0] devicefamily] $first $::ble_calls
} -result [list lumicurve {} [list [list connect $::ios_uuid de1_ble_handler false]]]

test lumicurve-ios-scan-2 {iOS scan events in another mode never connect} -setup reset_lab -body {
    set ::settings(scale_bluetooth_address) $::ios_uuid
    ios_scan 1; incr ::now 500; ios_scan 1
    set ::ble_calls
} -result {}

test lumicurve-ios-scan-3 {another LC scale seen from the same UUID is rejected} -setup reset_lab -body {
    set ::settings(scale_bluetooth_address) $::ios_uuid
    ios_scan 0 LC-9999; incr ::now 500; ios_scan 0 LC-9999
    set ::ble_calls
} -result {}

test lumicurve-transient-basic-1 {one old basic advertisement after a mode change cannot cause reconnect} -setup reset_lab -body {
    observe 0; ble_connect_to_scale
    incr ::now 10; observe 1; ble_connect_to_scale
    incr ::now 500; ble_connect_to_scale
    set ::ble_calls
} -result {}

test lumicurve-stable-basic-1 {multiple observations must span the confirmation interval} -setup reset_lab -body {
    observe 0; ble_connect_to_scale
    incr ::now 100; observe 0; ble_connect_to_scale
    set early $::ble_calls
    incr ::now 400; observe 0; ble_connect_to_scale
    list $early $::ble_calls
} -result {{} {{connect C0:FF:EE:12:34:56 de1_ble_handler false}}}

test lumicurve-interrupted-basic-1 {a non-basic observation restarts the confirmation interval} -setup reset_lab -body {
    observe 0; incr ::now 400; observe 1
    incr ::now 100; observe 0; ble_connect_to_scale
    set early $::ble_calls
    incr ::now 500; observe 0; ble_connect_to_scale
    list $early $::ble_calls
} -result {{} {{connect C0:FF:EE:12:34:56 de1_ble_handler false}}}

test lumicurve-gapped-basic-1 {widely separated advertisements do not count as stable basic mode} -setup reset_lab -body {
    observe 0; incr ::now 2000; observe 0; ble_connect_to_scale
    set ::ble_calls
} -result {}

test lumicurve-burst-basic-1 {waiting after a short burst does not qualify as sustained advertising} -setup reset_lab -body {
    observe 0; incr ::now 10; observe 0
    incr ::now 500; ble_connect_to_scale
    set ::ble_calls
} -result {}

test lumicurve-name-1 {exact LC name with matching MAC suffix} -setup reset_lab -body {
    set result {}
    foreach name {LC-3456 LC-3457 LC-3456X LC-345 LC-3g56 LC- lc-3456} {
        lappend result [::lumicurve::name_matches $name $::settings(scale_bluetooth_address)]
    }
    lappend result [::lumicurve::name_matches LC-a0F0 C0:FF:EE:12:A0:F0]
} -result {1 0 0 0 0 0 0 1}

test lumicurve-bad-name-1 {missing or invalid new name clears previous approval} -setup reset_lab -body {
    set result {}
    foreach name {LC-FFFF LC-XXXX {}} {
        qualify_basic
        set record [dict create handle scanner state scanning address $::settings(scale_bluetooth_address) scandata [advertisement 0]]
        if {$name ne ""} {dict set record name $name}
        de1_ble_handler scan $record
        lappend result [::lumicurve::may_connect]
    }
    list $result $::ble_calls
} -result {{0 0 0} {}}

test lumicurve-ad-bitmask-1 {ignore high bits, reject reserved mode and ambiguous data} -setup reset_lab -body {
    set result {}
    foreach value {0x80 0x81 0xff} {
        lappend result [::lumicurve::advertised_mode [advertisement $value] $::settings(scale_bluetooth_address)]
    }
    lappend result [::lumicurve::advertised_mode [advertisement 0][advertisement 1] $::settings(scale_bluetooth_address)]
    observe 7; incr ::now 500; observe 7
    lappend result [::lumicurve::may_connect]
} -result {0 1 7 -1 0}

test lumicurve-permission-1 {revoke permission with fresh saved observations, then recover} -setup reset_lab -body {
    qualify_basic
    set ::android 1
    proc android_permissions_needed {kind} {return android.permission.BLUETOOTH_CONNECT}
    proc borg {args} {return $::granted}
    set ::granted 0
    set ::scanning 1
    ble_connect_to_scale
    set denied $::ble_calls
    set ::granted 1
    ble_connect_to_scale
    list $denied [lindex $::ble_calls 0 0]
} -cleanup {
    rename borg {}
    rename android_permissions_needed {}
} -result {{} connect}

test lumicurve-refresh-real-1 {waiting path runs the real Android scan gate again} -setup reset_lab -body {
    rename scanning_restart fake_scanning_restart
    rename real_scanning_restart scanning_restart
    set ::android 1
    proc android_permissions_needed {kind} {return android.permission.BLUETOOTH_SCAN}
    proc android_request_permissions {missing} {return $missing}
    proc borg {args} {return $::granted}
    set ::granted 0
    ::lumicurve::ensure_scan
    set denied [list $::scanning $::ble_calls]
    set ::granted 1
    incr ::now 3000
    ::lumicurve::ensure_scan
    list $denied $::scanning $::ble_calls
} -cleanup {
    rename borg {}
    rename android_permissions_needed {}
    rename android_request_permissions {}
    rename scanning_restart real_scanning_restart
    rename fake_scanning_restart scanning_restart
} -result {{0 {}} 1 {{start scanner-test}}}

test lumicurve-identity-1 {per-model decimal floors and isolated engineering exception} -body {
    set result {}
    foreach {model fw} {
        CK850 053.23 CK850 053.24 CK850 054.00 CK850_EN 011.08 CK850_EN 011.09
        CK850_JP 012.09 CK850_JP 012.10 CK850_JP 011.99 CK850 012.10 CK850 306.23
        CK850 304.22 CK850 302.21 CK850_EN 306.23 CK850 053.2 CK850 V053.24
        CK850x 099.99 CK850 {} CK850 053.24x
    } {lappend result [::lumicurve::supported $model $fw]}
    set result
} -result {0 1 1 0 1 0 1 0 0 1 0 0 0 0 0 0 0 0}

test lumicurve-gatt-1 {read only model and firmware then subscribe only to FFF3} -setup reset_lab -body {
    start_lab
    sample_lab
    ::device::scale::tare
    set before [list $::weights $::device::scale::_tare_awaiting_zero]
    identify CK850_EN 011.09
    sample_lab
    set early [::lumicurve::can_control]
    gatt_event descriptor connected FFF3 w {}
    sample_lab
    list $before $early [lrange $::ble_calls 1 end] [::lumicurve::can_control]
} -result {{{} False} 0 {{read ble-test 180A 7 2A24 8} {read ble-test 180A 7 2A26 9} {enable ble-test FFF0 1 FFF3 3}} 1}

proc notify_ack {duuid hex} {
    de1_ble_handler descriptor [dict create handle ble-test state connected address $::settings(scale_bluetooth_address) \
        suuid FFF0 sinstance 1 cuuid FFF3 cinstance 3 access w duuid $duuid value [binary format H* $hex]]
}

test lumicurve-other-descriptor-1 {an unrelated write cannot authorize FFF3 or release the queue} -setup {
    reset_lab; start_lab; identify CK850_JP 012.10
} -body {
    notify_ack 2901 0100
    sample_lab
    scale_timer_start
    set before [list $::lumicurve::phase [::lumicurve::can_control] $::weights [::lumicurve::owns_queue] [lsearch -index 0 -exact $::ble_calls write]]
    notify_ack 2902 0100
    sample_lab
    list $before $::lumicurve::phase [::lumicurve::can_control]
} -result {{FFF3 0 {} 1 -1} stream 1}

test lumicurve-disable-1 {a disabled CCCD is not an enable ACK} -setup {
    reset_lab; start_lab; identify CK850_EN 011.09
} -body {
    notify_ack 2902 0000
    sample_lab
    scale_timer_start
    list $::lumicurve::phase [::lumicurve::can_control] $::weights [lsearch -index 0 -exact $::ble_calls write]
} -result {idle 0 {} -1}

test lumicurve-cccd-bad-value-1 {reject indications, truncated payloads and trailing bytes} -body {
    set result {}
    foreach hex {0200 01 010000} {
        reset_lab; start_lab; identify
        notify_ack 2902 $hex
        sample_lab
        lappend result $::lumicurve::phase [::lumicurve::can_control]
    }
    set result
} -result {idle 0 idle 0 idle 0}

test lumicurve-cccd-full-1 {full descriptor UUID accepts a binary notification enable} -setup {
    reset_lab; start_lab; identify
} -body {
    notify_ack 00002902-0000-1000-8000-00805f9b34fb 0100
    set before [::lumicurve::can_control]
    sample_lab
    list $before $::lumicurve::phase [::lumicurve::can_control]
} -result {0 stream 1}

test lumicurve-cccd-renewal-1 {disabled notifications during resubscription revoke previous authorization} -setup {
    reset_lab; connect_lab; sample_lab
} -body {
    ::lumicurve::enable_notifications
    notify_ack 2902 0000
    scale_timer_start
    list $::lumicurve::phase [::lumicurve::can_control] [lsearch -index 0 -exact $::ble_calls write]
} -result {idle 0 -1}

test lumicurve-incompatible-1 {old firmware closes and suppresses reconnect on the same address} -setup reset_lab -body {
    start_lab
    identify CK850 053.23
    qualify_basic
    ble_connect_to_scale
    list $::de1(scale_device_handle) [::lumicurve::may_connect] [lmap call $::ble_calls {lindex $call 0}]
} -result {0 0 {connect read read close close}}

test lumicurve-missing-dis-1 {missing DIS never inherits a machine characteristic or schedules scale connect} -setup reset_lab -body {
    set ::sinstance(180A) 7
    set ::cinstance(2A24) 8
    start_lab {2A26 FFF3 FFF1}
    list $::de1(scale_device_handle) [lsearch -glob $::scheduled *callbacks::on_connect*] [lsearch -index 0 -exact $::ble_calls read]
} -result {0 -1 -1}

test lumicurve-control-scope-1 {unit, config and malformed commands blocked at both queue ends} -setup {reset_lab; connect_lab} -body {
    sample_lab 0x80 1494
    scale_enable_grams
    foreach hex {64020100 65020100 6c020301 6c020300ff 6c02020 00000000} {
        ::lumicurve::command $hex
        ::lumicurve::perform $::lumicurve::generation ble-test FFF1 $::now $hex
    }
    list $::ble_calls $::de1(cmdstack) $::weights
} -result {{} {} {{149.4 100.5}}}

test lumicurve-control-target-1 {every control uses Write With Response on FFF1} -setup {reset_lab; connect_lab} -body {
    sample_lab
    scale_timer_start; scale_timer_stop; scale_timer_reset; ::device::scale::tare
    for {set i 0} {$i < 4} {incr i} {gatt_event characteristic connected FFF1 w {}}
    list [llength $::ble_calls] [lsort -unique [lmap call $::ble_calls {lrange $call 0 end-1}]] $::de1(wrote)
} -result {4 {{write ble-test FFF0 1 FFF1 2 2}} 0}

test lumicurve-live-frame-1 {trailing bytes and overload revoke pending controls} -setup {reset_lab; connect_lab} -body {
    set bad [string replace [frame 0 999] 1 1 [binary format c 15]][binary format x]
    set result {}
    foreach data [list $bad [frame 0x40 999]] {
        sample_lab
        set ::de1(wrote) 1
        scale_timer_start
        gatt_event characteristic connected FFF3 c $data
        lappend result [::lumicurve::can_control] $::de1(cmdstack)
        set ::de1(wrote) 0
    }
    list $result $::weights $::ble_calls
} -result {{0 {} 0 {}} {{10.6 100.5} {10.6 100.5}} {}}

test lumicurve-notification-only-1 {wrong access, old handle, missing attributes, late frame ignored} -setup {reset_lab; connect_lab} -body {
    gatt_event characteristic connected FFF3 r [frame 0]
    gatt_event characteristic connected FFF3 c [frame 0] ble-old
    de1_ble_handler characteristic [dict create state connected handle ble-test access c suuid FFF0 cuuid FFF3]
    ::lumicurve::notify ble-test [frame 0] [expr {[stamp]-2}]
    list $::weights [::lumicurve::can_control]
} -result {{} 0}

test lumicurve-stale-queue-1 {aged tare expires despite fresh notifications and does not arm detection} -setup {reset_lab; connect_lab} -body {
    sample_lab
    set ::de1(wrote) 1
    ::device::scale::tare
    incr ::now 1001
    sample_lab
    set ::de1(wrote) 0
    run_next_userdata_cmd
    list $::ble_calls $::de1(wrote) $::device::scale::_tare_awaiting_zero
} -result {{} 0 False}

test lumicurve-tare-coalesce-1 {automatic tare while queued is throttled} -setup {reset_lab; connect_lab} -body {
    set ::de1(wrote) 1
    for {set i 0} {$i < 6} {incr i} {
        incr ::now 100
        sample_lab
        ::device::scale::tare
    }
    set before [list [llength $::de1(cmdstack)] $::device::scale::_tare_awaiting_zero]
    set ::de1(wrote) 0
    run_next_userdata_cmd
    list $before [llength $::ble_calls] $::device::scale::_tare_awaiting_zero
} -result {{1 False} 1 True}

test lumicurve-fast-disconnect-1 {purge before synchronous retry, reject replay on reused handle} -setup {reset_lab; connect_lab} -body {
    sample_lab
    set ::de1(wrote) 1
    scale_timer_start
    set old [lindex $::de1(cmdstack) 0 1]
    link disconnected
    set state [list $::lumicurve::handle $::currently_connecting_scale_handle $::de1(cmdstack) [::lumicurve::may_connect]]
    set ::de1(wrote) 0
    connect_lab
    sample_lab
    {*}$old
    list $state $::ble_calls
} -result {{0 0 {} 0} {}}

test lumicurve-queue-unlock-1 {mode switch while FFF1 pending unblocks the next DE1 command} -setup {reset_lab; connect_lab} -body {
    sample_lab
    scale_timer_start
    set ::de1(device_handle) machine
    set ::sent 0
    userdata_append machine {incr ::sent}
    sample_lab 1
    run_next_userdata_cmd
    list $::sent $::de1(cmdstack) $::lumicurve::phase
} -result {1 {} idle}

test lumicurve-foreign-queue-1 {late callbacks cannot unlock in-flight machine command} -setup {reset_lab; connect_lab} -body {
    set ::de1(wrote) 1
    set ::de1(previouscmd) {ble read machine}
    link disconnected ble-old
    gatt_event characteristic connected FFF1 w {} ble-old
    gatt_event descriptor connected FFF3 w {} ble-old
    sample_lab 1
    list $::de1(wrote) $::de1(previouscmd)
} -result {1 {ble read machine}}

test lumicurve-interleaved-1 {machine status clears shared lock during identification} -setup reset_lab -body {
    start_lab
    set ::de1(wrote) 0
    gatt_event characteristic connected 2A24 r CK850
    set first $::lumicurve::phase
    set ::de1(previouscmd) {ble read machine}
    gatt_event characteristic connected 2A26 r 053.24
    set second [list $::lumicurve::phase $::de1(wrote) $::de1(previouscmd)]
    set ::de1(wrote) 0
    run_next_userdata_cmd
    gatt_event descriptor connected FFF3 w {}
    list $first $second $::lumicurve::phase
} -result {2A26 {FFF3 1 {ble read machine}} stream}

test lumicurve-ack-1 {a second command waits for the first acknowledgement even if the global queue advances} -setup {reset_lab; connect_lab} -body {
    sample_lab
    scale_timer_start
    set old $::lumicurve::operation
    set ::de1(wrote) 0
    scale_timer_stop
    set before [llength $::ble_calls]
    gatt_event characteristic connected FFF1 w {}
    ::lumicurve::response_timeout $old
    list $before [lmap call $::ble_calls {binary encode hex [lindex $call end]}] $::lumicurve::phase
} -result {1 {6c020200 6c020201} stream}

test lumicurve-ack-timeout-1 {missing GATT response releases the link and queue} -setup {reset_lab; connect_lab} -body {
    sample_lab
    scale_timer_start
    ::lumicurve::response_timeout $::lumicurve::operation
    list $::de1(wrote) $::lumicurve::phase [::lumicurve::can_control]
} -result {0 idle 0}

test lumicurve-sample-1 {engineering CK850 sample also works with standard full UUIDs} -setup reset_lab -body {
    proc uuid {short} {string tolower "0000${short}-0000-1000-8000-00805f9b34fb"}
    qualify_basic
    ble_connect_to_scale
    foreach {parent si child ci} {180A 7 2A24 8 180A 7 2A26 9 FFF0 1 FFF1 2 FFF0 1 FFF3 3} {
        set item($child) [dict create handle ble-test suuid [uuid $parent] sinstance $si cuuid [uuid $child] cinstance $ci]
        de1_ble_handler characteristic [dict merge $item($child) {state discovery}]
    }
    link connected
    foreach {short data} {2A24 CK850 2A26 306.23} {
        de1_ble_handler characteristic [dict merge $item($short) [dict create state connected access r value $data]]
    }
    de1_ble_handler descriptor [dict merge $item(FFF3) {state connected access w}]
    set ev [dict merge $item(FFF3) [dict create state connected access c value [frame 0 1494]]]
    de1_ble_handler characteristic [dict replace $ev cinstance 42]
    de1_ble_handler characteristic $ev
    list $::weights [::lumicurve::can_control]
} -cleanup {rename uuid {}} -result {{{149.4 100.5}} 1}

test lumicurve-early-nonbasic-1 {mode changes during identity check must release immediately} -setup {reset_lab; start_lab} -body {
    sample_lab 7
    list $::de1(scale_device_handle) $::de1(wrote) $::lumicurve::phase
} -result {0 0 idle}

test lumicurve-dis-timeout-1 {missing model response releases instead of using a cached version} -setup {reset_lab; start_lab} -body {
    gatt_event characteristic connected 2A24 r CK850 ble-old
    ::lumicurve::response_timeout $::lumicurve::operation
    list $::de1(scale_device_handle) $::lumicurve::phase [lsearch -index 0 -exact $::ble_calls enable]
} -result {0 idle -1}

test lumicurve-gatt-no-response-1 {unsuccessful transport write never arms tare} -setup {reset_lab; connect_lab} -body {
    sample_lab
    rename ble lab_ble
    proc ble {args} {return 0}
    ::device::scale::tare
    list $::device::scale::_tare_awaiting_zero $::de1(wrote) $::lumicurve::pending
} -cleanup {rename ble {}; rename lab_ble ble} -result {False 0 {}}

test lumicurve-tare-clock-1 {a queued second request cannot refresh an expired first window} -setup {reset_lab; connect_lab} -body {
    sample_lab
    ::device::scale::tare
    gatt_event characteristic connected FFF1 w {}
    set sent $::device::scale::_tare_last_requested
    incr ::now 1080
    sample_lab
    set ::de1(wrote) 1
    ::device::scale::tare
    set before [expr {$::device::scale::_tare_last_requested == $sent}]
    incr ::now 30
    set ::de1(wrote) 0
    run_next_userdata_cmd
    list $before [llength $::ble_calls] [expr {$::device::scale::_tare_last_requested - $sent}]
} -result {1 2 1110}

test lumicurve-tare-deferred-1 {coalesce waiting copies even after another BLE event drains the queue} -setup {reset_lab; connect_lab} -body {
    sample_lab
    scale_timer_start
    set ::de1(wrote) 0
    ::device::scale::tare
    ::device::scale::tare
    set before [list [llength $::lumicurve::deferred] $::device::scale::_tare_last_requested [llength $::de1(cmdstack)]]
    gatt_event characteristic connected FFF1 w {}
    run_next_userdata_cmd
    list $before [llength $::ble_calls] $::device::scale::_tare_awaiting_zero
} -result {{1 0 0} 2 True}

test lumicurve-unrelated-disconnect-1 {another address cannot clear the active link} -setup {reset_lab; connect_lab} -body {
    sample_lab
    ::device::scale::tare
    ::lumicurve::on_disconnect {address C0:FF:EE:12:34:57}
    list $::lumicurve::handle $::device::scale::_tare_awaiting_zero
} -result {ble-test True}

test lumicurve-selection-cleanup-1 {late cleanup must not clear another scale's tare state} -setup {reset_lab; connect_lab} -body {
    set ::settings(scale_type) decentscale
    set ::device::scale::_tare_awaiting_zero True
    set ::device::scale::_tare_last_requested 99987
    ::lumicurve::reset
    list $::device::scale::_tare_awaiting_zero $::device::scale::_tare_last_requested
} -result {True 99987}

test lumicurve-old-notify-1 {an older callback cannot revoke a newer stream or cancel valid controls} -setup {reset_lab; connect_lab} -body {
    set old [stamp]
    incr ::now 100
    sample_lab 0 914
    set ::de1(wrote) 1
    ::device::scale::tare
    foreach data [list [frame 1] {} [frame 0x40] [frame 0 0]] {
        ::lumicurve::notify ble-test $data $old
    }
    list $::weights [::lumicurve::can_control] [llength $::de1(cmdstack)]
} -result {{{91.4 100.6}} 1 1}

# Exercise the real Sleep -> Idle state packet handler and BLE scanner.
# Run just the Lumicurve recovery callbacks; no Tk, USB enumeration or radio.
source [file join $::test_app_dir binary.tcl]
rename scanning_restart {}
rename real_scanning_restart scanning_restart
proc skins_page_change_due_to_de1_state_change args {}
proc android_permissions_needed {kind} {return android.permission.BLUETOOTH_SCAN}
proc android_request_permissions {missing} {return $missing}
proc borg {args} {return $::granted}
proc state_packet {id} {update_de1_state [binary format cc $id 0]}
proc wake_setup {{type lumicurve}} {
    reset_lab
    set ::lumicurve::asleep 0
    set ::lumicurve::wake_check ""
    set ::android 1
    set ::granted 1
    set ::settings(scale_type) $type
    set ::settings(keep_scale_on) 0
    set ::currently_connecting_de1_handle 0
    array set ::de1_num_state {0 Sleep 1 GoingToSleep 2 Idle}
    set ::de1_substate_types(0) ready
    array set ::de1 {state 2 substate 0 device_handle machine}
    set ::scanning 0
    state_packet 2
    set ::scheduled {}
}
proc run_recovery {ms} {
    incr ::now $ms
    set pending $::scheduled
    set ::scheduled {}
    foreach item $pending {
        lassign $item delay cmd
        if {$delay eq $ms && [string match ::lumicurve::* [lindex $cmd 0]]} {
            {*}$cmd
        } else {
            lappend ::scheduled $item
        }
    }
}
proc ad_packet {mode} {
    de1_ble_handler scan [dict create address $::settings(scale_bluetooth_address) name LC-3456 scandata [advertisement $mode]]
}
proc operations {} {lmap call $::ble_calls {lindex $call 0}}

test lumicurve-sleep-release {app-initiated disconnect must stay disconnected until wake} -setup wake_setup -body {
    connect_lab
    state_packet 1
    state_packet 0
    scale_disconnect_now
    set ::ble_calls {}
    run_recovery 250
    ad_packet 0
    incr ::now 500
    ad_packet 0
    set sleeping [operations]
    state_packet 2
    ad_packet 0
    set first [operations]
    incr ::now 500
    ad_packet 0
    run_recovery 1500
    list $sleeping $first [operations]
} -result {{} start {start connect}}

test lumicurve-sleep-cold {initial Sleep value must not disable app startup} -setup wake_setup -body {
    set ::de1(state) 0
    ble_connect_to_scale
    state_packet 2
    run_recovery 1500
    list $::scanning [operations]
} -result {1 start}

test lumicurve-wake-shared {never stop an inherited scan, even when the scale is powered off} -setup wake_setup -body {
    set ::scanning 1
    state_packet 0
    incr ::now 610000
    state_packet 2
    run_recovery 1500
    run_recovery 1500
    set before [operations]
    ad_packet 1
    ad_packet 0
    incr ::now 600
    ad_packet 0
    list $before [operations]
} -result {{} connect}

test lumicurve-wake-idle {scanner goes idle just after wake} -setup wake_setup -body {
    state_packet 0
    state_packet 2
    de1_ble_handler connection {state idle handle scanner-test}
    run_recovery 1500
    list $::scanning [operations]
} -result {1 {start start}}

test lumicurve-wake-pourover {a working scan observes non-basic mode without a connection} -setup wake_setup -body {
    set ::scanning 1
    state_packet 0
    state_packet 2
    ad_packet 1
    run_recovery 1500
    list $::scanning [operations]
} -result {1 {}}

test lumicurve-wake-fresh {require two new basic advertisements even after a short nap} -setup wake_setup -body {
    set ::scanning 1
    observe 0
    state_packet 0
    incr ::now 600
    ad_packet 0
    state_packet 2
    incr ::now 500
    ad_packet 0
    set first [operations]
    incr ::now 500
    ad_packet 0
    list $first [operations]
} -result {{} connect}

test lumicurve-sleep-pending {cancel a pending attempt and ignore late callbacks during sleep} -setup wake_setup -body {
    qualify_basic
    ble_connect_to_scale
    state_packet 0
    set released [expr {$::lumicurve::handle == 0 && [lsearch -exact [operations] close] >= 0}]
    set ::ble_calls {}
    link disconnected
    run_recovery 250
    list $released $::currently_connecting_scale_handle [operations]
} -result {1 0 {}}

test lumicurve-wake-stream {fresh discovery, identification and weight subscription after wake} -setup wake_setup -body {
    state_packet 0
    state_packet 2
    ad_packet 0
    incr ::now 500
    ad_packet 0
    foreach short {2A24 2A26 FFF1 FFF2 FFF3} {gatt_event characteristic discovery $short d {}}
    link connected
    identify
    gatt_event descriptor connected FFF3 w {}
    sample_lab 0 914
    run_recovery 1500
    list $::lumicurve::phase [lindex $::weights end 0] [llength [lsearch -all [operations] connect]]
} -result {stream 91.4 1}

test lumicurve-sleep-keep {keep_scale_on does not close a live stream} -setup wake_setup -body {
    connect_lab
    set ::settings(keep_scale_on) 1
    state_packet 0
    state_packet 2
    run_recovery 1500
    list $::de1(scale_device_handle) [operations]
} -result {ble-test {}}

foreach {id change} {
    machine {set ::de1(device_handle) 0}
    permission {set ::granted 0}
    changed {set ::settings(scale_bluetooth_address) C0:FF:EE:00:01:23}
    other {set ::settings(scale_type) bookoo}
    sleep {state_packet 0}
    update {set ::de1(in_fw_update_mode) 1}
    bluetooth {set ::has_bluetooth 0}
    pending {set ::currently_connecting_scale_handle other}
} {
    test lumicurve-wake-cancel-$id {a delayed check must respect current state} -setup wake_setup -body {
        set ::scanning 1
        state_packet 0
        state_packet 2
        de1_ble_handler connection {state idle handle scanner-test}
        eval $change
        run_recovery 1500
        operations
    } -result {}
}

foreach type {acaiascale felicita bookoo difluid timemore_dot} {
    test other-wake-$type {unchanged saved-address reconnect for other BLE scales} -setup {wake_setup $type} -body {
        state_packet 0
        state_packet 2
        run_recovery 1500
        operations
    } -result connect
}

# Transient discovery failures must not disable a supported scale until app restart.
foreach {case chars model revision} {
    missing_model   {2A26 FFF1 FFF3} - -
    missing_fw      {2A24 FFF1 FFF3} - -
    missing_notify  {2A24 2A26 FFF1} - -
    missing_write   {2A24 2A26 FFF3} - -
    empty_model     {} {} 053.24
    empty_revision  {} CK850 {}
} {
    test lumicurve-wake-recheck-$case {no retry loop; re-identify on wake before allowing data} -setup wake_setup -body {
        if {[llength $chars]} {
            start_lab $chars
        } else {
            start_lab
            identify $model $revision
        }
        set ::ble_calls {}
        qualify_basic
        ble_connect_to_scale
        run_recovery 250
        set early [operations]
        state_packet 0
        state_packet 2
        ad_packet 1
        ad_packet 0
        set first [operations]
        incr ::now 550
        ad_packet 0
        foreach short {2A24 2A26 FFF1 FFF3} {gatt_event characteristic discovery $short d {}}
        link connected
        sample_lab 0 555
        set before [llength $::weights]
        identify
        gatt_event descriptor connected FFF3 w {}
        sample_lab 0 914
        list $early $first $before [llength $::weights] [lindex $::weights end 0] [llength [lsearch -all [operations] connect]]
    } -result {{} start 0 1 91.4 1}
}

foreach {case model revision} {
    legacy CK850 053.23
    unknown OTHER 053.24
    unknown_empty OTHER {}
    invalid CK850 999.90
} {
    test lumicurve-wake-block-$case {an incompatible device stays blocked across wake} -setup wake_setup -body {
        start_lab
        identify $model $revision
        set ::ble_calls {}
        state_packet 0
        state_packet 2
        qualify_basic
        ble_connect_to_scale
        run_recovery 1500
        list [operations] [::lumicurve::can_control]
    } -result {{} 0}
}

test lumicurve-wake-repeated-incomplete {a second incomplete discovery cannot spin or write} -setup wake_setup -body {
    start_lab {2A26 FFF1 FFF3}
    state_packet 0
    state_packet 2
    set ::ble_calls {}
    start_lab {2A26 FFF1 FFF3}
    run_recovery 250
    run_recovery 1500
    qualify_basic
    ble_connect_to_scale
    scale_timer_start
    list [llength [lsearch -all [operations] connect]] [lsearch -exact [operations] write] [::lumicurve::can_control]
} -result {1 -1 0}

set failed $::tcltest::numTests(Failed)
cleanupTests
exit [expr {$failed > 0}]

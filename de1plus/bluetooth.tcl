package provide de1_bluetooth 1.1

package require de1_comms
package require de1_device_scale 1.0
package require de1_logging 1.2

namespace eval ::bt {

	proc ::bt::msg {first args} {

		if { ![::logging::ble_log_enabled $first] } return
		::logging::default_logger $first "bluetooth:" {*}$args
	}
}

## Scales
### Generics

proc scale_enable_lcd {} {
	::bt::msg -NOTICE scale_enable_lcd
	if {$::settings(scale_type) == "atomaxskale"} {
		skale_enable_lcd
	} elseif {$::settings(scale_type) == "decentscale"} {
		decentscale_enable_lcd
		# double-sending command, half a second later, because sometimes the decent scale command buffer has not finished the previous command and drops the next one
		after 1000 decentscale_enable_lcd
	}
}

proc scale_disable_lcd {} {
	::bt::msg -NOTICE scale_disable_lcd
	if {$::settings(scale_type) == "atomaxskale"} {
		set do_this 1
		if {$do_this == 1} {
			skale_disable_lcd
		}
	} elseif {$::settings(scale_type) == "decentscale"} {

		set do_this 1
		if {$do_this == 1} {
			# disabled the LCD off for Decent Scale, so that we don't give false impression tha the scale is off
			# ideally in future firmware we can find out if they are on usb power, and disable LEDs if they are
			decentscale_disable_lcd
			# double-sending command, half a second later, because sometimes the decent scale command buffer has not finished the previous command and drops the next one
			#after 500 decentscale_disable_lcd
		}
	}
}

proc scale_timer_start {} {
	::bt::msg -NOTICE scale_timer_start

	if {$::settings(scale_type) == "atomaxskale"} {
		skale_timer_start
	} elseif {$::settings(scale_type) == "decentscale"} {
		decentscale_timer_start
		# double-sending command, half a second later, because sometimes the decent scale command buffer has not finished the previous command and drops the next one
		after 500 decentscale_timer_start
	} elseif {$::settings(scale_type) == "felicita"} {
		felicita_start_timer
	} elseif {$::settings(scale_type) == "bookoo"} {
		bookoo_start_timer
	} elseif {$::settings(scale_type) == "atomheart_eclair"} {
		atomheart_eclair_start_timer
	} elseif {$::settings(scale_type) == "eureka_precisa"} {
		eureka_precisa_start_timer
	} elseif {$::settings(scale_type) == "solo_barista"} {
		solo_barista_start_timer
		# double-sending command, half a second later, because sometimes the solo barista scale command buffer has not finished the previous command and drops the next one
		after 500 solo_barista_start_timer
	} elseif {$::settings(scale_type) == "difluid"} {
		difluid_start_timer
	} elseif {$::settings(scale_type) == "timemore_dot"} {
		timemore_dot_start_timer
	} elseif {$::settings(scale_type) == "lumicurve"} {
		::lumicurve::command 6c020200
	}
}

proc scale_timer_stop {} {
	::bt::msg -NOTICE scale_timer_stop

	if {$::settings(scale_type) == "atomaxskale"} {
		skale_timer_stop
	} elseif {$::settings(scale_type) == "decentscale"} {
		decentscale_timer_stop
		# double-sending command, half a second later, because sometimes the decent scale command buffer has not finished the previous command and drops the next one
		after 500 decentscale_timer_stop
	} elseif {$::settings(scale_type) == "felicita"} {
		felicita_stop_timer
	} elseif {$::settings(scale_type) == "bookoo"} {
		bookoo_stop_timer
	} elseif {$::settings(scale_type) == "atomheart_eclair"} {
		atomheart_eclair_stop_timer
	} elseif {$::settings(scale_type) == "eureka_precisa"} {
		eureka_precisa_stop_timer
	} elseif {$::settings(scale_type) == "solo_barista"} {
		solo_barista_stop_timer
		# double-sending command, half a second later, because sometimes the solo barista scale command buffer has not finished the previous command and drops the next one
		after 500 solo_barista_stop_timer
	} elseif {$::settings(scale_type) == "difluid"} {
		difluid_stop_timer
		difluid_reset_timer
	} elseif {$::settings(scale_type) == "timemore_dot"} {
		timemore_dot_stop_timer
	} elseif {$::settings(scale_type) == "lumicurve"} {
		::lumicurve::command 6c020201
	}
}


# timer off is badly named, it actually is "timer set to zero"
proc scale_timer_reset {} {
	::bt::msg -NOTICE scale_timer_reset

	if {$::settings(scale_type) == "atomaxskale"} {
		skale_timer_reset
	} elseif {$::settings(scale_type) == "decentscale"} {
		decentscale_timer_reset
		# double-sending command, half a second later, because sometimes the decent scale command buffer has not finished the previous command and drops the next one
		after 500 decentscale_timer_reset
	} elseif {$::settings(scale_type) == "felicita"} {
		felicita_timer_reset
	} elseif {$::settings(scale_type) == "bookoo"} {
		bookoo_timer_reset
	} elseif {$::settings(scale_type) == "atomheart_eclair"} {
		atomheart_eclair_timer_reset
	} elseif {$::settings(scale_type) == "eureka_precisa"} {
		eureka_precisa_reset_timer
	} elseif {$::settings(scale_type) == "solo_barista"} {
		solo_barista_reset_timer
		# double-sending command, half a second later, because sometimes the solo barista scale command buffer has not finished the previous command and drops the next one
		after 500 solo_barista_reset_timer
	} elseif {$::settings(scale_type) == "difluid"} {
		# moved the reset to the stop function because stop is more like a pause
	} elseif {$::settings(scale_type) == "timemore_dot"} {
		timemore_dot_reset_timer
	} elseif {$::settings(scale_type) == "lumicurve"} {
		::lumicurve::command 6c020202
	}
}

proc scale_tare {} {
	::bt::msg -NOTICE scale_tare

	::bt::msg -WARNING "DEPRECATED: scale_tare is deprecated in favor of ::device::scale::tare"
	::device::scale::tare
}

proc scale_enable_weight_notifications {} {

	# A scale on USB-C serial re-enables via its own transport; the BLE
	# decentscale_enable_notifications below would no-op (no BLE handle) over USB.
	# This is the path the scale watchdog uses to revive a stalled stream.
	if {[ifexists ::de1(scale_connectivity)] eq "usb"} {
		if {[llength [info commands de1_usb_scale_enable]]} { de1_usb_scale_enable }
		return
	}

	if {$::settings(scale_type) == "atomaxskale"} {
		skale_enable_weight_notifications
	} elseif {$::settings(scale_type) == "decentscale"} {
		decentscale_enable_notifications
	} elseif {$::settings(scale_type) == "acaiascale"} {
		acaia_enable_weight_notifications $::de1(suuid_acaia_ips) $::de1(cuuid_acaia_ips_age)
	} elseif {$::settings(scale_type) == "acaiapyxis"} {
		#acaia_enable_weight_notifications $::de1(suuid_acaia_pyxis) $::de1(cuuid_acaia_pyxis_status)
	} elseif {$::settings(scale_type) == "felicita"} {
		felicita_enable_weight_notifications
	} elseif {$::settings(scale_type) == "bookoo"} {
		bookoo_enable_weight_notifications
	} elseif {$::settings(scale_type) == "atomheart_eclair"} {
		atomheart_eclair_enable_weight_notifications
	} elseif {$::settings(scale_type) == "hiroiajimmy"} {
		hiroia_enable_weight_notifications
	}  elseif {$::settings(scale_type) == "eureka_precisa"} {
		eureka_precisa_enable_weight_notifications
	}  elseif {$::settings(scale_type) == "solo_barista"} {
		solo_barista_enable_weight_notifications
	}  elseif {$::settings(scale_type) == "smartchef"} {
		smartchef_enable_weight_notifications
	} elseif {$::settings(scale_type) == "difluid"} {
		difluid_enable_weight_notifications
	} elseif {$::settings(scale_type) == "varia_aku"} {
		varia_aku_enable_weight_notifications
	} elseif {$::settings(scale_type) == "timemore_dot"} {
		timemore_dot_enable_weight_notifications
	} elseif {$::settings(scale_type) == "lumicurve"} {
		::lumicurve::enable_notifications
	}
}

proc scale_enable_button_notifications {} {
	::bt::msg -NOTICE scale_enable_button_notifications

	if {$::settings(scale_type) == "atomaxskale"} {
		skale_enable_button_notifications
	} elseif {$::settings(scale_type) == "decentscale"} {
		# nothing
	}
}

proc scale_enable_grams {} {
	::bt::msg -NOTICE scale_enable_grams

	if {$::settings(scale_type) == "atomaxskale"} {
		skale_enable_grams
	} elseif {$::settings(scale_type) == "decentscale"} {
		# nothing to do, as this is already set as part of LED on command
	} elseif {$::settings(scale_type) == "eureka_precisa"} {
		eureka_precisa_set_unit
	} elseif {$::settings(scale_type) == "solo_barista"} {
		solo_barista_set_unit
	}
}


#### Atomax Skale
proc skale_timer_start {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomaxskale"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_skale))] == ""} {
		::bt::msg -DEBUG "Skale not connected, cannot start timer"
		return
	}

	set timeron [binary decode hex "DD"]
	userdata_append "SCALE: Skale : timer start" [list ble write $::de1(scale_device_handle) $::de1(suuid_skale) $::sinstance($::de1(suuid_skale)) $::de1(cuuid_skale_EF80) $::cinstance($::de1(cuuid_skale_EF80)) $timeron] 0

}

proc skale_enable_button_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomaxskale"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_skale))] == ""} {
		::bt::msg -DEBUG "Skale not connected, cannot enable button notifications"
		return
	}


	userdata_append "SCALE: enable Skale button notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_skale) $::sinstance($::de1(suuid_skale)) $::de1(cuuid_skale_EF82) $::cinstance($::de1(cuuid_skale_EF82))] 1
}


proc skale_enable_grams {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomaxskale"} {
		return
	}
	set grams [binary decode hex "03"]

	if {[ifexists ::sinstance($::de1(suuid_skale))] == ""} {
		::bt::msg -DEBUG "Skale not connected, cannot enable grams"
		return
	}

	userdata_append "SCALE: Skale : enable grams" [list ble write $::de1(scale_device_handle) $::de1(suuid_skale) $::sinstance($::de1(suuid_skale)) $::de1(cuuid_skale_EF80) $::cinstance($::de1(cuuid_skale_EF80)) $grams] 1
}

proc skale_enable_lcd {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomaxskale"} {
		return
	}
	set screenon [binary decode hex "ED"]
	set displayweight [binary decode hex "EC"]

	if {[ifexists ::sinstance($::de1(suuid_skale))] == ""} {
		::bt::msg -DEBUG "Skale not connected, cannot enable LCD"
		return
	}

	userdata_append "SCALE: Skale : enable LCD" [list ble write $::de1(scale_device_handle) $::de1(suuid_skale) $::sinstance($::de1(suuid_skale)) $::de1(cuuid_skale_EF80) $::cinstance($::de1(cuuid_skale_EF80)) $screenon] 0
	userdata_append "SCALE: Skale : display weight on LCD" [list ble write $::de1(scale_device_handle) $::de1(suuid_skale) $::sinstance($::de1(suuid_skale)) $::de1(cuuid_skale_EF80) $::cinstance($::de1(cuuid_skale_EF80)) $displayweight] 0

}

proc skale_disable_lcd {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomaxskale"} {
		return
	}
	set screenoff [binary decode hex "EE"]

	if {[ifexists ::sinstance($::de1(suuid_skale))] == ""} {
		::bt::msg -DEBUG "Skale not connected, cannot disable LCD"
		return
	}

	userdata_append "SCALE: Skale : disable LCD" [list ble write $::de1(scale_device_handle) $::de1(suuid_skale) $::sinstance($::de1(suuid_skale)) $::de1(cuuid_skale_EF80) $::cinstance($::de1(cuuid_skale_EF80)) $screenoff] 0
}

proc skale_timer_stop {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomaxskale"} {
		return
	}
	set tare [binary decode hex "D1"]

	if {[ifexists ::sinstance($::de1(suuid_skale))] == ""} {
		::bt::msg -DEBUG "Skale not connected, cannot stop timer"
		return
	}

	userdata_append "SCALE: Skale: timer stop" [list ble write $::de1(scale_device_handle) $::de1(suuid_skale) $::sinstance($::de1(suuid_skale)) $::de1(cuuid_skale_EF80) $::cinstance($::de1(cuuid_skale_EF80)) $tare] 0
}

proc skale_timer_reset {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomaxskale"} {
		return
	}
	set tare [binary decode hex "D0"]

	if {[ifexists ::sinstance($::de1(suuid_skale))] == ""} {
		::bt::msg -DEBUG "Skale not connected, cannot reset timer"
		return
	}

	userdata_append "SCALE: Skale: timer reset" [list ble write $::de1(scale_device_handle) $::de1(suuid_skale) $::sinstance($::de1(suuid_skale)) $::de1(cuuid_skale_EF80) $::cinstance($::de1(cuuid_skale_EF80)) $tare] 0
}

proc skale_tare {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomaxskale"} {
		return
	}
	set tare [binary decode hex "10"]

	# if this was a scheduled tare, indicate that the tare has completed
	unset -nocomplain ::scheduled_scale_tare_id

	#set ::de1(final_espresso_weight) 0

	if {[ifexists ::sinstance($::de1(suuid_skale))] == ""} {
		::bt::msg -DEBUG "Skale not connected, cannot tare"
		return
	}

	userdata_append "SCALE: Skale: tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_skale) $::sinstance($::de1(suuid_skale)) $::de1(cuuid_skale_EF80) $::cinstance($::de1(cuuid_skale_EF80)) $tare] 0
}

proc skale_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomaxskale"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_skale))] == ""} {
		::bt::msg -DEBUG "Skale not connected, cannot enable weight notifications"
		return
	}

	userdata_append "SCALE: enable Skale weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_skale) $::sinstance($::de1(suuid_skale)) $::de1(cuuid_skale_EF81) $::cinstance($::de1(cuuid_skale_EF81))] 1
}


#### Felicita
proc felicita_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "felicita"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_felicita))] == ""} {
		error "Felicita Scale not connected, cannot enable weight notifications"
		return
	}

	userdata_append "SCALE: enable felicita scale weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_felicita) $::sinstance($::de1(suuid_felicita)) $::de1(cuuid_felicita) $::cinstance($::de1(cuuid_felicita))] 1
}

proc felicita_tare {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "felicita"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_felicita))] == ""} {
		error "Felicita Scale not connected, cannot send tare cmd"
		return
	}

	set tare [binary decode hex "54"]

	userdata_append "SCALE: felicita tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_felicita) $::sinstance($::de1(suuid_felicita)) $::de1(cuuid_felicita) $::cinstance($::de1(cuuid_felicita)) $tare] 0
	# The tare is not yet confirmed to us, we can therefore assume it worked out
}

proc felicita_timer_reset {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "felicita"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_felicita))] == ""} {
		error "Felicita Scale not connected, cannot send timer cmd"
		return
	}

	set tare [binary decode hex "43"]

	userdata_append "SCALE: felicita timer reset" [list ble write $::de1(scale_device_handle) $::de1(suuid_felicita) $::sinstance($::de1(suuid_felicita)) $::de1(cuuid_felicita) $::cinstance($::de1(cuuid_felicita)) $tare] 0
}
proc felicita_start_timer {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "felicita"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_felicita))] == ""} {
		error "Felicita Scale not connected, cannot send timer cmd"
		return
	}

	set tare [binary decode hex "52"]

	userdata_append "SCALE: felicita timer start" [list ble write $::de1(scale_device_handle) $::de1(suuid_felicita) $::sinstance($::de1(suuid_felicita)) $::de1(cuuid_felicita) $::cinstance($::de1(cuuid_felicita)) $tare] 0
}
proc felicita_stop_timer {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "felicita"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_felicita))] == ""} {
		error "Felicita Scale not connected, cannot send timer cmd"
		return
	}

	set tare [binary decode hex "53"]

	userdata_append "SCALE: felicita timer stop" [list ble write $::de1(scale_device_handle) $::de1(suuid_felicita) $::sinstance($::de1(suuid_felicita)) $::de1(cuuid_felicita) $::cinstance($::de1(cuuid_felicita)) $tare] 0
}

proc felicita_parse_response { value } {
	if {[string bytelength $value] >= 9} {
		binary scan $value cucua1a6 h1 h2 sign weight
		if {[info exists weight] && $h1 == 1 && $h2 == 2 } {
			set weight [ scan $weight %d ]
			if {$weight == ""} { return }
			if {$sign == "-"} {
				set weight [expr $weight * -1]
			}
			::device::scale::process_weight_update [expr $weight / 100.0] ;# $event_time
		}
	}

  if {[string bytelength $value] >= 18} {
    binary scan $value c15cu unused battery
    if {[info exists battery]} {
      # ::bt::msg -INFO "received batt: ${battery}"
      set battery [scan $battery %u]
      # ::bt::msg -INFO "felicita battery: ${battery}"
      set batt_level [expr [expr [expr $battery - 129] / 29.0] * 10 ]; # my felicita batt level is jumping a lot from 158 to 157, causing jumps in %
      set batt_level [expr {round($batt_level)}]; # therefore I decided to round the lower value so we only have 10% level changes
      set batt_level [expr $batt_level * 10]
      # ::bt::msg -INFO "felicita batt level: ${batt_level}"
      set ::de1(scale_battery_level) $batt_level
    }
  }
}




#### bookoo
proc bookoo_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "bookoo"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_bookoo))] == ""} {
		error "bookoo Scale not connected, cannot enable weight notifications"
		return
	}

	userdata_append "SCALE: enable bookoo scale weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_bookoo) $::sinstance($::de1(suuid_bookoo)) $::de1(cuuid_bookoo) $::cinstance($::de1(cuuid_bookoo))] 1
}

proc bookoo_tare {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "bookoo"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_bookoo))] == ""} {
		error "bookoo Scale not connected, cannot send tare cmd"
		return
	}

	set tare [binary decode hex "030A01000008"]

	userdata_append "SCALE: bookoo tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_bookoo) $::sinstance($::de1(suuid_bookoo)) $::de1(cuuid_bookoo_cmd) $::cinstance($::de1(cuuid_bookoo_cmd)) $tare] 0
	# The tare is not yet confirmed to us, we can therefore assume it worked out
}

proc bookoo_timer_reset {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "bookoo"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_bookoo))] == ""} {
		error "bookoo Scale not connected, cannot send timer cmd"
		return
	}

	set tare [binary decode hex "030A0600000C"]

	userdata_append "SCALE: bookoo tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_bookoo) $::sinstance($::de1(suuid_bookoo)) $::de1(cuuid_bookoo_cmd) $::cinstance($::de1(cuuid_bookoo_cmd)) $tare] 0

}
proc bookoo_start_timer {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "bookoo"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_bookoo))] == ""} {
		error "bookoo Scale not connected, cannot send timer cmd"
		return
	}

	set tare [binary decode hex "030A0400000A"]

	userdata_append "SCALE: bookoo tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_bookoo) $::sinstance($::de1(suuid_bookoo)) $::de1(cuuid_bookoo_cmd) $::cinstance($::de1(cuuid_bookoo_cmd)) $tare] 0

}
proc bookoo_stop_timer {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "bookoo"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_bookoo))] == ""} {
		error "bookoo Scale not connected, cannot send timer cmd"
		return
	}

	set tare [binary decode hex "030A0500000D"]

	userdata_append "SCALE: bookoo tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_bookoo) $::sinstance($::de1(suuid_bookoo)) $::de1(cuuid_bookoo_cmd) $::cinstance($::de1(cuuid_bookoo_cmd)) $tare] 0

}

proc bookoo_parse_response { value } {

	#msg -ERROR "bookoo_parse_response [string bytelength $value] : [::logging::format_asc_bin $value]"

	if {[string bytelength $value] >= 9} {
		binary scan $value cucucucucucua1cucucu h1 h2 h3 h4 h5 h6 sign w1 w2 w3
		if {[info exists w3]} {

			# Combine the three bytes to get the weight (assuming big-endian order)
			set weight100 [expr {(($w1 << 16) | ($w2 << 8) | $w3)/100.0}]
			if {$sign == "-"} {
				set weight100 [expr {-1 * $weight100}]
			}

			set weight [round_to_two_digits $weight100]

			#msg -ERROR "parsing: $h1 $h2 sign:$sign wight:$weight / $w1 $w2 $w3"

			::device::scale::process_weight_update $weight
		}
	}
}

#### atomheart_eclair
proc atomheart_eclair_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomheart_eclair"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_atomheart_eclair))] == ""} {
		error "atomheart_eclair Scale not connected, cannot enable weight notifications"
		return
	}

	if {[::device::scale::is_reporting]} {
		return
	}

	set comment "SCALE: enable atomheart_eclair scale weight notifications"
	set cmd [list ble enable $::de1(scale_device_handle) $::de1(suuid_atomheart_eclair) $::sinstance($::de1(suuid_atomheart_eclair)) $::de1(cuuid_atomheart_eclair) $::cinstance($::de1(cuuid_atomheart_eclair))]

	foreach queued_cmd $::de1(cmdstack) {
		if {[lindex $queued_cmd 0] == $comment} {
			return
		}
	}

	if {[llength $::de1(cmdstack)] > 0} {
		set ::de1(cmdstack) [linsert $::de1(cmdstack) 0 [list $comment $cmd 1]]
		after 1 run_next_userdata_cmd
		return
	}

	userdata_append $comment $cmd 1
}

proc atomheart_eclair_tare {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomheart_eclair"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_atomheart_eclair))] == ""} {
		error "atomheart_eclair Scale not connected, cannot send tare cmd"
		return
	}

	set tare [binary decode hex "540101"]

	userdata_append "SCALE: atomheart_eclair tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_atomheart_eclair) $::sinstance($::de1(suuid_atomheart_eclair)) $::de1(cuuid_atomheart_eclair_cmd) $::cinstance($::de1(cuuid_atomheart_eclair_cmd)) $tare] 0
	# The tare is not yet confirmed to us, we can therefore assume it worked out
}

proc atomheart_eclair_timer_reset {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomheart_eclair"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_atomheart_eclair))] == ""} {
		error "atomheart_eclair Scale not connected, cannot send timer cmd"
		return
	}
	set timer_reset [binary decode hex "520101"]

	userdata_append "SCALE: atomheart_eclair timer_reset" [list ble write $::de1(scale_device_handle) $::de1(suuid_atomheart_eclair) $::sinstance($::de1(suuid_atomheart_eclair)) $::de1(cuuid_atomheart_eclair_cmd) $::cinstance($::de1(cuuid_atomheart_eclair_cmd)) $timer_reset] 0

}
proc atomheart_eclair_start_timer {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomheart_eclair"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_atomheart_eclair))] == ""} {
		error "atomheart_eclair Scale not connected, cannot send timer cmd"
		return
	}

	set timer_start [binary decode hex "530101"]

	userdata_append "SCALE: atomheart_eclair timer_start" [list ble write $::de1(scale_device_handle) $::de1(suuid_atomheart_eclair) $::sinstance($::de1(suuid_atomheart_eclair)) $::de1(cuuid_atomheart_eclair_cmd) $::cinstance($::de1(cuuid_atomheart_eclair_cmd)) $timer_start] 0

}
proc atomheart_eclair_stop_timer {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "atomheart_eclair"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_atomheart_eclair))] == ""} {
		error "atomheart_eclair Scale not connected, cannot send timer cmd"
		return
	}

	set timer_stop [binary decode hex "450101"]

	userdata_append "SCALE: atomheart_eclair timer_stop" [list ble write $::de1(scale_device_handle) $::de1(suuid_atomheart_eclair) $::sinstance($::de1(suuid_atomheart_eclair)) $::de1(cuuid_atomheart_eclair_cmd) $::cinstance($::de1(cuuid_atomheart_eclair_cmd)) $timer_stop] 0

}

proc atomheart_eclair_validate_xor {value} {
    # Convert the value (byte array) to a list of bytes
    binary scan $value c* byte_list
    # Extract payload (excluding header and XOR byte)
    set payload [lrange $byte_list 1 end-1]
    # Get XOR validation byte (the last byte)
    set xor_validation [lindex $byte_list end]

    # Calculate XOR of the payload
    set xor_result 0
    foreach byte $payload {
        set xor_result [expr {$xor_result ^ $byte}]
    }

    # Return whether XOR matches
    return [expr {$xor_result == $xor_validation}]
}

proc atomheart_eclair_parse_response { value } {
    if {[string bytelength $value] >= 9} {
        # Extract the data fields from the value
        binary scan $value ciIc h1 weight_value timer_value xor_byte

        # Ensure the header is 'W' (0x57)
        if {[format "%c" $h1] == "W"} {
            # Validate XOR
            if {[atomheart_eclair_validate_xor $value]} {
                # Convert weight from milligrams (int32_t) to grams (with sign)
                set weight [expr {$weight_value / 1000.0}]

                # Round the weight to two decimal places
                set rounded_weight [format "%.2f" $weight]

                # Process the weight update
                ::device::scale::process_weight_update $rounded_weight
            } else {
                error "Invalid XOR checksum get from atomheart_eclair scale"
            }
        }
    }
}


#### Hiroia Jimmy
proc hiroia_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "hiroiajimmy"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_hiroiajimmy))] == ""} {
		error "Hiroia Jimmy Scale not connected, cannot enable weight notifications"
		return
	}

	userdata_append "SCALE: enable hiroiajimmy scale weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_hiroiajimmy) $::sinstance($::de1(suuid_hiroiajimmy)) $::de1(cuuid_hiroiajimmy_status) $::cinstance($::de1(cuuid_hiroiajimmy_status))] 1
}

proc hiroia_tare {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "hiroiajimmy"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_hiroiajimmy))] == ""} {
		error "Hiroia Jimmy Scale not connected, cannot send tare cmd"
		return
	}

	set tare [binary decode hex "0700"]

	userdata_append "SCALE: hiroiajimmy tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_hiroiajimmy) $::sinstance($::de1(suuid_hiroiajimmy)) $::de1(cuuid_hiroiajimmy_cmd) $::cinstance($::de1(cuuid_hiroiajimmy_cmd)) $tare] 0
	# The tare is not yet confirmed to us, we can therefore assume it worked out
}

proc hiroia_parse_response { value } {
	if {[string bytelength $value] >= 7} {
		append value [binary decode hex 00]
		binary scan $value cucucucui h1 h2 h3 h4 weight

		if {[info exists weight]} {
			if {$weight >= 8388608} {
				set weight [expr (0xFFFFFF - $weight) * -1]
			}
			::device::scale::process_weight_update [expr $weight / 10.0] ;# $event_time
		} else {
			error "weight non exist"
		}
	}
}

#### Eureka Precisa / Krell CFS-9002 / LSJ-001
proc eureka_precisa_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "eureka_precisa"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_eureka_precisa))] == ""} {
		error "Eureka Precisa Scale not connected, cannot enable weight notifications"
		return
	}

	userdata_append "SCALE: enable eureka precisa scale weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_eureka_precisa) $::sinstance($::de1(suuid_eureka_precisa)) $::de1(cuuid_eureka_precisa_status) $::cinstance($::de1(cuuid_eureka_precisa_status))] 1
}

proc eureka_precisa_cmd {payload name} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "eureka_precisa"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_eureka_precisa))] == ""} {
		error "Eureka Precisa Scale not connected, cannot send $name cmd"
		return
	}

	userdata_append "SCALE: eureka_precisa $name" [list ble write $::de1(scale_device_handle) $::de1(suuid_eureka_precisa) $::sinstance($::de1(suuid_eureka_precisa)) $::de1(cuuid_eureka_precisa_cmd) $::cinstance($::de1(cuuid_eureka_precisa_cmd)) $payload] 0
	# The tare is not yet confirmed to us, we can therefore assume it worked out
}

proc eureka_precisa_tare {} {

	set tare [binary decode hex "AA023131"]

	eureka_precisa_cmd $tare "tare"

}

proc eureka_precisa_turn_off {} {

	set payload [binary decode hex "AA023232"]

	eureka_precisa_cmd $payload "turn scale off"
}

proc eureka_precisa_start_timer {} {
	set payload [binary decode hex "AA023333"]

	eureka_precisa_cmd $payload "start timer"
}

proc eureka_precisa_stop_timer {} {
	set payload [binary decode hex "AA023434"]

	eureka_precisa_cmd $payload "stop timer"
}

proc eureka_precisa_reset_timer {} {
	# also stops
	set payload [binary decode hex "AA023535"]

	eureka_precisa_cmd $payload "reset timer"
}

proc eureka_precisa_beep_twice {} {
	set payload [binary decode hex "AA023737"]

	eureka_precisa_cmd $payload "beep twice"
}

proc eureka_precisa_set_unit {} {
	# also stops
	set grams [binary decode hex "AA033600"]
	set oz [binary decode hex "AA033601"]
	set ml [binary decode hex "AA033602"]

	eureka_precisa_cmd $grams "set unit"
}

proc eureka_precisa_parse_response { value } {
	if {[string bytelength $value] >= 9} {
		binary scan $value "cucucu cu su cu su" h1 h2 h3 timer_running timer sign weight
		# AA (<- header) 09 (<- type) 14 (<-notification type)
		if {[info exists weight] && $h1 == 170 && $h2 == 9 && $h3 == 65 } {
			if {$sign == 1} {
				set weight [expr $weight * -1]
			}
			::device::scale::process_weight_update [expr $weight / 10.0] ;# $event_time
		}
	}
}


#### Solo Barista  LSJ-001
proc solo_barista_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "solo_barista"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_solo_barista))] == ""} {
		error "Solo Barista Scale not connected, cannot enable weight notifications"
		return
	}

	userdata_append "SCALE: enable solo barista scale weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_solo_barista) $::sinstance($::de1(suuid_solo_barista)) $::de1(cuuid_solo_barista_status) $::cinstance($::de1(cuuid_solo_barista_status))] 1
}

proc solo_barista_cmd {payload name} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "solo_barista"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_solo_barista))] == ""} {
		error "Solo Barista Scale not connected, cannot send $name cmd"
		return
	}

	userdata_append "SCALE: solo_barista $name" [list ble write $::de1(scale_device_handle) $::de1(suuid_solo_barista) $::sinstance($::de1(suuid_solo_barista)) $::de1(cuuid_solo_barista_cmd) $::cinstance($::de1(cuuid_solo_barista_cmd)) $payload] 0
	# The tare is not yet confirmed to us, we can therefore assume it worked out
}

proc solo_barista_tare {} {

	set tare [binary decode hex "AA023131"]

	solo_barista_cmd $tare "tare"

}

proc solo_barista_turn_off {} {

	set payload [binary decode hex "AA023232"]

	solo_barista_cmd $payload "turn scale off"
}

proc solo_barista_start_timer {} {
	set payload [binary decode hex "AA023333"]

	solo_barista_cmd $payload "start timer"
}

proc solo_barista_stop_timer {} {
	set payload [binary decode hex "AA023434"]

	solo_barista_cmd $payload "stop timer"
}

proc solo_barista_reset_timer {} {
	# also stops
	set payload [binary decode hex "AA023535"]

	solo_barista_cmd $payload "reset timer"
}

proc solo_barista_beep_twice {} {
	set payload [binary decode hex "AA023737"]

	solo_barista_cmd $payload "beep twice"
}

proc solo_barista_set_unit {} {
	# also stops
	set grams [binary decode hex "AA033600"]
	set oz [binary decode hex "AA033601"]
	set ml [binary decode hex "AA033602"]

	solo_barista_cmd $grams "set unit"
}

proc solo_barista_parse_response { value } {
	if {[string bytelength $value] >= 9} {
		binary scan $value "cucucu cu su cu su" h1 h2 h3 timer_running timer sign weight
		# AA (<- header) 09 (<- type) 14 (<-notification type)
		if {[info exists weight] && $h1 == 170 && $h2 == 9 && $h3 == 65 } {
			if {$sign == 1} {
				set weight [expr $weight * -1]
			}
			::device::scale::process_weight_update [expr $weight / 10.0] ;# $event_time
		}
	}
}


#### Acaia
set ::ACAIA_METADATA_LEN 5

set ::acaia_command_buffer ""
set ::acaia_msg_start 0
set ::acaia_msg_end 0

set ::ble_write_type_no_response 1
set ::ble_write_type_default 2

set ::acaia_recieving_notifications 0

proc acaia_encode {msgType payload} {

	set HEADER1 [binary decode hex "EF"];
	set HEADER2 [binary decode hex "DD"];
	set TYPE [binary decode hex $msgType];

	# TODO calculate checksum instead of hardcofig it
	set data "$HEADER1${HEADER2}${TYPE}[binary decode hex $payload]"
	return $data
}

proc acaia_tare {suuid cuuid write_type} {

	if {[ifexists ::sinstance($suuid)] == "" || $::de1(scale_device_handle) == 0} {
		::bt::msg -DEBUG "Acaia Scale not connected, cannot send tare cmd"
		return
	}

	set sinstance $::sinstance($suuid)
	set cinstance $::cinstance($cuuid)

	set tare [acaia_encode 04  0000000000000000000000000000000000]

	userdata_append "SCALE: send acaia tare" [list ble write $::de1(scale_device_handle) $suuid $sinstance $cuuid $cinstance $write_type $tare] 1

	# The tare is not yet confirmed to us, we can therefore assume it worked out
}

proc decentscale_send_heartbeat {} {


	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "decentscale"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_decentscale))] == ""} {
		::bt::msg -DEBUG "decent scale not connected, cannot send heartbeat"
		return
	}

	set heartbeat [decent_scale_make_command 0A 03 FF FF ]
	#[decent_scale_make_command 0B 03 00]

	::bt::msg -DEBUG "decent scale heartbeat: '[::logging::format_asc_bin $heartbeat]'"
	userdata_append "SCALE: decentscale : send heartbeat" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $heartbeat] 0


	set do_lcd_toggle 0
	if {$do_lcd_toggle == 1} {
		set lcd_bright [decent_scale_make_command 0A 03 00]
		set lcd_dim [decent_scale_make_command 0A 03 01]

		if {[info exists ::decentscale_lcd_brightness_toggle] == 1} {
			userdata_append "SCALE: decentscale : send lcd dim" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $lcd_dim] 0
			unset ::decentscale_lcd_brightness_toggle
		} else {
			userdata_append "SCALE: decentscale : send lcd bright" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $lcd_bright] 0
			set ::decentscale_lcd_brightness_toggle 1
		}
	}


	####
	# check to make sure there are no other heartbeat commands running
	if {[info exists ::decentscale_send_heartbeat_id] == 1} {
		after cancel $::decentscale_send_heartbeat_id
		unset ::decentscale_send_heartbeat_id
	}

	# schedule the next heartbeat
	set ::decentscale_send_heartbeat_id [after 1000 decentscale_send_heartbeat]
}


proc acaia_send_heartbeat {suuid cuuid write_type} {

	if {[ifexists ::sinstance($suuid)] == "" || $::de1(scale_device_handle) == 0} {
		::bt::msg -DEBUG "Acaia Scale not connected ($suuid), cannot send app heartbeat"
		return
	}
	set heartbeat [acaia_encode 00 02000200]

	set sinstance $::sinstance($suuid)
	set cinstance $::cinstance($cuuid)

	userdata_append "SCALE: send acaia heartbeat" [list ble write $::de1(scale_device_handle) $suuid $sinstance $cuuid $cinstance $write_type $heartbeat] 1

	if { $::settings(force_acaia_heartbeat) == 1 } {
		after 1000 [list acaia_send_config $suuid $cuuid $write_type]
		after 2000 [list acaia_send_heartbeat $suuid $cuuid $write_type]
	}
}

proc acaia_send_ident {suuid cuuid write_type} {

	if {[ifexists ::sinstance($suuid)] == "" || $::de1(scale_device_handle) == 0} {
		::bt::msg -DEBUG "Acaia Scale not connected, cannot send app ident"
		return
	}

	set ident [acaia_encode 0B 3031323334353637383930313233349A6D]
	set sinstance $::sinstance($suuid)
	set cinstance $::cinstance($cuuid)

	userdata_append "SCALE: send acaia ident" [list ble write $::de1(scale_device_handle) $suuid $sinstance $cuuid $cinstance $write_type $ident] 1

	if {$::acaia_recieving_notifications == 0} {
		after 400 [list acaia_send_ident $suuid $cuuid $write_type]
		after 1000 [list acaia_send_config $suuid $cuuid $write_type]
	} else {
		after 400 [list acaia_send_config $suuid $cuuid $write_type]
		after 1500 [list acaia_send_heartbeat $suuid $cuuid $write_type]
	}
}

proc acaia_send_config {suuid cuuid write_type} {

	if {[ifexists ::sinstance($suuid)] == "" || $::de1(scale_device_handle) == 0} {
		::bt::msg -DEBUG "Acaia Scale not connected, cannot send app config"
		return
	}

	set ident [acaia_encode 0C 0900010102020103041106]

	set sinstance $::sinstance($suuid)
	set cinstance $::cinstance($cuuid)

	userdata_append "SCALE: send acaia config" [list ble write $::de1(scale_device_handle) $suuid $sinstance $cuuid $cinstance $write_type $ident] 1
}


proc acaia_enable_weight_notifications {suuid cuuid} {

	if {[ifexists ::sinstance($suuid)] == "" || $::de1(scale_device_handle) == 0} {
		::bt::msg -DEBUG "Acaia Scale not connected, cannot enable weight notifications"
		return
	}

	set sinstance $::sinstance($suuid)
	set cinstance $::cinstance($cuuid)

	userdata_append "SCALE: enable acaia scale weight notifications" [list ble enable $::de1(scale_device_handle) $suuid $sinstance $cuuid $cinstance] 1
}

proc acaia_msg_at_minimum {} {
	# Acaia scale minimum message length = 6
	return [expr {([llength $::acaia_command_buffer] - $::acaia_msg_start) >= 6}]
}

proc acaia_msg_ready {} {
	return [expr {$::acaia_msg_end <= [llength $::acaia_command_buffer]}]
}

proc acaia_scan_buffer_for_msg {h1 h2 msg_t len event_t} {
	upvar 1 $h1 header1
	upvar 1 $h2 header2
	upvar 1 $msg_t msg_type
	upvar 1 $len length
	upvar 1 $event_t event_type

	set has_metadata 0
	# HEADER1 = 0xEF = 239; HEADER2 = 0xDD = 221
	set HEADER1 239
	set HEADER2 221
	for {set i $::acaia_msg_start} {$i < [expr {[llength $::acaia_command_buffer] - 1}]} {incr i} {
		set header1 [lindex $::acaia_command_buffer $i]
		set header2 [lindex $::acaia_command_buffer [expr {$i + 1}]]
		if {($header1 == $HEADER1) && ($header2 == $HEADER2)} {
			set ::acaia_msg_start $i
			# since msg_start is set, recheck if there is still a valid msg in the buffer before continuing
			if {![acaia_msg_at_minimum]} {
				# valid msg - need more data before parsing
				set has_metadata 1
				break
			}
			# at the minimum message length - grab metadata
			set msg_type [lindex $::acaia_command_buffer [expr {$i + 2}]]
			set length [lindex $::acaia_command_buffer [expr {$i + 3}]]
			set event_type [lindex $::acaia_command_buffer [expr {$i + 4}]]
			set ::acaia_msg_end [expr {$i + $::ACAIA_METADATA_LEN + $length}]

			# the scales will start sending info messages if we dont identify
			if {$msg_type != 7} {
				set ::acaia_recieving_notifications 1
			}

			# msg -DEBUG "MSG_TYPE $msg_type LEN $length EVENT_TYPE $event_type"
			# NOTE: while length threshold is arbitrary, could cause reporting issues the higher the threshold
			if {$msg_type != 12 || ($event_type != 5 && $event_type != 11) || $length > 64} {
				# NOTE: This is the simplified version of the equation to skip an entire msg in the buffer
				# length already incorporates 2 bytes of the metadata length, but the checksum is also 2 bytes, so it negates
				# subtracting 1 due to index starting at 0
				set i [expr {$i + $::ACAIA_METADATA_LEN + $length - 1}]
				# not the messages we want - continue forward searching and skip the entire message
				continue
			}
			# success - found metadata
			set has_metadata 1
			break
		}
	}
	return $has_metadata
}

proc acaia_parse_response {value} {
	binary scan $value cu* bytes
	set ::acaia_command_buffer [concat $::acaia_command_buffer $bytes]
	set at_minimum [acaia_msg_at_minimum]
	if {!$at_minimum} {
		# buffer is not at the minimum length - immediately return
		return
	}
	set has_metadata [acaia_scan_buffer_for_msg h1 h2 msg_t len event_t]
	# scanning narrows the buffer, determine if we're still at the minimum msg length
	set at_minimum [acaia_msg_at_minimum]
	set is_ready [acaia_msg_ready]
	if {$has_metadata && (!$at_minimum || !$is_ready)} {
		# found a msg, but we don't have enough data to parse - circle back
		return
	} elseif {$has_metadata && $at_minimum && $is_ready} {
		# msg is ready - decode weight
		set payload_offset [acaia_find_payload $event_t]
		if {$payload_offset > 0} {
			acaia_decode_weight $payload_offset
		}
	}
	# clear the buffer - completed parsing or buffer didn't have any metadata
	set ::acaia_command_buffer ""
	set ::acaia_msg_start 0
	set ::acaia_msg_end 0
}

proc acaia_find_payload {event_t} {
	set payload_offset -1
	if {$event_t == 5} {
		set payload_offset [expr {$::acaia_msg_start + $::ACAIA_METADATA_LEN}]
	} elseif {$event_t == 11} {
		set payload_offset [expr {$::acaia_msg_start + $::ACAIA_METADATA_LEN + 3}]
	} else {
		# should never hit this
		msg -NOTICE "UNSUPPORTED ACAIA EVENT TYPE: $::acaia_command_buffer... Skipping"
	}
	return $payload_offset
}

proc acaia_decode_weight {payload_offset} {
	set value 0
	catch {
		# wrap everything in a catch in case bad data is sent by Acaia
		set weight_payload [lrange $::acaia_command_buffer $payload_offset end]
		set value [expr {(([lindex $weight_payload 2] & 0xFF) << 16) + (([lindex $weight_payload 1] & 0xFF) << 8) + ([lindex $weight_payload 0] & 0xFF)}]
		set unit [expr {[lindex $weight_payload 4] & 0xFF}];
		set calculated_weight [expr { $value / pow(10.0, $unit)}]
		set is_negative [expr {[lindex $weight_payload 5] > 1.0}]
		if {$is_negative} {
			set calculated_weight [expr {$calculated_weight * -1.0}]
		}
	#msg -ERROR "WEIGHT $calculated_weight \
		 UNIT $unit IS_NEG $is_negative BUFFER $::acaia_command_buffer VALUE $value"
		set sensorweight $calculated_weight
		::device::scale::process_weight_update $sensorweight ;# $event_time
	}
}

#### Decent Scale


# cmdtype is either 0x0A for LED (cmddata 00=off, 01=on), or 0x0F for tare (cmdata = incremented char counter for each TARE use)
proc decent_scale_calc_xor {cmdtype cmdddata} {
	set xor [format %02X [expr {0x03 ^ $cmdtype ^ $cmdddata ^ 0x00 ^ 0x00 ^ 0x00}]]
	::bt::msg -DEBUG "decent_scale_calc_xor for '$cmdtype' '$cmdddata' is '$xor'"
	return $xor
}

proc decent_scale_calc_xor4 {cmdtype cmdddata1 cmdddata2} {
	set xor [format %02X [expr {0x03 ^ $cmdtype ^ $cmdddata1 ^ $cmdddata2 ^ 0x00 ^ 0x00}]]
	::bt::msg -DEBUG "decent_scale_calc_xor4 for '$cmdtype' '$cmdddata1' '$cmdddata2' is '$xor'"
	return $xor
}

proc decent_scale_calc_xor8 {cmdtype cmdddata1 cmdddata2 cmdddata3} {
	set xor [format %02X [expr {0x03 ^ $cmdtype ^ $cmdddata1 ^ $cmdddata2 ^ $cmdddata3 ^ 0x00}]]
	::bt::msg -DEBUG "decent_scale_calc_xor4 for '$cmdtype' '$cmdddata1' '$cmdddata2' '$cmdddata3' is '$xor'"
	return $xor
}

proc decent_scale_calc_xor16 {cmdtype cmdddata1 cmdddata2 cmdddata3 cmdddata4} {
	set xor [format %02X [expr {0x03 ^ $cmdtype ^ $cmdddata1 ^ $cmdddata2 ^ $cmdddata3 ^ $cmdddata4}]]
	::bt::msg -DEBUG "decent_scale_calc_xor4 for '$cmdtype' '$cmdddata1' '$cmdddata2' '$cmdddata3' '$cmdddata4' is '$xor'"
	return $xor
}

proc decent_scale_make_command {cmdtype cmdddata {cmddata2 {}} {cmddata3 {}} {cmddata4 {}} } {
	::bt::msg -DEBUG "decent_scale_make_command $cmdtype $cmdddata $cmddata2 $cmddata3 $cmddata4"
	if {$cmddata2 == ""} {
		# 1 command
		::bt::msg -DEBUG "1 part decent scale command"
		set hex [subst {03${cmdtype}${cmdddata}000000[decent_scale_calc_xor "0x$cmdtype" "0x$cmdddata"]}]
		#set hex2 [subst {03${cmdtype}${cmdddata}000000[decent_scale_calc_xor4 "0x$cmdtype" "0x$cmdddata" "0x00"]}]
	} elseif {$cmddata3 == ""} {
		# 2 commands
		::bt::msg -DEBUG "2 part decent scale command"
		set hex [subst {03${cmdtype}${cmdddata}${cmddata2}0000[decent_scale_calc_xor4 "0x$cmdtype" "0x$cmdddata" "0x$cmddata2"]}]
	} elseif {$cmddata4 == ""} {
		::bt::msg -DEBUG "3 part decent scale command"
		set hex [subst {03${cmdtype}${cmdddata}${cmddata2}${cmddata3}00[decent_scale_calc_xor8 "0x$cmdtype" "0x$cmdddata" "0x$cmddata2" "0x$cmddata3"]}]
	} else {
		# 4 commands
		::bt::msg -DEBUG "4 part decent scale command"
		set hex [subst {03${cmdtype}${cmdddata}${cmddata2}${cmddata3}${cmddata4}[decent_scale_calc_xor16 "0x$cmdtype" "0x$cmdddata" "0x$cmddata2" "0x$cmddata3" "0x$cmddata4"]}]
	}
	::bt::msg -DEBUG "hex is '$hex' for '$cmdtype' '$cmdddata' '$cmddata2' '$cmddata3' '$cmddata4'"
	return [binary decode hex $hex]
}

proc tare_counter_incr {} {

	# testing that tare counter can in fact be any not-recently-used integer
	#set ::decent_scale_tare_counter [expr {int(rand() * 255)}]
	#msg "tare counter is $::decent_scale_tare_counter"

	if {[info exists ::decent_scale_tare_counter] != 1} {
		set ::decent_scale_tare_counter 253
	} elseif {$::decent_scale_tare_counter >= 255} {
		set ::decent_scale_tare_counter 0
	} else {
		incr ::decent_scale_tare_counter
	}
}

proc decent_scale_tare_cmd {} {
	tare_counter_incr
	#set cmd [decent_scale_make_command "0F" [format %02X $::decent_scale_tare_counter]]
	set cmd [decent_scale_make_command 0F [format %02X $::decent_scale_tare_counter] 00 00 01]
	return $cmd
}

proc decentscale_enable_notifications {{guard ""} {onAck ""}} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "decentscale"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_decentscale))] == ""} {
		::bt::msg -DEBUG "decent scale not connected, cannot enable weight notifications"
		return
	}

	userdata_append "SCALE: enable decent scale weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_read) $::cinstance($::de1(cuuid_decentscale_read))] 1 $guard $onAck
}

proc decentscale_start_notifications {} {
	set ::de1(decentscale_notification_handle) 0
	unset -nocomplain ::de1(decentscale_pending_display)
	decentscale_enable_lcd 1
	decentscale_enable_notifications
}

proc decentscale_write_display {description packet {retry 0}} {
	set handle $::de1(scale_device_handle)
	if {$::android} {
		after cancel [ifexists ::de1(decentscale_display_retry)]
		if {[ifexists ::de1(decentscale_notification_handle) 0] ne $handle} {
			set ::de1(decentscale_pending_display) [list $description $packet $retry]
			return
		}
	}
	userdata_append $description [list ble write $handle $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $packet] 0
	if {$retry} {
		set ::de1(decentscale_display_retry) [after 300 [list decentscale_retry_display $handle $description $packet]]
	}
}

proc decentscale_retry_display {handle description packet} {
	if {$handle eq $::de1(scale_device_handle) && $::settings(scale_type) eq "decentscale"} {
		decentscale_write_display $description $packet
	}
}

proc decentscale_confirm_notifications {handle value} {
	if {$::settings(scale_type) ne "decentscale" || $handle eq "0" || $handle ne $::de1(scale_device_handle)
		|| [ifexists ::de1(decentscale_notification_handle) 0] eq $handle
		|| ($value ne "" && [binary encode hex $value] ne "0100")} {
		return
	}
	set ::de1(decentscale_notification_handle) $handle
	if {[info exists ::de1(decentscale_pending_display)]} {
		set pending $::de1(decentscale_pending_display)
		unset ::de1(decentscale_pending_display)
		decentscale_write_display {*}$pending
	}
}

proc decentscale_enable_lcd {{retry 0}} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "decentscale"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_decentscale))] == ""} {
		::bt::msg -DEBUG "decent scale not connected, cannot enable LCD"
		return
	}


	# the 6th byte being 1 means "require heartbeat", with byte6=00 meaning "disable heartbeat", and this is so that older apps that don't know about the heartbeat, continue to work
	if {$::settings(enable_fluid_ounces) != 1} {
		# grams on display
		set screenon [decent_scale_make_command 0A 01 01 00 01]
	} else {
		# ounces on display
		set screenon [decent_scale_make_command 0A 01 01 01 01]
	}
	::bt::msg -DEBUG "decent scale screen on: '[::logging::format_asc_bin $screenon]'"
	decentscale_write_display "SCALE: decentscale : enable LCD" $screenon $retry
}

proc decentscale_disable_lcd { {potentiallypoweroff 1} } {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "decentscale"} {
		return
	}

	set screenoff [decent_scale_make_command 0A 00 00]
	set poweroff [decent_scale_make_command 0A 02]

	if {[ifexists ::sinstance($::de1(suuid_decentscale))] == ""} {
		::bt::msg -DEBUG "decentscale not connected, cannot disable LCD"
		return
	}

	if {$::settings(keep_scale_on) == 1 || $potentiallypoweroff != 1} {
		decentscale_write_display "SCALE: decentscale : disable LCD" $screenoff
	} else {
		after cancel [ifexists ::de1(decentscale_display_retry)]
		unset -nocomplain ::de1(decentscale_pending_display)
		userdata_append "SCALE: decentscale : power off" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $poweroff] 0
	}

}

proc scale_disconnect_now {} {
		set ::de1(bluetooth_scale_connection_attempts_tried) $::de1(scale_max_connection_retry_attempts)
		scale_disconnect_handler $::de1(scale_device_handle)

}

proc decentscale_timer_start {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "decentscale"} {
		::bt::msg -DEBUG "decentscale_timer_start - no scale_device_handle"
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_decentscale))] == ""} {
		::bt::msg -DEBUG "decentscale not connected, cannot start timer"
		return
	}

	set ::de1(decentscale_timer_on) 1
	::bt::msg -DEBUG "decentscale_timer_start"
	set timeron [decent_scale_make_command 0B 03 00]
	::bt::msg -DEBUG "decent scale timer on: '[::logging::format_asc_bin $timeron]'"
	userdata_append "SCALE: decentscale : timer on" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $timeron] 0

	# decent scale v1.0 occasionally drops commands, which is being fixed in decent scale v1.1.
	# So for now we send the same command twice.
	# In the future we'll check for the decent scale firmare version
	# and only send the command twice if needed for the older decent scale firmware.
	userdata_append "SCALE: decentscale : timer on" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $timeron] 0

}

proc decentscale_timer_stop {} {


	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "decentscale"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_decentscale))] == ""} {
		::bt::msg -DEBUG "decentscale not connected, cannot stop timer"
		return
	}

	::bt::msg -DEBUG "decentscale_timer_stop"

	set ::de1(decentscale_timer_on) 0
	set timeroff [decent_scale_make_command 0B 00 00]
	::bt::msg -DEBUG "decent scale timer stop: '[::logging::format_asc_bin $timeroff]'"
	userdata_append "SCALE: decentscale : timer off" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $timeroff] 0


	# decent scale v1.0 occasionally drops commands, which is being fixed in decent scale v1.1.
	# So for now we send the same command twice.
	# In the future we'll check for the decent scale firmare version
	# and only send the command twice if needed for the older decent scale firmware.
	userdata_append "SCALE: decentscale : timer off" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $timeroff] 0

}

proc decentscale_timer_reset {} {

	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "decentscale"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_decentscale))] == ""} {
		::bt::msg -DEBUG "decentscale not connected, cannot RESET timer"
		return
	}


	set timeroff [decent_scale_make_command 0B 02 00]

	::bt::msg -DEBUG "decent scale timer reset: '[::logging::format_asc_bin $timeroff]'"
	userdata_append "SCALE: decentscale : timer reset" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $timeroff] 0


	# decent scale v1.0 occasionally drops commands, which is being fixed in decent scale v1.1.
	# So for now we send the same command twice.
	# In the future we'll check for the decent scale firmare version
	# and only send the command twice if needed for the older decent scale firmware.
	userdata_append "SCALE: decentscale : timer reset" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $timeroff] 0
}

proc decentscale_tare {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "decentscale"} {
		return
	}
	set tare [binary decode hex "10"]

	# if this was a scheduled tare, indicate that the tare has completed
	unset -nocomplain ::scheduled_scale_tare_id

	if {[ifexists ::sinstance($::de1(suuid_decentscale))] == ""} {
		::bt::msg -DEBUG "decent scale not connected, cannot tare"
		return
	}

	set tare [decent_scale_tare_cmd]

	userdata_append "SCALE: decentscale : tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $tare] 0


	# decent scale v1.0 occasionally drops commands, which is being fixed in decent scale v1.1.
	# So for now we send the same command twice.
	# In the future we'll check for the decent scale firmare version
	# and only send the command twice if needed for the older decent scale firmware.
	userdata_append "SCALE: decentscale : tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_decentscale) $::sinstance($::de1(suuid_decentscale)) $::de1(cuuid_decentscale_write) $::cinstance($::de1(cuuid_decentscale_write)) $tare] 0

}

#### Smartchef Scale
proc smartchef_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "smartchef"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_smartchef))] == ""} {
		::bt::msg -DEBUG "smartchef scale not connected, cannot enable weight notifications"
		return
	}

	userdata_append "SCALE: enable smartchef scale weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_smartchef) $::sinstance($::de1(suuid_smartchef)) $::de1(cuuid_smartchef_status) $::cinstance($::de1(cuuid_smartchef_status))] 0
}

proc smartchef_tare {} {
	#software based taring is not supported by the scale
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "smartchef"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_smartchef))] == ""} {
		error "Smartchef Scale not connected, cannot send tare cmd"
		return
	}
	popup [translate_toast "Press tare button on scale"]
	# set tare [binary decode hex ""]

	# userdata_append "SCALE: smartchef tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_smartchef) $::sinstance($::de1(suuid_smartchef)) $::de1(cuuid_smartchef_cmd) $::cinstance($::de1(cuuid_smartchef_cmd)) $tare] 0
}

proc smartchef_parse_response { value } {
	binary scan $value cu* binary
	set weight [expr {([lindex $binary 5] << 8) + [lindex $binary 6]}]
	if {[lindex $binary 3] > 10} {
		set weight [expr $weight * -1]
	}
	::device::scale::process_weight_update [expr $weight / 10.0] ;
}

#### MAVO Lumicurve / CK850, third-party BLE v1.0 (basic mode only)
namespace eval ::lumicurve {
	variable advertisements {}
	variable blocked {}
	variable minimum {CK850 053.24 CK850_EN 011.09 CK850_JP 012.10}
	variable asleep 0
	variable wake_check ""
	variable handle 0
	variable target ""
	variable generation 0
	variable timer ""
	variable ack_timer ""
	variable operation 0
	variable pending {}
	variable deferred {}
	variable last_sample 0
	variable ready 0
	variable phase idle
	variable attributes {}
	variable model ""
	# Scan backoff while the selected scale is absent (e.g. switched off).
	variable scan_hold 0
	variable scan_rest 0
	variable scan_rest_until 0
	variable scan_rest_timer ""

	proc selected {} {
		expr {[ifexists ::settings(scale_type)] eq "lumicurve" &&
			[ifexists ::settings(scale_bluetooth_address)] ne ""}
	}

	# Only an observed DE1 sleep transition pauses recovery. The initial
	# machine state at app startup can also be Sleep, before the first packet.
	proc paused {} {
		variable asleep
		expr {$asleep && ![ifexists ::settings(keep_scale_on) 0]}
	}

	proc machine_state {event} {
		variable asleep
		variable wake_check
		variable advertisements
		variable generation
		variable handle
		set previous $asleep
		set asleep [expr {[dict get $event this_state] in {GoingToSleep Sleep}}]
		if {$previous == $asleep} { return }
		after cancel $wake_check
		set wake_check ""
		if {![selected]} { return }
		set advertisements {}
		scan_backoff_reset
		if {$asleep} {
			if {[paused] && [current $handle] && $::de1(scale_device_handle) == 0} {
				release "sleep during connection"
			}
			return
		}
		# An incomplete discovery can be transient. Allow one fresh discovery
		# on wake; a known unsupported scale stays blocked.
		variable blocked
		set address [string toupper $::settings(scale_bluetooth_address)]
		if {[dict exists $blocked $address] && [dict get $blocked $address] eq "incomplete"} {
			dict unset blocked $address
		}
		# DE1 handles wake-up. An idle callback may still arrive just after
		# that attempt. Recheck once without stopping a shared scan.
		if {[waiting] && $handle == 0} {
			set wake_check [after 1500 [list ::lumicurve::check_wake $generation $::settings(scale_bluetooth_address)]]
		}
	}

	proc check_wake {expected address} {
		variable generation
		if {$generation != $expected || $::scanning == 1 || ![waiting] ||
			$::de1(device_handle) == 0 || $::currently_connecting_scale_handle != 0 ||
			$::settings(scale_bluetooth_address) ne $address || !$::has_bluetooth ||
			[llength [android_scan_permission_missing]]} { return }
		ensure_scan
	}

	proc waiting {} {
		variable blocked
		expr {[selected] && ![paused] && $::de1(scale_device_handle) == 0 &&
			![dict exists $blocked [string toupper $::settings(scale_bluetooth_address)]] &&
			![is_bengle_model] && [ifexists ::de1(in_fw_update_mode)] != 1}
	}

	proc ensure_scan {} {
		variable scan_rest_until
		if {[waiting] && $::scanning != 1 && [clock milliseconds] >= $scan_rest_until} { scanning_restart }
	}

	# Called by stop_scanner while the DE1 is connected. Keep the scan running
	# for up to 60 s while waiting for the scale, then pause it for 30 s,
	# doubling up to 5 min, so a switched-off scale doesn't scan forever.
	proc hold_scan {} {
		variable scan_hold
		variable scan_rest
		variable scan_rest_until
		variable scan_rest_timer
		if {![waiting]} {
			set scan_hold 0
			return 0
		}
		set now [clock milliseconds]
		if {$now < $scan_rest_until} { return 0 }
		if {$scan_hold == 0} { set scan_hold $now }
		if {$now - $scan_hold < 60000} { return 1 }
		set scan_hold 0
		set scan_rest [expr {$scan_rest == 0 ? 30000 : min(2 * $scan_rest, 300000)}]
		set scan_rest_until [expr {$now + $scan_rest}]
		after cancel $scan_rest_timer
		set scan_rest_timer [after $scan_rest ::lumicurve::ensure_scan]
		::bt::msg -NOTICE "Lumicurve not seen in basic mode, pausing its scan for [expr {$scan_rest / 1000}] s"
		return 0
	}

	proc scan_backoff_reset {} {
		variable scan_hold
		variable scan_rest
		variable scan_rest_until
		variable scan_rest_timer
		if {$scan_rest_timer ne ""} { after cancel $scan_rest_timer }
		set scan_rest_timer ""
		set scan_hold 0
		set scan_rest 0
		set scan_rest_until 0
	}

	# iOS (iWish) scans report a peripheral UUID, not the MAC address.
	proc is_mac {address} {
		regexp {^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$} $address
	}

	# On iOS the name can't be checked against the address here; advertised_mode
	# checks it against the MAC inside the advertisement instead.
	proc name_matches {name address} {
		expr {[regexp {^LC-[0-9A-Fa-f]{4}$} $name] && (![is_mac $address] ||
			[string equal -nocase [string range $name 3 end] [string range [string map {: {}} $address] end-3 end]])}
	}

	# Raw AD, including Length and Type. The first two bytes of the 20-byte
	# manufacturer payload are battery and MAC[0], NOT a fixed company ID.
	proc advertised_mode {record address {name ""}} {
		binary scan $record cu* bytes
		set size [llength $bytes]
		set mode -1
		for {set pos 0} {$pos < $size} {incr pos [expr {$length + 1}]} {
			set length [lindex $bytes $pos]
			if {$length == 0} { break }
			if {$pos + $length >= $size} { return -1 }
			if {[lindex $bytes [expr {$pos + 1}]] != 0xFF} { continue }
			if {$length != 21 || $mode != -1} { return -1 }
			set payload [lrange $bytes [expr {$pos + 2}] [expr {$pos + $length}]]
			set mac {}
			foreach byte [lrange $payload 1 6] { lappend mac [format %02X $byte] }
			if {[is_mac $address]} {
				if {![string equal -nocase [join $mac :] $address]} { return -1 }
			} elseif {![string equal -nocase [string range $name 3 end] [join [lrange $mac 4 5] ""]]} {
				return -1
			}
			if {[lindex $payload 0] > 100} { return -1 }
			set mode [expr {[lindex $payload 7] & 7}]
		}
		return $mode
	}

	proc observe {address data} {
		variable advertisements
		variable handle
		set address [string toupper $address]
		set mode -1
		if {[dict exists $data name] && [name_matches [dict get $data name] $address] &&
			[dict exists $data scandata]} {
			set mode [advertised_mode [dict get $data scandata] $address [dict get $data name]]
		}
		set now [clock milliseconds]
		set since $now
		set count 1
		if {$mode == 0 && [dict exists $advertisements $address]} {
			lassign [dict get $advertisements $address] previous seen started samples
			if {$previous == 0 && $now >= $seen && $now - $seen <= 1500} {
				set since $started
				set count [expr {$samples + 1}]
			}
		}
		dict set advertisements $address [list $mode $now $since $count]
		if {$mode == 0 && [selected] && [string equal -nocase $address $::settings(scale_bluetooth_address)]} {
			scan_backoff_reset
		}
		if {$handle != 0 && [selected] && [string equal -nocase $address $::settings(scale_bluetooth_address)] &&
			($mode > 0 || ($mode < 0 && $::de1(scale_device_handle) == 0))} {
			release "basic mode no longer advertised"
		}
	}

	proc may_connect {} {
		if {[paused]} { return 0 }
		variable advertisements
		variable blocked
		set address [string toupper $::settings(scale_bluetooth_address)]
		if {[dict exists $blocked $address] || ![dict exists $advertisements $address]} { return 0 }
		lassign [dict get $advertisements $address] mode seen since count
		set age [expr {[clock milliseconds] - $seen}]
		# Do not trust a single buffered, pre-switch advertisement.
		expr {$mode == 0 && $count >= 2 && $age >= 0 && $age <= 1500 &&
			$seen - $since >= 500 && ![llength [android_scan_permission_missing]]}
	}

	proc begin {new_handle} {
		variable target
		variable handle
		variable generation
		variable timer
		variable phase
		variable attributes
		set target [string toupper $::settings(scale_bluetooth_address)]
		set handle $new_handle
		set phase discovering
		set attributes {}
		incr generation
		after cancel $timer
		set timer [after 8000 [list ::lumicurve::timeout $generation "connection timed out"]]
	}

	proc current {source} {
		variable handle
		variable target
		expr {$handle != 0 && $source eq $handle && [selected] &&
			[string equal -nocase $target $::settings(scale_bluetooth_address)]}
	}

	proc timeout {expected reason} {
		variable generation
		if {$expected == $generation} { release $reason }
	}

	proc watchdog {expected} {
		variable generation
		variable last_sample
		variable timer
		if {$expected != $generation} { return }
		set age [expr {[clock milliseconds] - $last_sample}]
		if {$age < 0 || $age > 3000} {
			release "mode/weight notifications timed out"
		} else {
			set timer [after 1000 [list ::lumicurve::watchdog $generation]]
		}
	}

	# Only the exact outstanding operation owns the shared DE1 BLE queue.
	proc owns_queue {} {
		variable pending
		expr {$pending ne {} && $::de1(wrote) && [ifexists ::de1(previouscmd)] eq $pending}
	}

	proc response_timeout {id} {
		variable operation
		variable pending
		if {$id == $operation && $pending ne {}} { release "GATT response timed out" }
	}

	proc invalidate {} {
		variable ready
		variable deferred
		set ready 0
		set deferred {}
		remove_matching_ble_queue_entries {^SCALE: Lumicurve FFF1$}
	}

	proc reset {} {
		variable advertisements
		variable handle
		variable ready
		variable timer
		variable ack_timer
		variable generation
		variable phase
		variable attributes
		variable model
		variable pending
		variable deferred
		if {[current $handle]} {
			set ::device::scale::_tare_awaiting_zero False
			set ::device::scale::_tare_last_requested 0
		}
		set resume [owns_queue]
		set pending {}
		set deferred {}
		set handle 0
		set ready 0
		set phase idle
		set attributes {}
		set model ""
		set advertisements {}
		incr generation
		after cancel $timer
		after cancel $ack_timer
		set timer ""
		set ack_timer ""
		remove_matching_ble_queue_entries {^SCALE: Lumicurve }
		if {$resume} {
			set ::de1(wrote) 0
			after idle run_next_userdata_cmd
		}
		after 250 ::lumicurve::ensure_scan
	}

	proc on_disconnect {event_dict} {
		variable handle
		variable target
		if {![current $handle]} { return }
		if {[dict exists $event_dict address] && ![string equal -nocase [dict get $event_dict address] $target]} { return }
		reset
	}

	proc release {reason} {
		variable handle
		set old_handle $handle
		reset
		if {$old_handle != 0} {
			::bt::msg -NOTICE "Lumicurve released: $reason"
			scale_disconnect_handler $old_handle
		}
	}

	proc uuid_matches {actual short} {
		set actual [string toupper $actual]
		expr {$actual eq $short || $actual eq "0000${short}-0000-1000-8000-00805F9B34FB"}
	}

	# Keep service and characteristic instances local to this scale connection.
	# In particular the DE1 may also expose the Device Information service.
	proc discover {service si characteristic ci} {
		variable attributes
		variable phase
		if {$phase ne "discovering"} { return }
		foreach {parent short} {180A 2A24 180A 2A26 FFF0 FFF3 FFF0 FFF1} {
			if {[uuid_matches $service $parent] && [uuid_matches $characteristic $short]} {
				dict set attributes $short [list $service $si $characteristic $ci]
			}
		}
	}

	proc supported {model revision} {
		# The engineering scale is a separate test target. Legacy firmware can
		# have reserved zeroes. Limit this candidate to known 0xx lines plus the sample.
		if {$model eq "CK850" && $revision eq "306.23"} { return 1 }
		variable minimum
		if {![dict exists $minimum $model] || ![regexp {^0[0-9]{2}\.[0-9]{2}$} $revision]} { return 0 }
		# Fixed-width decimal text, including 08 and 09 (not Tcl octal).
		expr {[string compare $revision [dict get $minimum $model]] >= 0}
	}

	proc reject {reason {kind incompatible}} {
		variable target
		variable blocked
		# Never loop on an incomplete or incompatible discovery.
		dict set blocked $target $kind
		msg -NOTICE "Lumicurve: $reason ($kind)"
		release $reason
	}

	proc connected {} {
		variable phase
		variable attributes
		if {$phase ne "discovering"} { return }
		foreach short {2A24 2A26 FFF3 FFF1} {
			if {![dict exists $attributes $short]} {
				reject "missing required characteristic $short" incomplete
				return
			}
		}
		set phase 2A24
		enqueue 2A24
	}

	proc enable_notifications {} {
		variable phase
		if {$phase eq "stream"} { enqueue FFF3 }
	}

	proc can_control {} {
		variable phase
		variable handle
		variable ready
		variable last_sample
		set age [expr {[clock milliseconds] - $last_sample}]
		expr {$phase eq "stream" && $ready && [current $handle] &&
			$handle eq $::de1(scale_device_handle) && $age >= 0 && $age <= 1000 &&
			[ifexists ::de1(in_fw_update_mode)] != 1 && ![is_bengle_model]}
	}

	proc allowed {hex} {
		expr {$hex in {6c020300 6c020200 6c020201 6c020202}}
	}

	proc command {hex} {
		if {![allowed $hex] || ![can_control]} { return }
		if {$hex eq "6c020300"} {
			# Coalesce unsent copies without moving the app's last-write time.
			variable deferred
			variable generation
			variable handle
			set now [clock milliseconds]
			set queued $deferred
			foreach item $::de1(cmdstack) {
				if {[lindex $item 0] eq "SCALE: Lumicurve FFF1"} { lappend queued [lindex $item 1] }
			}
			foreach cmd $queued {
				if {[lrange $cmd 0 3] eq [list ::lumicurve::perform $generation $handle FFF1] &&
					[lindex $cmd 5] eq $hex && $now >= [lindex $cmd 4] && $now - [lindex $cmd 4] <= 1000} { return }
			}
		}
		enqueue FFF1 $hex
	}

	proc enqueue {short {hex ""}} {
		variable handle
		variable generation
		userdata_append "SCALE: Lumicurve $short" [list ::lumicurve::perform $generation $handle $short [clock milliseconds] $hex] 0
	}

	# Recheck at dequeue, including the command's own age, even if new
	# notifications have continued to arrive during a queue stall.
	proc perform {expected source short queued hex} {
		variable generation
		variable phase
		variable attributes
		variable ack_timer
		variable operation
		variable pending
		variable deferred
		set age [expr {[clock milliseconds] - $queued}]
		if {$expected != $generation || ![current $source] || $source ne $::de1(scale_device_handle) ||
			![dict exists $attributes $short] || $age < 0 || $age > 1000 ||
			($short eq "FFF1" && (![allowed $hex] || ![can_control])) ||
			($short eq "FFF3" && $phase ni {FFF3 stream}) ||
			($short in {2A24 2A26} && $short ne $phase)} {
			after idle run_next_userdata_cmd
			return 0
		}
		# An unrelated machine status event can drain the global queue
		# while Android still has an operation in flight on this scale.
		if {$pending ne {}} {
			if {$short eq "FFF1"} { lappend deferred [info level 0] }
			after idle run_next_userdata_cmd
			return 0
		}
		set args [dict get $attributes $short]
		switch -- $short {
			2A24 - 2A26 { set result [ble read $source {*}$args] }
			FFF3 { set result [ble enable $source {*}$args] }
			FFF1 {
				set result [ble write $source {*}$args $::ble_write_type_default [binary format H* $hex]]
				if {$result == 1 && $hex eq "6c020300"} {
					set ::device::scale::_tare_last_requested [clock milliseconds]
					set ::device::scale::_tare_awaiting_zero True
				}
			}
			default { return 0 }
		}
		if {$result == 1} {
			set pending [info level 0]
			set ack_timer [after 2000 [list ::lumicurve::response_timeout [incr operation]]]
		}
		return $result
	}

	# A GATT completion advances the queue. It does not confirm tare/timer execution.
	proc complete {short value} {
		variable phase
		variable model
		variable timer
		variable ack_timer
		variable generation
		variable last_sample
		variable pending
		variable deferred
		if {[lindex $pending 3] ne $short} { return }
		set resume [owns_queue]
		if {$resume} { set ::de1(wrote) 0 }
		set pending {}
		after cancel $ack_timer
		set ack_timer ""
		switch -- $short {
			2A24 {
				set model [string trimright $value \x00]
				set phase 2A26
				enqueue 2A26
			}
			2A26 {
				variable minimum
				set revision [string trimright $value \x00]
				if {![supported $model $revision]} {
					if {$model eq "" || ($revision eq "" && [dict exists $minimum $model])} {
						reject "incomplete identity read" incomplete
					} else {
						reject "unrecognized model or unsupported firmware"
					}
					if {$resume} { after idle run_next_userdata_cmd }
					return
				}
				set phase FFF3
				enqueue FFF3
			}
			FFF3 {
				if {$phase eq "FFF3"} {
					set phase stream
					scan_backoff_reset
					set last_sample [clock milliseconds]
					after cancel $timer
					set timer [after 1000 [list ::lumicurve::watchdog $generation]]
				}
			}
		}
		set backlog $deferred
		set deferred {}
		foreach cmd $backlog { userdata_append "SCALE: Lumicurve FFF1" $cmd 0 }
		if {$resume} { run_next_userdata_cmd }
	}

	proc gatt {event data event_time} {
		variable attributes
		foreach key {handle state suuid sinstance cuuid cinstance} {
			if {![dict exists $data $key]} { return }
		}
		dict with data {
			if {$handle ne $::lumicurve::handle || $handle == 0} { return }
			if {![current $handle]} { release "selection changed"; return }
			if {[info exists address] && ![string equal -nocase $address $::lumicurve::target]} { return }
			if {$state eq "discovery"} {
				if {$event eq "characteristic"} { discover $suuid $sinstance $cuuid $cinstance }
				return
			}
			if {$state ne "connected" || $handle ne $::de1(scale_device_handle) || ![info exists access]} { return }
			if {$access in {r c} && ![info exists value]} { return }
			dict for {short attrs} $attributes {
				if {![uuid_matches $cuuid $short] || ![string equal -nocase $suuid [lindex $attrs 0]] ||
					$sinstance ne [lindex $attrs 1] || $cinstance ne [lindex $attrs 3]} { continue }
				switch -- "$event/$short/$access" {
					characteristic/2A24/r - characteristic/2A26/r { complete $short $value }
					descriptor/FFF3/w {
						# Some bridges omit descriptor metadata. If supplied, only
						# accept a CCCD write enabling notifications (01 00).
						if {[info exists duuid] && $duuid ne "" && ![uuid_matches $duuid 2902]} { return }
						if {[info exists value] && $value ne "" && $value ne "\x01\x00"} {
							release "FFF3 notifications not enabled"
							return
						}
						complete $short ""
					}
					characteristic/FFF1/w { complete $short "" }
					characteristic/FFF3/c { notify $handle $value $event_time }
				}
				return
			}
		}
	}

	proc notify {source value event_time} {
		variable phase
		variable handle
		variable ready
		variable last_sample
		if {![current $source] || $source ne $::de1(scale_device_handle)} { return }
		set now [clock milliseconds]
		set stamp [expr {round(1000 * $event_time)}]
		if {($phase eq "stream" && $stamp < $last_sample) || $stamp > $now || $now - $stamp > 1000} { return }
		if {[string length $value] != 16 || [binary scan $value cucususu cmd len status seconds] != 4 ||
			$cmd != 1 || $len != 14} {
			invalidate
			return
		}
		if {($status & 7) != 0} {
			release "FFF3 reports non-basic mode"
			return
		}
		if {$phase ne "stream"} { return }
		if {$status & 0x40} {
			invalidate
			return
		}
		set ready 1
		set last_sample $stamp
		set ::de1(scale_timestamp) $seconds
		binary scan $value @6i weight
		::device::scale::process_weight_update [expr {$weight / 10.0}] $event_time
	}
}

# Purge this session before the app retries a disconnected scale.
::device::scale::event::listener::on_disconnect_add -sync ::lumicurve::on_disconnect
::de1::event::listener::on_major_state_change_add -sync ::lumicurve::machine_state

#### Difluid Scale
proc difluid_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "difluid"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_difluid))] == ""} {
		::bt::msg -DEBUG "difluid scale not connected, cannot enable weight notifications"
		return
	}
	## enable auto notifications to get messages

	set enableNotificationMessage [binary decode hex "DFDF01000101C1"]
	userdata_append "SCALE: enable difluid scale weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_difluid) $::sinstance($::de1(suuid_difluid)) $::de1(cuuid_difluid) $::cinstance($::de1(cuuid_difluid))] 0
	userdata_append "SCALE: difluid automessage" [list ble write $::de1(scale_device_handle) $::de1(suuid_difluid) $::sinstance($::de1(suuid_difluid)) $::de1(cuuid_difluid) $::cinstance($::de1(cuuid_difluid)) $enableNotificationMessage] 0
	difluid_set_to_grams
}

proc difluid_tare {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "difluid"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_difluid))] == ""} {
		error "Difluid Scale not connected, cannot send tare cmd"
		return
	}
	set tare [binary decode hex "DFDF03020101C5"]

	userdata_append "SCALE: difluid tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_difluid) $::sinstance($::de1(suuid_difluid)) $::de1(cuuid_difluid) $::cinstance($::de1(cuuid_difluid))  $tare] 0
}

proc difluid_start_timer {} {
if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "difluid"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_difluid))] == ""} {
		error "Difluid Scale not connected, cannot send starttimer cmd"
		return
	}
	set timer_start [binary decode hex "DFDF03020100C4"]

	userdata_append "SCALE: difluid starttimer" [list ble write $::de1(scale_device_handle) $::de1(suuid_difluid) $::sinstance($::de1(suuid_difluid)) $::de1(cuuid_difluid) $::cinstance($::de1(cuuid_difluid)) $timer_start] 0
}

proc difluid_stop_timer {} {
if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "difluid"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_difluid))] == ""} {
		error "Difluid Scale not connected, cannot send stoptimer cmd"
		return
	}
	set timer_stop [binary decode hex "DFDF03010100C3"]

	userdata_append "SCALE: difluid stoptimer" [list ble write $::de1(scale_device_handle) $::de1(suuid_difluid) $::sinstance($::de1(suuid_difluid)) $::de1(cuuid_difluid) $::cinstance($::de1(cuuid_difluid)) $timer_stop] 0
}

proc difluid_reset_timer {} {
if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "difluid"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_difluid))] == ""} {
		error "Difluid Scale not connected, cannot send resettimer cmd"
		return
	}
	set timer_reset [binary decode hex "DFDF03020100C4"]

	userdata_append "SCALE: difluid resettimer" [list ble write $::de1(scale_device_handle) $::de1(suuid_difluid) $::sinstance($::de1(suuid_difluid)) $::de1(cuuid_difluid) $::cinstance($::de1(cuuid_difluid)) $timer_reset] 0
}

proc difluid_set_to_grams {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "difluid"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_difluid))] == ""} {
		error "Difluid Scale not connected, cannot send set2grams cmd"
		return
	}
	set grams [binary decode hex "DFDF01040100C4"]

	userdata_append "SCALE: difluid set2grams" [list ble write $::de1(scale_device_handle) $::de1(suuid_difluid) $::sinstance($::de1(suuid_difluid)) $::de1(cuuid_difluid) $::cinstance($::de1(cuuid_difluid))  $grams] 0
}

proc difluid_parse_response { value } {

	if {[string bytelength $value] >= 19} {
		 binary scan $value H* data
		if {[info exists data] } {
			set weight [scan [string range $data 10 17] %x]
			if {$weight < 20000} {
			::device::scale::process_weight_update [expr $weight / 10.0] ;
			}
	}

		}
}

# Varia AKU (AKU Pro, AKU Mini, AKU Plus, AKU Micro)
proc varia_aku_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "varia_aku"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_varia_aku))] == ""} {
		error "Varia AKU scale not connected, cannot enable weight notifications"
		return
	}

	userdata_append "SCALE: enable Varia AKU scale weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_varia_aku) $::sinstance($::de1(suuid_varia_aku)) $::de1(cuuid_varia_aku) $::cinstance($::de1(cuuid_varia_aku))] 1
}

proc varia_aku_tare {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "varia_aku"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_varia_aku))] == ""} {
		error "Varia AKU scale not connected, cannot send tare cmd"
		return
	}

	set tare [binary decode hex "FA82010182"]

	userdata_append "SCALE: Varia AKU tare" [list ble write $::de1(scale_device_handle) $::de1(suuid_varia_aku) $::sinstance($::de1(suuid_varia_aku)) $::de1(cuuid_varia_aku_cmd) $::cinstance($::de1(cuuid_varia_aku_cmd)) $tare] 0
}

proc varia_aku_parse_response { value } {
	# msg -ERROR "varia_aku_parse_response [string bytelength $value] : [::logging::format_asc_bin $value]"

	# Make sure that there are enough bytes to encode a full message
	if {[string bytelength $value] >= 4} {
		binary scan $value cucucua* header command length payload

    # Command 0x01: weight notification
    if {$command == 0x01 && $length == 0x03} {
			binary scan $payload cucucucu w1 w2 w3 xor

			# Pull out the sign via bitmask. The Varia API docs say that the sign bit is encoded in the
			# highest bit, but from their docs (and empirically), it's actually the highest nibble. When
			# the highest nibble is 1, then the weight is negative. Otherwise, it's positive.
			set sign [expr {$w1 & 0x10}]

			# Combine the three bytes to get the weight (assuming big-endian order)
			# Also strip off the sign nibble.
			set weight100 [expr {(([expr {$w1 & 0x0F}] << 16) | ($w2 << 8) | $w3)/100.0}]

			if {$sign > 0} {
				set weight100 [expr {-1 * $weight100}]
			}

			set weight [round_to_two_digits $weight100]

			#msg -ERROR "parsing: $h1 $h2 sign:$sign weight:$weight / $w1 $w2 $w3"

			::device::scale::process_weight_update $weight
		# Command 0x85: battery notification
		} elseif {$command == 0x85 && $length == 0x01} {
			binary scan $payload cucu battery xor
			set ::de1(scale_battery_level) battery
		}
	}
}


#### Timemore Dot Scale
# BLE Protocol: Service 0xFFF0, Notify 0xFFF1, Write 0xFFF2
# Packet format: A5 5A [type] ... where type 0x01 = weight data
# Weight: signed 16-bit big-endian at bytes[8:9], divide by 10.0 for grams
# Requires init sequence after connection and periodic polling (~10s)

proc timemore_dot_enable_weight_notifications {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "timemore_dot"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_timemore_dot))] == ""} {
		::bt::msg -DEBUG "Timemore Dot not connected, cannot enable weight notifications"
		return
	}

	userdata_append "SCALE: enable Timemore Dot weight notifications" [list ble enable $::de1(scale_device_handle) $::de1(suuid_timemore_dot) $::sinstance($::de1(suuid_timemore_dot)) $::de1(cuuid_timemore_dot_status) $::cinstance($::de1(cuuid_timemore_dot_status))] 1
}

proc timemore_dot_send_init_sequence {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "timemore_dot"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_timemore_dot))] == ""} {
		::bt::msg -DEBUG "Timemore Dot not connected, cannot send init sequence"
		return
	}

	::bt::msg -NOTICE "Timemore Dot: sending init sequence"

	# Init commands extracted from HCI snoop log of official Timemore app
	# These are sent twice with delays, matching official app behavior
	set init_cmds [list \
		[binary decode hex "A55A021300000000"] \
		[binary decode hex "A55A020800000000"] \
		[binary decode hex "A55A020500000000"] \
		[binary decode hex "A55A020200000000"] \
		[binary decode hex "A55A020600000000"] \
		[binary decode hex "A55A020C00000000"] \
	]

	# Send init commands (first pass)
	set delay 100
	foreach cmd $init_cmds {
		after $delay [list timemore_dot_write_cmd $cmd]
		incr delay 150
	}

	# Send init commands (second pass, matching official app)
	incr delay 300
	foreach cmd $init_cmds {
		after $delay [list timemore_dot_write_cmd $cmd]
		incr delay 150
	}

	# Send initial poll after init
	incr delay 300
	after $delay timemore_dot_send_poll

	# Setup periodic polling every 10 seconds to keep connection alive
	after [expr {$delay + 500}] timemore_dot_start_polling

	::bt::msg -NOTICE "Timemore Dot: init sequence scheduled"
}

proc timemore_dot_write_cmd {cmd} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "timemore_dot"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_timemore_dot))] == ""} {
		return
	}

	userdata_append "SCALE: Timemore Dot write cmd" [list ble write $::de1(scale_device_handle) $::de1(suuid_timemore_dot) $::sinstance($::de1(suuid_timemore_dot)) $::de1(cuuid_timemore_dot_cmd) $::cinstance($::de1(cuuid_timemore_dot_cmd)) $cmd] 0
}

proc timemore_dot_send_poll {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "timemore_dot"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_timemore_dot))] == ""} {
		return
	}

	# Poll command: query state
	set poll1 [binary decode hex "A55A020800000000"]
	set poll2 [binary decode hex "A55A030800020100000025"]

	timemore_dot_write_cmd $poll1
	after 100 [list timemore_dot_write_cmd $poll2]
}

proc timemore_dot_start_polling {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "timemore_dot"} {
		return
	}

	# Cancel any existing polling
	catch {after cancel timemore_dot_poll_tick}

	# Schedule recurring poll every 10 seconds
	timemore_dot_poll_tick
}

proc timemore_dot_poll_tick {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "timemore_dot"} {
		return
	}

	timemore_dot_send_poll
	after 10000 timemore_dot_poll_tick
}

proc timemore_dot_tare {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "timemore_dot"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_timemore_dot))] == ""} {
		error "Timemore Dot not connected, cannot send tare cmd"
		return
	}

	::bt::msg -NOTICE "Timemore Dot: sending tare command"

	# Tare command: A5 5A 03 0D 00 02 00 00 00 71 (10 bytes, confirmed from HCI snoop log)
	set tare [binary decode hex "A55A030D000200000071"]

	# Send poll first to ensure scale is responsive, then tare
	timemore_dot_send_poll
	after 200 [list timemore_dot_write_cmd $tare]
}

proc timemore_dot_start_timer {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "timemore_dot"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_timemore_dot))] == ""} {
		::bt::msg -DEBUG "Timemore Dot not connected, cannot start timer"
		return
	}

	# Timer start: A5 5A 03 02 00 01 01 00 20
	set timer_start [binary decode hex "A55A03020001010020"]

	timemore_dot_write_cmd $timer_start
}

proc timemore_dot_stop_timer {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "timemore_dot"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_timemore_dot))] == ""} {
		::bt::msg -DEBUG "Timemore Dot not connected, cannot stop timer"
		return
	}

	# Timer stop: A5 5A 03 02 00 01 02 FF D0
	set timer_stop [binary decode hex "A55A030200010200FFD0"]

	timemore_dot_write_cmd $timer_stop
}

proc timemore_dot_reset_timer {} {
	if {$::de1(scale_device_handle) == 0 || $::settings(scale_type) != "timemore_dot"} {
		return
	}

	if {[ifexists ::sinstance($::de1(suuid_timemore_dot))] == ""} {
		::bt::msg -DEBUG "Timemore Dot not connected, cannot reset timer"
		return
	}

	# Timer reset: A5 5A 03 02 00 01 03 FF 81
	set timer_reset [binary decode hex "A55A030200010300FF81"]

	timemore_dot_write_cmd $timer_reset
}

proc timemore_dot_parse_response { value } {
	# Packet format: A5 5A [type] [stat] .. .. .. .. [WH] [WL] [t0] [t1] [t2] [t3] ...
	# type 0x01 = weight data, weight at bytes 8-9 as signed 16-bit big-endian, /10.0 for grams
	# type 0x02 = command response, type 0x03 = ACK (both ignored for weight processing)

	if {[string length $value] < 10} {
		return
	}

	binary scan $value cucucucucucucucucucu b0 b1 pktType b3 b4 b5 b6 b7 wH wL

	# Validate header: must start with A5 5A
	if {$b0 != 0xA5 || $b1 != 0x5A} {
		return
	}

	# Only process weight packets (type 0x01)
	if {$pktType != 0x01} {
		return
	}

	# Combine bytes 8-9 as signed 16-bit big-endian
	set raw_weight [expr {($wH << 8) | $wL}]

	# Handle signed 16-bit (two's complement)
	if {$raw_weight > 32767} {
		set raw_weight [expr {$raw_weight - 65536}]
	}

	# Convert to grams (raw value is in 0.1g units)
	set weight [expr {$raw_weight / 10.0}]

	::device::scale::process_weight_update $weight
}


proc close_all_ble_and_exit {} {
	::bt::msg -NOTICE close_all_ble_and_exit
	exit_trace "close_all_ble_and_exit ENTER (handles=[catch {ble info} _bi; set _bi])"

	###
	### NB: Disconnect events are intentionally not called here
	###

	::bt::msg -DEBUG "close_all_ble_and_exit, at entrance: [ble info]"
	if {$::scanning == 1} {
		exit_trace "stopping scanner $::ble_scanner"
		catch {
			ble stop $::ble_scanner
		}
	}

	::bt::msg -DEBUG "Closing de1"
	exit_trace "closing de1 handle=$::de1(device_handle)"
	if {$::de1(device_handle) != 0} {
		catch {
			ble close $::de1(device_handle)
		}
	}
	exit_trace "closed de1"

	::bt::msg -DEBUG "Closing scale"
	exit_trace "closing scale handle=$::de1(scale_device_handle)"
	if {$::de1(scale_device_handle) != 0} {
		catch {
			ble close $::de1(scale_device_handle)
		}
	}
	exit_trace "closed scale"

	exit_trace "closing misc bluetooth handles"
	close_misc_bluetooth_handles
	exit_trace "closed misc bluetooth handles"

	::bt::msg -DEBUG "close_all_ble_and_exit, at exit: [ble info]"
	foreach h [ble info] {
		::bt::msg -INFO "Closing this open BLE handle: [ble info $h]"
		exit_trace "force-closing leftover BLE handle $h"
		# was an UNCAUGHT `ble close $h`; wrap in catch so a bad handle can't
		# wedge the whole exit path (suspected cause of "exit sometimes hangs").
		catch { ble close $h }
		exit_trace "force-closed BLE handle $h"
	}
	::bt::msg -DEBUG "close_all_ble_and_exit, at exit: [ble info]"
	foreach h [ble info] {
		::bt::msg -WARNING "Open BLE handle: [ble info $h]"
		exit_trace "STILL-OPEN BLE handle after close: $h"
	}

	# The exit path puts the DE1 to sleep, which makes saver_page_onload set the
	# tablet brightness to 0. Restore the device-default brightness now, so we
	# don't leave the screen black after the app is gone. -1 releases our override
	# back to the OS/system brightness setting.
	exit_trace "close_all_ble_and_exit: restoring device-default brightness (borg brightness -1)"
	catch { get_set_tablet_brightness -1 }

	exit_trace "close_all_ble_and_exit: closing logfiles, then exit 0"
	::logging::close_logfiles

	exit 0
}

proc app_exit {} {
	::bt::msg -NOTICE app_exit
	exit_trace "app_exit ENTER has_bluetooth=$::has_bluetooth de1_state=$::de1(state)"

	# Mark this as a deliberate user-initiated quit so the iOS hard-exit boot guard
	# (ios_install_hardexit) lets exit() through even within the first 25s of launch.
	# Without this, quitting shortly after launch is suppressed and the app lingers in
	# the BLE-teardown/scale-reconnect loop instead of closing.
	set ::user_requested_exit 1

	if {$::de1(usb_charger_on) != 1} {
		# always leave the app with the charger set to ON
		set ::de1(usb_charger_on) 1
		set_usb_charger_on $::de1(usb_charger_on)
		save_settings
	}

	tcl_introspection

	if {!$::has_bluetooth} {
		close_all_ble_and_exit
	}

	# john 1/15/2020 this is a bit of a hack to work around a firmware bug in 7C24F200 that has the ve turn on during sleep, if the fan threshold is set > 0
	if {[firmware_has_fan_sleep_bug] == 1} {
		set_fan_temperature_threshold 0
	}

	set ::exit_app_on_sleep 1
	exit_trace "app_exit: exit_app_on_sleep=1, calling start_sleep (waits for DE1 to sleep -> saver_page_onload exits)"
	start_sleep

	# fail-over, if the DE1 doesn't to to sleep
	set since_last_ping [expr {[clock seconds] - $::de1(last_ping)}]
	if {$since_last_ping > 10} {
		# wait less time for the fail-over if we don't have any temperature pings from the DE1
		exit_trace "app_exit: since_last_ping=${since_last_ping}s (>10) -> after 1000 close_all_ble_and_exit"
		after 1000 close_all_ble_and_exit
	} else {
		exit_trace "app_exit: since_last_ping=${since_last_ping}s -> after 5000 close_all_ble_and_exit"
		after 5000 close_all_ble_and_exit
	}

	after 5000 { .can itemconfigure $::message_button_label -text [translate "Quit"] }


	after 10000 { ::logging::close_logfiles ; exit 0 }
}

proc de1_read_hotwater {} {
	::bt::msg -NOTICE de1_read_hotwater

	userdata_append "read de1 hot water/steam" [list de1_ble read "ShotSettings"] 1
}

proc de1_read_shot_header {} {
	::bt::msg -NOTICE de1_read_shot_header

	userdata_append "read shot header" [list de1_ble read "HeaderWrite"] 1
}

proc de1_read_shot_frame {} {
	::bt::msg -NOTICE de1_read_shot_frame

	userdata_append "read shot frame" [list de1_ble read "FrameWrite"] 1
}

proc remove_null_terminator {instr} {
	set pos [string first "\x00" $instr]
	if {$pos == -1} {
		return $instr
	}

	incr pos -1
	return [string range $instr 0 $pos]
}

proc android_8_or_newer {} {

	if {$::android != 1} {
		::bt::msg -INFO "android_8_or_newer reports: not android (0)"
		return 0
	}

	catch {
		set x [borg osbuildinfo]
		array set androidprops $x
		::bt::msg -NOTICE [array get androidprops]
		::bt::msg -NOTICE "Android release reported: '$androidprops(version.release)'"
	}
	set test 0
	catch {
		# john note: Android 7 behaves like 8
		set test [expr {$androidprops(version.release) >= 7}]
	}

	return $test
}


proc close_misc_bluetooth_handles {} {
	set count 0
	set handles {}
	catch {
		set handles [ble info]
	}
	foreach handle $handles {
		::bt::msg -NOTICE "Closing misc bluetooth handle $handle"
		catch {
			ble close $handle
		}
		incr count
	}
	return $count

}

set ::ble_scanner {}
set ::scanning -1
set ::scale_scan_handoff {}

if {$::has_bluetooth} {
	# at startup, if we have any hanldes, close them
	set blecount [close_misc_bluetooth_handles]
	if {$blecount != 0} {
		::bt::msg -NOTICE "Closed $blecount misc bluetooth handles"
	}
}

proc check_if_initial_connect_didnt_happen_quickly {} {
	::bt::msg -NOTICE "check_if_initial_connect_didnt_happen_quickly"
	# on initial startup, if a direct connection to DE1 doesn't work quickly, start a scan instead
	set ble_scan_started 0
	if {$::de1(device_handle) == 0 } {
		catch {
			ble close $::currently_connecting_de1_handle

			# TODO: Evaluate: Probably not appropriate to call here
			# as though possibly connected, on_connect hasn't been called

			::de1::event::apply::on_disconnect_callbacks \
				[dict create event_time [expr {[clock milliseconds] / 1000.0}]]
		}
		catch {
			set ::currently_connecting_de1_handle 0
		}
		set ble_scan_started 1
	} else {
		::bt::msg -NOTICE "DE1 device handle is $::de1(device_handle)"
	}

	if {$ble_scan_started && $::scale_connect_deadline ne ""} {
		clear_scale_connect_attempt 1
	} elseif {$::scale_connect_deadline eq "" && $::settings(scale_bluetooth_address) != ""
		&& $::de1(scale_device_handle) == 0} {
		::bt::msg -NOTICE "on initial startup, if a direct connection to scale doesn't work quickly, start a scan instead"
		catch {
			ble close $::currently_connecting_scale_handle

			# TODO: Evaluate: Probably not appropriate to call here
			# as though possibly connected, on_connect hasn't been called

			::device::scale::event::apply::on_disconnect_callbacks \
				[dict create event_time [expr {[clock milliseconds] / 1000.0}]]

		}
		catch {
			set ::currently_connecting_scale_handle 0
		}
		set ble_scan_started 1
	}


	if {$ble_scan_started == 1} {
		scanning_restart
	}


}

proc stop_scanner {} {

	if {$::scanning != 1} {
		return
	}

	if {$::de1(device_handle) == 0 || [::lumicurve::hold_scan]} {
		# Keep the same scan while waiting for the DE1 or, for a limited time, a selected basic-mode scale.
		after 30000 stop_scanner
		return
	}

	if {!$::android} {
		set ::scanning 0
	}
	::bt::msg -NOTICE "Stopping ble_scanner from ::stop_scanner"
	ble stop $::ble_scanner
}

proc request_scale_scan_stop {scanner address attempt} {
	set ::scale_scan_handoff [list $scanner $address stopping $attempt]
	set ::scale_scan_timeout [after 2000 [list scale_scan_stop_timeout $scanner $address $attempt]]
	if {[catch {ble stop $scanner} message]} {
		::bt::msg -WARNING "Could not stop BLE scan before scale connect: $message"
	}
}

proc ble_scanner_is_idle {scanner} {
	expr {$scanner ne "" && ![catch {dict get [ble info $scanner] state} state]
		&& $state eq "idle"}
}

proc scale_scan_stop_timeout {scanner address attempt} {
	if {$::scale_scan_handoff ne [list $scanner $address stopping $attempt]} {
		return
	}
	if {$scanner ne $::ble_scanner || $address ne $::settings(scale_bluetooth_address)} {
		set ::scale_scan_handoff {}
		return
	}
	if {[ble_scanner_is_idle $scanner]} {
		scale_scan_stopped $scanner
	} elseif {$attempt < 2} {
		request_scale_scan_stop $scanner $address [expr {$attempt + 1}]
	} else {
		set ::scale_scan_handoff [list $scanner $address stalled $attempt]
		::bt::msg -WARNING "BLE scanner did not confirm stop before scale connect; Search can retry"
	}
}

proc stop_scan_before_scale_connect {} {
	if {$::scale_scan_handoff ne {}} {
		return 1
	}
	if {$::scanning != 1 || $::ble_scanner eq ""} {
		return 0
	}
	request_scale_scan_stop $::ble_scanner $::settings(scale_bluetooth_address) 1
	return 1
}

proc scale_scan_stopped {scanner} {
	lassign $::scale_scan_handoff pendingScanner address phase
	if {$pendingScanner ne $scanner || $phase eq ""} {
		return 0
	}
	if {$phase in {stopping stalled}} {
		after cancel $::scale_scan_timeout
		set ::scanning 0
		set ::scale_scan_handoff [list $scanner $address settling]
		after 300 [list connect_scale_after_scan $scanner $address]
	}
	return 1
}

proc connect_scale_after_scan {scanner address} {
	if {$::scale_scan_handoff ne [list $scanner $address settling]} {
		return
	}
	set ::scale_scan_handoff {}
	if {$scanner eq $::ble_scanner && $::scanning == 0 && $address eq $::settings(scale_bluetooth_address)} {
		if {[ble_connect_to_scale] eq "1"} {
			scanning_restart
		}
	}
}

proc bluetooth_connect_to_devices {} {

	#@return
	::bt::msg -NOTICE "bluetooth_connect_to_devices"

	# When no transport can reach a real machine, kick ble_connect_to_de1 once so
	# it establishes the *simulated* DE1 connection (its internal !$::has_bluetooth
	# branch). When a transport IS available the real connect happens below, via
	# the configured bluetooth_address (Android needs its scan-assisted dance).
	# Keyed on capability, not on $::android, so it's correct for macOS/USB too.
	if {!$::can_connect_de1} {
		ble_connect_to_de1
	}

	# USB-C serial Decent Scale: auto-connect if one was paired. Independent of
	# the DE1 transport, and done before the DE1 usb-connect return below so it
	# still happens when the DE1 is also on USB.
	#
	# Seed it into the peripheral (scale) list FIRST so it shows up checked on the
	# Connect page without needing a Search -- exactly like the paired DE1 is
	# seeded into the machine list at startup (machine.tcl). Otherwise the scale
	# would be wired in while the Connect UI shows nothing selected, which reads as
	# "connected a scale I never chose". Now "wired in" always == "shown checked".
	if {[ifexists ::settings(usb_scale_address)] ne "" && $::has_usb} {
		catch { append_to_peripheral_list $::settings(usb_scale_address) "Decent Scale (USB)" "usb" "scale" "decentscale" }
		catch { de1_usb_scale_connect $::settings(usb_scale_address) }
	}

	# USB-C serial DE1: if a usb_address is configured, connect over serial
	# instead of BLE (mutually exclusive with a bluetooth_address in practice).
	if {[ifexists ::settings(usb_address)] ne "" && $::has_usb} {
		de1_usb_connect $::settings(usb_address)
		return
	}

	if {$::settings(bluetooth_address) != ""} {

		if {[android_8_or_newer] == 1} {
			# on bootpup, android 8 won't connect directly to a BLE device unless it's found by a scan
			# this step below waits 4 seconds to see if a direct connection worked, and if not, activates a scan
			# when a scan finds the device, then it will initiate a new connection request and that one will work
			ble_connect_to_de1
			after 4000 check_if_initial_connect_didnt_happen_quickly

			::bt::msg -INFO "will launch check_if_initial_connect_didnt_happen_quickly in 4000ms"
		} else {
			# earlier android revisions can connect directly, and it's fast
			ble_connect_to_de1

		}
	}

	if {$::settings(scale_bluetooth_address) != ""} {

		if {[android_8_or_newer] == 1} {
			#ble_connect_to_scale
		} else {
			#after 3000 ble_connect_to_scale
		}
	}

}


set ::currently_connecting_de1_handle 0
proc ble_connect_to_de1 {} {
	::bt::msg -NOTICE "ble_connect_to_de1"
	#return

	if {!$::has_bluetooth} {
		::bt::msg -DEBUG "simulated DE1 connection"
		set ::de1(connect_time) [clock seconds]
		set ::de1(last_ping) [clock seconds]

		::bt::msg -DEBUG "Connected to fake DE1"
		set ::de1(device_handle) 1

		set do_mmr_binary_test 0
		if {$do_mmr_binary_test == 1} {
			# example binary string containing binary version string
			set version_value "\x02\x04\x00\xA4\x0A\x6E\xD0\x68\x51\x02\x04\x00\xA4\x0A\x6E\xD0\x68\x51"
			set ::de1(version) [array get arr2]
			set v [de1_version_string]

			set mmr_test "\x0C\x80\x00\x08\x14\x05\x00\x00\x03\x00\x00\x00\x71\x04\x00\x00\x00\x00\x00\x00"
			::bt::msg -DEBUG [array get arr3]

			#set mmr_test "\x0C\x80\x00\x08\x14\x05\x00\x00\x03\x00\x00\x00\x71\x04\x00\x00\x00\x00\x00\x00"
			parse_binary_mmr_read_int $mmr_test arr4
			::bt::msg -DEBUG [array get arr4]

			::bt::msg -DEBUG "MMR read: CPU board model: '[ifexists arr4(Data0)]'"
			::bt::msg -DEBUG "MMR read: machine model:  '[ifexists arr4(Data1)]'"
			::bt::msg -DEBUG "MMR read: firmware version number: '[ifexists arr4(Data2)]'"

			set ::settings(cpu_board_model) [ifexists arr4(Data0)]
			set ::settings(machine_model) [ifexists arr4(Data1)]
			set ::settings(firmware_version_number) [ifexists arr4(Data2)]
		}

		return
	}

	if {$::settings(bluetooth_address) == ""} {
		# if no bluetooth address set, then don't try to connect
		return ""
	}

	set ::de1(connect_time) 0
	set ::de1(scanning) 0

	if {$::de1(device_handle) != "0"} {
		catch {
			::bt::msg -NOTICE "disconnecting from DE1"
			ble close $::de1(device_handle)
			set ::de1(device_handle) "0"
			::de1::event::apply::on_disconnect_callbacks \
				[dict create event_time [expr {[clock milliseconds] / 1000.0}]]
			after 1000 ble_connect_to_de1
		}
		catch {
			#ble unpair $::settings(bluetooth_address)
		}
	}
	set ::de1(device_handle) 0

	set ::de1_name "DE1"
	if {[catch {
		set ::currently_connecting_de1_handle [ble connect [string toupper $::settings(bluetooth_address)] de1_ble_handler false]
		::bt::msg -NOTICE "Connecting to DE1 on $::settings(bluetooth_address)"
		set retcode 1
	} err] != 0} {
		if {$err == "unsupported"} {
			after 5000 [list info_page [translate "Bluetooth is not on"] [translate "Ok"]]
		}
		::bt::msg -ERROR "Failed to start to BLE connect to DE1 because: '$err'"
		set retcode 0
	}
	return $retcode
}


set ::currently_connecting_scale_handle 0
set ::scale_connect_generation 0
set ::scale_connect_deadline ""

proc clear_scale_connect_attempt {{close_pending 0}} {
	set handle $::currently_connecting_scale_handle
	after cancel $::scale_connect_deadline
	set ::scale_connect_deadline ""
	set ::currently_connecting_scale_handle 0
	if {$close_pending && $handle ne "0"} {catch {ble close $handle}}
}

proc retire_android_scale_attempt {address} {
	clear_scale_connect_attempt 1
	if {$::de1(scale_device_handle) == 0 && $address eq $::settings(scale_bluetooth_address)
		&& $::settings(scale_type) eq "decentscale"} {
		::comms::retry_scale_ble_connection
	}
}

proc scale_connect_timeout {generation handle address} {
	if {$generation != $::scale_connect_generation || $handle ne $::currently_connecting_scale_handle} {return}
	::bt::msg -WARNING "Scale BLE connect timed out on $handle"
	retire_android_scale_attempt $address
}

proc android_scale_ble_event {generation address event data} {
	if {$generation != $::scale_connect_generation} {return}
	set handle [dict get $data handle]
	if {$handle eq $::currently_connecting_scale_handle} {
		if {$event eq "connection" && [dict get $data state] eq "disconnected"} {
			retire_android_scale_attempt $address
			return
		}
	} elseif {$handle ne $::de1(scale_device_handle)} {
		return
	}
	de1_ble_handler $event $data
}

proc ble_connect_to_scale {} {
	::bt::msg -NOTICE ble_connect_to_scale

	if {$::de1(scale_device_handle) != 0} {
		::bt::msg -NOTICE "Already connected to scale, don't try again"
		return
	}

	#if {[ifexists ::currently_connecting_de1_handle] != 0} {
		#return
	#}


	if {[ifexists ::de1(in_fw_update_mode)] == 1} {
		::bt::msg -NOTICE "in_fw_update_mode : ble_connect_to_scale"
		return
	}

	# A Bengle has an integrated scale (BLE protocol v2). Do not also connect a
	# separate BLE scale, or the app runs two scales at once. The saved scale is
	# left in settings so it still connects when a plain DE1 is used later.
	if {[is_bengle_model]} {
		::bt::msg -NOTICE "Bengle integrated scale active; not connecting a separate BLE scale"
		return
	}


	if {$::settings(scale_bluetooth_address) == ""} {
		::bt::msg -INFO "No Scale BLE address in settings, so not connecting to it"
		return
	}

	# Covers startup, saved-address reconnects, watchdog retries and UI selection.
	if {[::lumicurve::selected]} {
		if {![::lumicurve::may_connect]} {
			::lumicurve::ensure_scan
			return
		}
		# Never let a pending connection bypass the advertisement gate via reconnect.
		if {$::currently_connecting_scale_handle != 0} { return 0 }
	}

	set guarded [::comms::is_android_decentscale]
	if {$::currently_connecting_scale_handle != 0} {
		if {$guarded} {
			return 0
		}
		#::bt::msg -INFO "Already trying to connect to Scale, so don't try again"
		::bt::msg -INFO "Already trying to connect to Scale, so try a reconnect request to see if that helps"

		# it's possible to lose a connection attempt to the scale, so check again in one second, and keep trying until a scale device is found
		#after 1000 ble_connect_to_scale
		#return
		ble reconnect $::currently_connecting_scale_handle
		return 0
	}
	if {$guarded && [stop_scan_before_scale_connect]} {
		return 0
	}

	if {[llength $::de1(cmdstack)] > 2 && $::settings(scale_type) != "atomheart_eclair"
		&& !$guarded} {
		::bt::msg -INFO "Too much backpressure, waiting with the connect"
		::comms::msg -INFO "Current cmd: ([llength $::de1(cmdstack)]) >>>" \
			[lindex [lindex $::de1(cmdstack) 0] 0]

		run_next_userdata_cmd

		after 1000 ble_connect_to_scale
		return
	}

	# 2021-11-25 Johanna: Removed to see if it is the cause for the lunar connection issues
	#remove_matching_ble_queue_entries {^SCALE:}

	set address $::settings(scale_bluetooth_address)
	set callback de1_ble_handler
	if {$guarded} {
		set generation [incr ::scale_connect_generation]
		set callback [list android_scale_ble_event $generation $address]
	}
	if {[catch {ble connect [string toupper $address] $callback false} handle]} {
		::bt::msg -ERROR "Failed to start to BLE connect to scale because: '$handle'"
		return 1
	}
	set ::currently_connecting_scale_handle $handle
	if {[::lumicurve::selected]} { ::lumicurve::begin $handle }
	if {$guarded} {
		set ::scale_connect_deadline [after 10000 [list scale_connect_timeout $generation $handle $address]]
	}
	::bt::msg -NOTICE "Connecting to scale on $address"
	return 0
}

proc append_to_peripheral_list {address name connectiontype devicetype devicefamily} {
	::bt::msg -NOTICE append_to_peripheral_list $name "at" $address

	foreach { entry } $::peripheral_device_list {
		if { [dict get $entry address] eq $address} {
			return
		}
	}

	if { $name == "" } {
		set name $devicefamily
	}

	set newlist $::peripheral_device_list
	lappend newlist [dict create address $address name $name connectiontype $connectiontype devicetype $devicetype devicefamily $devicefamily]

	::bt::msg -INFO "Scan found $connectiontype peripheral: $address ($devicetype:$devicefamily)"
	set ::peripheral_device_list $newlist
	catch {
		fill_peripheral_listbox
	}
}

# mmr_read used
proc later_new_de1_connection_setup {} {
	::bt::msg -NOTICE later_new_de1_connection_setup
	# less important stuff, also some of it is dependent on BLE version

	if {[ifexists ::de1(in_fw_update_mode)] == 1} {
		::bt::msg -NOTICE "in_fw_update_mode : later_new_de1_connection_setup skipped"
		return
	}


	::bt::msg -NOTICE "later_new_de1_connection_setup"
	de1_enable_mmr_notifications


	de1_enable_state_notifications
	get_ghc_is_installed
	de1_send_shot_frames
	set_fan_temperature_threshold $::settings(fan_threshold)
	de1_send_steam_hotwater_settings
	de1_send_waterlevel_settings
	get_3_mmr_cpuboard_machinemodel_firmwareversion
	de1_enable_water_level_notifications
	de1_enable_state_notifications
	de1_enable_temp_notifications
	de1_enable_bengleshotsample_notifications ;# Additive: 0xA013 high-res sample (no-op on a stock DE1). This (bluetooth.tcl) is the active connect path on the osx/arm64 build.

	# not yet ready to implement this, as need to constantly tell the DE1 when user is present, if we do enable this, and also need to show something useful in the UI
	#set_feature_flags 1

	set_heater_tweaks
	# Push the machine's autonomous inactivity-sleep timeout so it self-sleeps
	# even when the tablet is off/disconnected. Reuses the tablet's existing
	# "return to sleep after" (screen_saver_delay) value, in minutes.
	set_sleep_timeout_minutes $::settings(screen_saver_delay)

	# Phase 2: sync the firmware wall-clock (and re-arm periodic re-sync) and push
	# the weekly wake schedule, so the machine wakes/keeps-warm on schedule and
	# self-sleeps off-schedule even with no tablet connected.
	machine_clock_resync
	set_wake_schedule

	# Cup-warmer pre-warm is firmware-side and flash-persisted; push the app's
	# setting so a change made while disconnected reaches the machine.
	set_cupwarmer_preheat [ifexists ::settings(cupwarmer_prewarm_enable) 0] \
		[ifexists ::settings(cupwarmer_prewarm_minutes) 30]
	get_cupwarmer_status
	# The connect-time cup-warmer commands above (set_cupwarmer_mode inside
	# de1_send_steam_hotwater_settings, and get_cupwarmer_status) no-op until
	# is_bengle_model flips true -- which only happens after the v13Model MMR
	# read / first 0xA013 sample lands, a few seconds into the connection. So
	# the authoritative settings never reach the machine on the initial pass,
	# and a warmer left heating by a prior session (RAM-only CupWarmerMode=1)
	# stays hot. Reconcile once detection has actually settled -- waiting for
	# the event rather than guessing a delay (bengle.tcl). This also pushes the
	# stored LED colours.
	bengle_push_settings_on_connect

	get_refill_kit_present
	get_sn

	# if the refill kit auto detect should be overridden, do that at app launch, as well as later in the gui if they change the setting
	if {$::settings(refill_kit_override) != -1} {
		send_refill_kit_override
	}

	################
	# we send the flow calibration on app startup to the de1, so that we can calibration the DE1 at the decent factory without needing to power up the DE1.  We set the country-specific calibration in the tablet, and then it will be sent to the DE1 when it powers up
	#
	# We have an exception here, which is if the settings on the app are set to 1, which is the app default, then it's possible the settings file was just recreated with defaults, and rather than decalibrating the DE1 with a default setting, in that case we
	# fetch the current setting from the DE1
	#
	# We use a three precision 1.000 to differentiate between an intentional 1.00 setting and a default 1.000 setting.  If calbration is changed, it will always be two digits of precision, never 3.
	#
	set calibration_flow_multiplier [ifexists ::settings(calibration_flow_multiplier)]
	if {$calibration_flow_multiplier == "1.000"} {
		# if the flow calibration is set to the default of 1 then fetch the current setting from the machine
		# this should only occur when the settings file was recently deleted and recreated with defaults
		get_calibration_flow_multiplier
	} else {
		set_calibration_flow_multiplier $calibration_flow_multiplier
	}
	################

	after 5000 read_de1_state
	after 7000 get_heater_voltage
	after 9000 de1_enable_temp_notifications
	after 11000 de1_enable_state_notifications


}

proc de1_ble {action command_name {data ""}} {

	if {[ifexists ::sinstance($::de1(suuid))] == ""} {
			::bt::msg -DEBUG "DE1 not connected, cannot send BLE command $command_name"
			return
	}

	eval set current_cuuid $::de1_command_names_to_cuuids($command_name)
	if {$action == "read" || $action == "enable" || $action == "disable"} {
		return [ble $action $::de1(device_handle) $::de1(suuid) $::sinstance($::de1(suuid)) $current_cuuid $::cinstance($current_cuuid)]
	} elseif {$action == "write"} {
		return [ble $action $::de1(device_handle) $::de1(suuid) $::sinstance($::de1(suuid)) $current_cuuid $::cinstance($current_cuuid) $data]
	} else {
		error "Unknown communication action: $action $command_name"
		return 0
	}
}

proc de1_ble_handler { event data } {

	set event_time [expr { [clock milliseconds] / 1000.0 }]

	#
	# PERF: these *_for_log strings are used ONLY in ::bt::msg log lines below.
	# Building them (format_ble_event / format_asc_bin) is expensive and, at the
	# default BLE log level (WARNING), the messages that consume them are
	# suppressed -- so the work was wasted on every BLE event (~40% of this
	# handler's CPU). Build them lazily, only at the log level that would emit
	# them. Each is gated at the LEAST-verbose severity that consumes it, so this
	# is behavior-preserving at every log level. The rare -ERROR sites that use
	# them format inline (see below) so error detail is never lost.
	#
	# For logging, only need some of:
	#   handle ble3
	#   address D9:B2:48:00:49:EF rssi -150 state connected
	#   suuid 0000A000-0000-1000-8000-00805F9B34FB sinstance 12
	#   cuuid 0000A011-0000-1000-8000-00805F9B34FB cinstance 62
	#   duuid 00002902-0000-1000-8000-00805F9B34FB
	#   permissions 0 access w
	#   value {'hex: 01 00'}
	#
	if {[::logging::ble_log_enabled -NOTICE]} {
		set full_data_for_log [::logging::format_ble_event $data]
		set data_for_log [::logging::format_ble_event_short $data]
	} else {
		set full_data_for_log ""
		set data_for_log ""
	}
	if {[::logging::ble_log_enabled -INFO]} {
		set value_for_log [::logging::format_ble_event_payload $data]
	} else {
		set value_for_log ""
	}

	set ::settings(ble_debug) 0
	if {$::settings(ble_debug) == 1} {
		::bt::msg -DEBUG "ble event: $event $data_for_log"
	}

	set previous_wrote 0
	set previous_wrote [ifexists ::de1(wrote)]
	#set ::de1(wrote) 0

	#set ::de1(last_ping) [clock seconds]

	set handle ""
	dict with data {

		# A scale read or ACK must not unlock an unrelated machine command.
		if {$event in {characteristic descriptor} &&
			(([info exists handle] && $::lumicurve::handle != 0 && $handle eq $::lumicurve::handle) ||
			([::lumicurve::selected] && [info exists address] &&
			[string equal -nocase $address $::settings(scale_bluetooth_address)]))} {
			::lumicurve::gatt $event $data $event_time
			return
		}

		switch -- $event {

			scan {
				if {[::lumicurve::selected] && [string equal -nocase $address $::settings(scale_bluetooth_address)] &&
					(![info exists name] || ![::lumicurve::name_matches $name $address])} {
					::lumicurve::observe $address $data
					return
				}
				if {![info exists name]} { return }
				::bt::msg -DEBUG "de1_ble_handler: Device $name found at address $address ($data_for_log)"

				if {[string first DE1 $name] == 0 || [string first BENGLE [string toupper $name]] == 0} {
					append_to_de1_list $address $name "ble"
					#if {$address == $::settings(bluetooth_address) && $::scanning != 0} {
						#ble stop $::ble_scanner
						#set ::scanning 0
						#ble_connect_to_de1
					#}
					if {$address == $::settings(bluetooth_address)} {
						if {$::currently_connecting_de1_handle == 0} {
							::bt::msg -INFO "Not currently connecting to DE1, so trying now"
							ble_connect_to_de1
						} else {
							#catch {
								#ble close $::currently_connecting_de1_handle
							#}
							#ble_connect_to_de1
						}
					}
				} elseif {[string first Skale $name] == 0} {
					append_to_peripheral_list $address $name "ble" "scale" "atomaxskale"

				} elseif {[string first "AKU MINI" $name] == 0 \
					|| [string first "Varia AKU" $name] == 0 } {
					append_to_peripheral_list $address $name "ble" "scale" "varia_aku"

				} elseif {[string first "Decent Scale" $name] == 0} {
					append_to_peripheral_list $address $name "ble" "scale" "decentscale"

				} elseif {[string first "ButtsHaus Scale" $name] == 0} {
					append_to_peripheral_list $address $name "ble" "scale" "decentscale"

				} elseif {[string first "FELICITA" $name] == 0} {
					append_to_peripheral_list $address $name "ble" "scale" "felicita"

 				} elseif {[string first "HIROIA JIMMY" $name] == 0} {
					append_to_peripheral_list $address $name "ble" "scale" "hiroiajimmy"

 				} elseif {[string first "CFS-9002" $name] == 0} {
					append_to_peripheral_list $address $name "ble" "scale" "eureka_precisa"

 				} elseif {[string first "LSJ-001" $name] == 0} {
					append_to_peripheral_list $address $name "ble" "scale" "solo_barista"

 				} elseif {[string first "BOOKOO_SC" $name] == 0} {
					append_to_peripheral_list $address $name "ble" "scale" "bookoo"

 				} elseif {[string first "ECLAIR" $name] == 0} {
					append_to_peripheral_list $address $name "ble" "scale" "atomheart_eclair"

 				} elseif {[string first "ACAIA" $name] == 0 \
 					|| [string first "PROCH" $name]    == 0 } {
					append_to_peripheral_list $address $name "ble" "scale" "acaiascale"

				} elseif {[string first "PEARLS" $name] == 0 \
 					|| [string first "PEARL-" $name]   == 0 \
 					|| [string first "LUNAR" $name]    == 0 \
 					|| [string first "PYXIS" $name]    == 0 } {
					append_to_peripheral_list $address $name "ble" "scale" "acaiapyxis"
				} elseif {[string first "smartchef" $name] == 0 } {
					append_to_peripheral_list $address $name "ble" "scale" "smartchef"
				} elseif {[string first "Microbalance" $name] == 0 } {
					append_to_peripheral_list $address $name "ble" "scale" "difluid"
				} elseif {[::lumicurve::name_matches $name $address]} {
					append_to_peripheral_list $address $name "ble" "scale" "lumicurve"
					::lumicurve::observe $address $data
				} elseif {[string first "TIMEMORE" $name] == 0 } {
					append_to_peripheral_list $address $name "ble" "scale" "timemore_dot"
				} else {
					return
				}
				if {$address == $::settings(scale_bluetooth_address)} {
					if {$::currently_connecting_scale_handle == 0} {
						::bt::msg -INFO "Not currently connecting to scale, so trying now"
						ble_connect_to_scale
					}
				}
			}
			connection {
				if {$state eq "disconnected"} {
					if {$address == $::settings(bluetooth_address)} {
						# fall back to scanning

						de1_disconnect_handler $handle

					} elseif {$address == $::settings(scale_bluetooth_address)} {
						if {[::lumicurve::selected] && ![::lumicurve::current $handle]} { return }
						::bt::msg -NOTICE "scale $::settings(scale_type) disconnected $data_for_log"

						scale_disconnect_handler $handle

					}
				} elseif {$state eq "scanning"} {
					if {$::android && $handle ne $::ble_scanner} { return }
					set ::scanning 1
					::bt::msg -DEBUG "de1_ble_handler is scanning"
				} elseif {$state eq "idle"} {
					if {$::android && $handle ne $::ble_scanner} { return }
					if {$::android && [scale_scan_stopped $handle]} {
						return
					}
					#ble stop $::ble_scanner
					if {$::scanning > 0} {

						if {$::de1(device_handle) == 0 && $::currently_connecting_de1_handle == 0} {
							ble_connect_to_de1
						}

					}
					set ::scanning 0
				} elseif {$state eq "discovery"} {
					#ble_connect_to_de1
				} elseif {$state eq "connected"} {

					# testing "ble mtu" command http://www.androwish.org/index.html/info/d990702552f12a0a
					# set mtu [ble mtu $handle]
					# ::bt::msg -NOTICE "DE1 BLE mtu is $mtu"
					# set mtu1 [ble mtu $handle 4096]
					# ::bt::msg -NOTICE "DE1 BLE mtu set result was $mtu1"
					# set mtu2 [ble mtu $handle]
					# :bt::msg -NOTICE "DE1 BLE mtu is now $mtu2"


					if {[info exists address] != 1} {
						# this is very odd, no address yet connected
						::bt::msg -NOTICE "full bluetooth log: $full_data_for_log"
						return
					}

					if {$::de1(device_handle) == 0 && $address == $::settings(bluetooth_address)} {
						::bt::msg -NOTICE "de1 connected $event $data_for_log"

						::de1::event::apply::on_connect_callbacks \
							[dict create event_time [expr {[clock milliseconds] / 1000.0}]]

						# Look up the advertised name from the scan list. The list
						# is runtime-only and empty on auto-reconnect (no fresh
						# scan), so we only overwrite ::settings(model) when a
						# real match is found. Otherwise whatever was persisted
						# (e.g. "Bengle" from a prior scan) is preserved instead
						# of being clobbered back to the default "DE1".
						set espresso_machine_name "DE1"
						set scan_name_found 0
						foreach { entry } $::de1_device_list {
							if { [dict get $entry address] eq $address} {
								set espresso_machine_name [dict get $entry name]
								set scan_name_found 1
								msg -INFO "Espresso machine model found: '$espresso_machine_name'"
							}
						}
						if {$scan_name_found} {
							set ::settings(model) $espresso_machine_name
						} else {
							msg -INFO "No scan entry for $address; preserving persisted model='[ifexists ::settings(model)]'"
						}

						# A BLE connection is now the live DE1 link: keep the
						# transport router in sync with the handle, so de1_comm
						# routes to de1_ble (not a stale de1_usb from a prior USB
						# session, which would write to this ble* handle and spin).
						set ::de1(connectivity) "ble"

						de1_connect_handler $handle $address $espresso_machine_name

						if {$::de1(scale_device_handle) != 0} {
							# if we're connected to both the scale and the DE1, stop scanning (or if there is not scale to connect to and we're connected to the de1)
							stop_scanner
						}

					} elseif {$::de1(scale_device_handle) == 0 && $address == $::settings(scale_bluetooth_address)} {

						if {[::lumicurve::selected] && ![::lumicurve::current $handle]} {
							catch { ble close $handle }
							return
						}
						clear_scale_connect_attempt
						set ::de1(scale_connectivity) "ble"
						set ::de1(scale_device_handle) $handle
						if {![::comms::uses_scale_ble_queue $handle]} {
							set ::de1(wrote) 0
						}
						set ::de1(bluetooth_scale_connection_attempts_tried) 0

						# resend the hotwater settings, because now we can stop on weight
						after 7000 de1_send_steam_hotwater_settings

						::bt::msg -NOTICE "scale '$::settings(scale_type)' connected $::de1(scale_device_handle)" \
							"$handle - $event $data_for_log"
						if {$::settings(scale_type) == ""} {
							::bt::msg -ERROR "blank scale type found, reset to atomaxskale"
							set ::settings(scale_type) "atomaxskale"
						}

						if {$::settings(scale_type) == "decentscale"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "decentscale"

							decentscale_send_heartbeat
							after 2000 decentscale_send_heartbeat

							if {$::android} {
								decentscale_start_notifications
							} else {
								after 200 decentscale_enable_lcd
								after 300 decentscale_enable_notifications
								after 400 decentscale_enable_notifications
								after 500 decentscale_enable_lcd
							}



						} elseif {$::settings(scale_type) == "atomaxskale"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "atomaxskale"
							#set ::de1(scale_type) "atomaxskale"

							# atomax Bluetooth has a bug where battery level is always reported as 100%, so no point
							# in fetching it.  Setting it to as-if-usb-powered because that's how most people use it.
							set ::de1(scale_battery_level) 100
							set ::de1(scale_usb_powered) 1

							skale_enable_lcd
							after 1000 skale_enable_weight_notifications
							after 2000 skale_enable_button_notifications
							after 3000 skale_enable_lcd
						} elseif {$::settings(scale_type) == "felicita"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "felicita"
							after 2000 felicita_enable_weight_notifications
						} elseif {$::settings(scale_type) == "hiroiajimmy"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "hiroiajimmy"
							after 200 hiroia_enable_weight_notifications
						} elseif {$::settings(scale_type) == "bookoo"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "bookoo"
							after 200 bookoo_enable_weight_notifications
						} elseif {$::settings(scale_type) == "eureka_precisa"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "eureka_precisa"
							after 200 eureka_precisa_enable_weight_notifications
						} elseif {$::settings(scale_type) == "solo_barista"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "solo_barista"
							after 200 solo_barista_enable_weight_notifications
						} elseif {$::settings(scale_type) == "smartchef"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "smartchef"
							after 100 smartchef_enable_weight_notifications
						} elseif {$::settings(scale_type) == "difluid"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "difluid"
							after 100 difluid_enable_weight_notifications
						} elseif {$::settings(scale_type) == "atomheart_eclair"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "atomheart_eclair"
							after 200 atomheart_eclair_enable_weight_notifications
							after 800 atomheart_eclair_enable_weight_notifications
						} elseif {$::settings(scale_type) == "acaiascale"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "acaiascale"
							set ::settings(force_acaia_heartbeat) 0
							set ::acaia_recieving_notifications 0

							if { [string first "PROCH" $::settings(scale_bluetooth_name)] != -1 } {
								set ::settings(force_acaia_heartbeat) 1
							}

							after 100 [list acaia_enable_weight_notifications $::de1(suuid_acaia_ips) $::de1(cuuid_acaia_ips_age)]
							after 500 [list acaia_send_ident $::de1(suuid_acaia_ips) $::de1(cuuid_acaia_ips_age) $::ble_write_type_no_response]
						} elseif {$::settings(scale_type) == "acaiapyxis"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "acaiapyxis"
							msg -INFO "Pyxis scale showed up"
							set ::acaia_recieving_notifications 0


							if {[ifexists ::sinstance($::de1(suuid_acaia_pyxis))] == {}} {
								msg -NOTICE "fake connction to acaia scale. Closing handle again"
								#ble close $handle
								#ble_connect_to_scale
								#return
							}

							set ::settings(force_acaia_heartbeat) 1
							set mtu1 [ble mtu $handle 247]
							msg -INFO "MTU is $mtu1"
							after 500 [list acaia_enable_weight_notifications $::de1(suuid_acaia_pyxis) $::de1(cuuid_acaia_pyxis_status)]
							after 1000  [list acaia_send_ident $::de1(suuid_acaia_pyxis) $::de1(cuuid_acaia_pyxis_cmd) $::ble_write_type_default]
						} elseif {$::settings(scale_type) == "varia_aku"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "varia_aku"
							after 200 varia_aku_enable_weight_notifications
						} elseif {$::settings(scale_type) == "lumicurve"} {
							::lumicurve::connected
							if {![::lumicurve::current $handle]} { return }
						} elseif {$::settings(scale_type) == "timemore_dot"} {
							append_to_peripheral_list $address $::settings(scale_bluetooth_name) "ble" "scale" "timemore_dot"
							after 200 timemore_dot_enable_weight_notifications
							after 500 timemore_dot_send_init_sequence
						} else {
							error "unknown scale: '$::settings(scale_type)'"
						}
						if {$::de1(device_handle) != 0} {
							# if we're connected to both the scale and the DE1, stop scanning
							stop_scanner
						} elseif {[::comms::is_android_decentscale] && $::settings(bluetooth_address) ne ""} {
							after 0 scanning_restart
						}

						set event_dict [dict create \
									event_time $event_time \
									address $address \
								       ]

						::device::scale::event::apply::on_connect_callbacks $event_dict

					} else {
						::bt::msg -ERROR "doubled connection notification from $address, already connected with $address"
						#ble close $handle
					}


				} else {
					::bt::msg -ERROR "unknown connection msg: [::logging::format_ble_event_short $data]"
				}
			}
			transaction {
				::bt::msg -INFO "ble transaction result $event $data_for_log"
			}

			characteristic {
				if {$state eq "discovery"} {
					# save the mapping because we now need it for Android 7
					set ::cinstance($cuuid) $cinstance
					set ::sinstance($suuid) $sinstance
				} elseif {$state eq "connected"} {

					if {$access eq "r" || $access eq "c"} {
						if {$access eq "r"} {
							ble_queue_ack $handle $event $access $cuuid
						}

						if {$suuid eq $::de1(suuid) \
							&& [info exists ::de1_cuuids_to_command_names($cuuid)]} {
							eval set command_name $::de1_cuuids_to_command_names($cuuid)
							de1_event_handler $command_name [dict get $data value]
							return
						}

						if {$cuuid eq $::de1(cuuid_0D)} {
							set ::de1(last_ping) [clock seconds]
							# Additive BLE: on a Bengle the high-resolution superset
							# (BengleShotSample, 0xA013) is the sole shot-sample source
							# and drives the chart.  The stock 0xA00D still streams (so a
							# stock DE1 app works), but we must NOT also chart it here or
							# the chart would be double-sampled at 2x with broken
							# intersample timing.
							if {![::de1::packet::use_ble_v2]} {
								::de1::state::update::from_shotvalue $value $event_time
							}
							set do_this 0
							if {$do_this == 1} {
								# this tries to handle bad write situations, but it might have side effects if it is not working correctly.
								# probably this should be adding a command to the top of the write queue
								if {$previous_wrote == 1} {
									::bt::msg -ERROR "bad write reported"
									{*}$::de1(previouscmd)
									set ::de1(wrote) 1
									return
								}
							}
					} elseif {$cuuid eq $::de1(cuuid_13)} {
							# Additive BLE: BengleShotSample (0xA013) -- the Bengle
							# self-contained high-resolution superset.  On a Bengle this
							# is the SOLE shot-sample source: it drives the pressure/flow/
							# temp chart AND bridges integrated-scale weight/flow + milk
							# into the scale pipeline (chart / SAW / display).  All of that
							# lives in _apply_shotvalue, shared with the stock v1 path.
							set ::de1(last_ping) [clock seconds]
							# Receiving 0xA013 is definitive proof this is a Bengle, so
							# pin the protocol to v2 now.  This gates off the stock 0xA00D
							# charting path (use_ble_v2) from the very first sample,
							# closing the connect-time window -- before the model MMR read
							# lands -- where both 0xA00D and 0xA013 would otherwise chart.
							# set_ble_protocol_version short-circuits once already at 2.
							::de1::packet::set_ble_protocol_version 2
							::de1::state::update::from_bengleshotvalue $value $event_time
					} elseif {$cuuid eq $::de1(cuuid_05)} {
							# MMR read
					    ::bt::msg -INFO "MMR read: [::logging::format_mmr $value]"

							parse_binary_mmr_read $value arr
							set mmr_id $arr(Address)
							set mmr_val [ifexists arr(Data0)]

							parse_binary_mmr_read_int $value arr2

							if {$mmr_id == "80381C"} {
								::bt::msg -INFO "Read: GHC is installed: '$mmr_val'"
								set_ghc_is_installed_from_machine $mmr_val

							} elseif {$mmr_id == "803808"} {
								set ::de1(fan_threshold) $mmr_val
								set ::settings(fan_threshold) $mmr_val
								::bt::msg -INFO "MMR read: Fan threshold: '$mmr_val'"
							} elseif {$mmr_id == "80380C"} {
								::bt::msg -INFO "MMR read: tank temperature threshold: '$mmr_val'"
								set ::de1(tank_temperature_threshold) $mmr_val
							} elseif {$mmr_id == "803820"} {
								::bt::msg -INFO "MMR read: group head control mode: '$mmr_val'"
								set ::settings(ghc_mode) $mmr_val
							} elseif {$mmr_id == "803828"} {
								::bt::msg -INFO "MMR read: steam flow: '$mmr_val'"
								set ::settings(steam_flow) $mmr_val
							} elseif {$mmr_id == "803830"} {
								::bt::msg -INFO "MMR read: sn: '$mmr_val' [array get arr2]"

								set sn [ifexists arr2(Data0)]
								if {$sn != "" && $sn != 0} {
									set ::settings(sn) $sn
								}

								# dupe copy, of what we receive via firmware so we can NOT let them change it if we did receive it via BLE
								set ::de1(sn) $sn

							} elseif {$mmr_id == "803818"} {
								::bt::msg -INFO "MMR read: hot_water_idle_temp: '[ifexists arr2(Data0)]'"
								set ::settings(hot_water_idle_temp) [ifexists arr2(Data0)]

								#mmr_read "espresso_warmup_timeout" "803838" "00"
							} elseif {$mmr_id == "803838"} {
								::bt::msg -INFO "MMR read: espresso_warmup_timeout: '[ifexists arr2(Data0)]'"
								set ::settings(espresso_warmup_timeout) [ifexists arr2(Data0)]
							} elseif {$mmr_id == "80383C"} {
								::bt::msg -INFO "MMR read: flow estimate multiplier: '[ifexists arr2(Data0)]' = [round_to_two_digits [expr {[ifexists arr2(Data0)] / 1000.0}]]"
								set ::settings(calibration_flow_multiplier) [round_to_two_digits [expr {[ifexists arr2(Data0)] / 1000.0}]]
							} elseif {$mmr_id == "803810"} {
								::bt::msg -INFO "MMR read: phase_1_flow_rate: '[ifexists arr2(Data0)]'"
								set ::settings(phase_1_flow_rate) [ifexists arr2(Data0)]

								if {[ifexists arr(Len)] >= 4} {
								::bt::msg -INFO "MMR read: phase_2_flow_rate: '[ifexists arr2(Data1)]'"
									set ::settings(phase_2_flow_rate) [ifexists arr2(Data1)]
								}
								if {[ifexists arr(Len)] >= 8} {
									::bt::msg -INFO "MMR read: hot_water_idle_temp: '[ifexists arr2(Data2)]'"
									set ::settings(hot_water_idle_temp) [ifexists arr2(Data2)]
								}

							} elseif {$mmr_id == "803834"} {

								::bt::msg -INFO "MMR read: heater voltage: '[ifexists arr2(Data0)]' len=[ifexists arr(Len)]"
								set ::settings(heater_voltage) [ifexists arr2(Data0)]

								catch {
									if {[ifexists ::settings(firmware_version_number)] != ""} {
										if {$::settings(firmware_version_number) >= 1142} {
											if {$::settings(heater_voltage) == 0} {
												::bt::msg -WARNING "Heater voltage is unknown, please set it"
												show_settings calibrate2
											}
										}
									}
								}

								if {[ifexists arr(Len)] >= 8} {
									::bt::msg -INFO "MMR read: espresso_warmup_timeout2: '[ifexists arr2(Data1)]'"
									set ::settings(espresso_warmup_timeout) [ifexists arr2(Data1)]

									mmr_read "phase_1_flow_rate" "803810" "02"
								}


							} elseif {$mmr_id == "800008"} {

								if {[ifexists arr(Len)] == 12} {
									# it's possibly to read all 3 MMR characteristics at once

									# CPU Board Model * 1000. eg: 1100 = 1.1
									::bt::msg -INFO "MMR read: CPU board model: '[ifexists arr2(Data0)]'"
									set ::settings(cpu_board_model) [ifexists arr2(Data0)]

									# v1.3+ Firmware Model (Unset = 0, DE1 = 1, DE1Plus = 2, DE1Pro = 3, DE1XL = 4, DE1Cafe = 5)
									::bt::msg -INFO "MMR read: machine model:  '[ifexists arr2(Data1)]'"
									set ::settings(machine_model) [ifexists arr2(Data1)]

									# CPU Board Firmware build number. (Starts at 1000 for 1.3, increments by 1 for every build)
									::bt::msg -INFO "MMR read: firmware version number: '[ifexists arr2(Data2)]'"
									set ::settings(firmware_version_number) [ifexists arr2(Data2)]

								} else {
									# CPU Board Model * 1000. eg: 1100 = 1.1
									::bt::msg -INFO "MMR read: CPU board model: '[ifexists arr2(Data0)]'"
									set ::settings(cpu_board_model) [ifexists arr2(Data0)]
								}

							} elseif {$mmr_id == "80000C"} {
								parse_binary_mmr_read_int $value arr2

								# v1.3+ Firmware Model (Unset = 0, DE1 = 1, DE1Plus = 2, DE1Pro = 3, DE1XL = 4, DE1Cafe = 5)
								::bt::msg -INFO "MMR read: machine model:  '[ifexists arr2(Data0)]'"
								set ::settings(machine_model) [ifexists arr2(Data0)]

							} elseif {$mmr_id == "800010"} {
								parse_binary_mmr_read_int $value arr2

								# CPU Board Firmware build number. (Starts at 1000 for 1.3, increments by 1 for every build)
								::bt::msg -INFO "MMR read: firmware version number: '[ifexists arr2(Data0)]'"
								set ::settings(firmware_version_number) [ifexists arr2(Data0)]

							} elseif {$mmr_id == "80382C"} {
								::bt::msg -INFO "MMR read: steam_highflow_start: '$mmr_val'"
								set ::settings(steam_highflow_start) $mmr_val
							} elseif {$mmr_id == "803874"} {
								::bt::msg -INFO "MMR read: cupwarmer_temp: '$mmr_val'"
								set ::de1(cupwarmer_temp) $mmr_val
							} elseif {$mmr_id == "80385C"} {
								::bt::msg -INFO "MMR read: steam_highflow_start: '$mmr_val'"
								set ::de1(refill_kit_detected) $mmr_val
							} elseif {$mmr_id == "8038AC"} {
								# CupWarmerMode (0=Off, 1=On). RAM only on FW side.
								::comms::msg -INFO "MMRead: cupwarmer_mode: '$mmr_val'"
								set ::de1(cupwarmer_mode) $mmr_val

							} elseif {$mmr_id == "8038B4"} {
								# MatHeaterDrivePct 0-100. Shown on the cup warmer page as "Heating - N%".
								set ::de1(mat_heater_drive) $mmr_val
								# Verify the warmer is not heating while disabled in the app.
								check_cupwarmer_not_heating_while_disabled $mmr_val

							} elseif {$mmr_id == "8038B8"} {
								# MatTempFault 0=OK, 1=OpenOrShort, 2=Runaway. Shown on the cup
								# warmer page as the NTC-disconnected warning.
								::comms::msg -INFO "MMRead: mat_temp_fault: '$mmr_val'"
								set ::de1(mat_temp_fault) $mmr_val

							} else {
							    ::bt::msg -ERROR "Uknown type of direct MMR read" \
								    [::logging::format_mmr $value]
							}

						} elseif {$cuuid eq $::de1(cuuid_01)} {
							set ::de1(last_ping) [clock seconds]
							parse_binary_version_desc $value arr2
							::bt::msg -INFO "version data received: '$data_for_log'"
							set ::de1(version) [array get arr2]

							set v [de1_version_string]

							# run stuff that depends on the BLE API version
							later_new_de1_connection_setup

							ble_queue_ack $handle $event $access $cuuid

						} elseif {$cuuid eq $::de1(cuuid_12)} {
							calibration_ble_received $value
						} elseif {$cuuid eq $::de1(cuuid_11)} {
							set ::de1(last_ping) [clock seconds]
							parse_binary_water_level $value arr2

							# compensate for the fact that we measure water level a few mm higher than the water uptake point
							set mm [expr {$arr2(Level) + $::de1(water_level_mm_correction)}]
							set ::de1(water_level) $mm

						} elseif {$cuuid eq $::de1(cuuid_09)} {
							parse_map_request $value arr2
							#
							# TODO: These messages need clarification
							#
							::bt::msg -INFO "a009: [array get arr2]"
							if {$::de1(currently_erasing_firmware) == 1 && [ifexists arr2(FWToErase)] == 0} {
								::bt::msg -NOTICE "BLE recv: finished erasing fw '[ifexists arr2(FWToMap)]'"
								set ::de1(currently_erasing_firmware) 0
							} elseif {$::de1(currently_erasing_firmware) == 1 && [ifexists arr2(FWToErase)] == 1} {
								::bt::msg -NOTICE "BLE recv: currently erasing fw '[ifexists arr2(FWToMap)]'"
							} elseif {$::de1(currently_erasing_firmware) == 0 && [ifexists arr2(FWToErase)] == 0} {
								::bt::msg -ERROR "BLE firmware find error BLE recv: [array get arr2] '[::logging::format_ble_event_payload $data]'"

								if {[ifexists arr2(FirstError1)] == [expr 0xFF] && [ifexists arr2(FirstError2)] == [expr 0xFF] && [ifexists arr2(FirstError3)] == [expr 0xFD]} {
									set ::de1(firmware_update_button_label) "Updated"
								} else {
									set ::de1(firmware_update_button_label) "Update failed"
								}
								set ::de1(currently_updating_firmware) 0

							} else {
								::bt::msg -ERROR "unknown firmware cmd ack recvied: '[::logging::format_ble_event_short $data]'"
							}
						} elseif {$cuuid eq $::de1(cuuid_0B)} {
							set ::de1(last_ping) [clock seconds]
							parse_binary_hotwater_desc $value arr2
							::bt::msg -INFO "hotwater data received: [array get arr2] ($data_for_log)"
						} elseif {$cuuid eq $::de1(cuuid_0C)} {
							set ::de1(last_ping) [clock seconds]
							parse_binary_shot_desc $value arr2
							::bt::msg -INFO "shot data received: [array get arr2] ($data_for_log)"
						} elseif {$cuuid eq $::de1(cuuid_0F)} {
							set ::de1(last_ping) [clock seconds]
							parse_binary_shotdescheader $value arr2
							::bt::msg -INFO "READ shot header success:: [array get arr2] ($data_for_log)"
						} elseif {$cuuid eq $::de1(cuuid_10)} {
							set ::de1(last_ping) [clock seconds]
							parse_binary_shotframe $value arr2
							::bt::msg -INFO "shot frame received: [array get arr2] ($data_for_log)"
						} elseif {$cuuid eq $::de1(cuuid_0E)} {
							set ::de1(last_ping) [clock seconds]
							update_de1_state $value

							ble_queue_ack $handle $event $access $cuuid

						} elseif {$cuuid eq $::de1(cuuid_decentscale_writeback)} {
							# decent scale
							#::bt::msg -INFO "Decentscale writeback received"
							parse_decent_scale_recv $value vals

						} elseif {$cuuid eq $::de1(cuuid_skale_EF81)} {
							# Atomax scale
							binary scan $value cus1cu t0 t1 t2 t3 t4 t5
							set sensorweight [expr {$t1 / 10.0}]
							::device::scale::process_weight_update $sensorweight $event_time

						} elseif {$cuuid eq $::de1(cuuid_decentscale_read)} {
							# decent scale

							#::bt::msg -INFO "Decentscale read received"
							parse_decent_scale_recv $value weightarray

							if {[ifexists weightarray(command)] == [expr 0x0F] && [ifexists weightarray(data6)] == [expr 0xFE]} {
								# tare cmd success is a msg back to us with the tare in 'command', and a byte6 of 0xFE
								::bt::msg -INFO "ACK decent scale: tare"

								return
							} elseif {[ifexists weightarray(command)] == 0xAA} {
								::bt::msg -INFO "Decentscale BUTTON $weightarray(data3) pressed ([array get weightarray])-([ifexists weightarray(data3)])"
								if { [::de1::state::current_state] == "Sleep" } {
									after 1000 decentscale_disable_lcd 0
								} else {

									if {[ifexists weightarray(data3)] == 1} {
										# button 1 "O" pressed
										::bt::msg -INFO "Decentscale TARE BUTTON pressed"
										decentscale_tare
									} elseif {[ifexists weightarray(data3)] == 2} {
										# button 2 "[]" pressed
										if {$::de1(decentscale_timer_on) == 1} {
											::bt::msg -INFO "Decentscale TIMER STOP BUTTON pressed"
											decentscale_timer_stop
										} else {
											::bt::msg -INFO "Decentscale TIMER RESET/START BUTTON pressed"
											decentscale_timer_reset
											after 500 decentscale_timer_start
										}
									}
								}
							} elseif {[ifexists weightarray(command)] == 0x0A} {
								::bt::msg -INFO "decentscale LED callback recv: [array get weightarray]"
								set ::de1(scale_fw_version) [ifexists weightarray(data6)]
								set ::de1(scale_battery_level) [ifexists weightarray(data5)]
								if {$::de1(scale_battery_level) > 100} {
									set ::de1(scale_battery_level) 100
									set ::de1(scale_usb_powered) 1
								}

								::bt::msg -INFO "decentscale battery: $::de1(scale_battery_level)"
								::bt::msg -INFO "decentscale usb powered: $::de1(scale_usb_powered)"
								::bt::msg -INFO "decentscale firmware version: $::de1(scale_fw_version)"

							} elseif {$access eq "c" && [info exists weightarray(weight)]} {
								set sensorweight [expr {$weightarray(weight) / 10.0}]
								if { ! [::device::scale::process_decentscale_weight_update \
										$handle $weightarray(command) $sensorweight $event_time] } {
									return
								}
							 	if {[info exists weightarray(timestamp)] == 1} {
									set ::de1(scale_timestamp) $weightarray(timestamp)
									#set ::de1(scale_minutes) $weightarray(minutes)
									#set ::de1(scale_seconds) $weightarray(seconds)
									#set ::de1(scale_milliseconds) $weightarray(milliseconds)
									#::bt::msg -INFO "decentscale timestamp: $::de1(scale_timestamp) - $weightarray(minutes):$weightarray(minutes):$weightarray(milliseconds) [array get weightarray]"
								}
							} else {
								::bt::msg -INFO "decentscale recv: [array get weightarray]"
							}
						} elseif {$cuuid eq $::de1(cuuid_acaia_ips_age)} {
							# acaia scale (gen 1, fw 2)
							acaia_parse_response $value
						} elseif {$cuuid eq $::de1(cuuid_varia_aku) && $::settings(scale_type) == "varia_aku"} {
      							# varia aku scale
							varia_aku_parse_response $value
						} elseif {$cuuid eq $::de1(cuuid_acaia_pyxis_status)} {
							# acaia scale (gen 2, fw 1)
							acaia_parse_response $value
						} elseif {$cuuid eq $::de1(cuuid_felicita)} {
							# felicita scale
							felicita_parse_response $value
						} elseif {$cuuid eq $::de1(cuuid_atomheart_eclair)} {
							# atomheart_eclair scale
							atomheart_eclair_parse_response $value
						} elseif {$cuuid eq $::de1(cuuid_hiroiajimmy_status)} {
							# hiroia jimmy scale
							hiroia_parse_response $value
						} elseif {$cuuid eq $::de1(cuuid_bookoo)} {
							# bookoo
							#msg -ERROR "WEIGHT $full_data_for_log"
							bookoo_parse_response $value

						} elseif {$cuuid eq $::de1(cuuid_eureka_precisa_status) && $::settings(scale_type) == "eureka_precisa"} {
							# eureka precisa scale
							eureka_precisa_parse_response $value
						} elseif {$cuuid eq $::de1(cuuid_solo_barista_status) && $::settings(scale_type) == "solo_barista"} {
							# solo barista scale
							solo_barista_parse_response $value
						} elseif {$cuuid eq $::de1(cuuid_smartchef_status) && $::settings(scale_type) == "smartchef"} {
							# smartchef scale
							smartchef_parse_response $value
						} elseif {$cuuid eq $::de1(cuuid_timemore_dot_status) && $::settings(scale_type) == "timemore_dot"} {
							# timemore dot scale
							timemore_dot_parse_response $value
							} elseif {$cuuid eq $::de1(cuuid_difluid)} {
							# difluid scale
							difluid_parse_response $value
						} elseif {$cuuid eq $::de1(cuuid_skale_EF82)} {
							set t0 {}
							#set t1 {}
							binary scan $value cucucucucucu t0 t1
							::bt::msg -INFO "Skale button pressed: $t0 : DE1 state: $::de1(state) = $::de1_num_state($::de1(state)) "

							if {$t0 == 1} {
								scale_tare
							} elseif {$t0 == 2} {
								if {$::settings(scale_button_starts_espresso) == 1} {
									 if {$::de1_num_state($::de1(state)) == "Espresso"} {
										say [translate {Stop}] $::settings(sound_button_in)
										start_idle
									} else {
										say [translate {Espresso}] $::settings(sound_button_in)
										start_espresso
									}
								}
							}

						} else {
						    ::bt::msg -ERROR "ACK unknown read from DE1" \
							    "[::logging::short_ble_uuid $cuuid]: $value_for_log"
						}

					} elseif {$access eq "w"} {
						ble_queue_ack $handle $event $access $cuuid

						if {$cuuid eq $::de1(cuuid_05)} {

						    ::bt::msg -INFO "ACK MMR read request" \
							    [::logging::format_mmr $value]

						} elseif {$cuuid eq $::de1(cuuid_10)} {
							parse_binary_shotframe $value arr3
							::bt::msg -INFO "ACK shot frame written to DE1: [array get arr3] ($data_for_log)"

							# keep track of what frames were acked as sent, so we can later make sure all were indeed acked
							lappend ::de1(shot_frames_sent) [array get arr3]
						} elseif {$cuuid eq $::de1(cuuid_11)} {
							parse_binary_water_level $value arr2
							::bt::msg -INFO "ACK water level write: [array get arr2] ($data_for_log)"
						} elseif {$cuuid eq $::de1(cuuid_decentscale_writeback)} {
							::bt::msg -INFO "ACK decentscale write back: '$value_for_log'"
						} elseif {$cuuid eq $::de1(cuuid_decentscale_write)} {
							::bt::msg -INFO "ACK decentscale write: '$value_for_log'"
						} elseif {$cuuid eq $::de1(cuuid_skale_EF80)} {
							set tare [binary decode hex "10"]
							set grams [binary decode hex "03"]
							set screenon [binary decode hex "ED"]
							set displayweight [binary decode hex "EC"]
							if {$value == $tare } {
							    ::bt::msg -INFO "ACK Skale: tare"

							} elseif {$value == $grams } {
								::bt::msg -INFO "ACK Skale: grams"
							} elseif {$value == $screenon } {
								::bt::msg -INFO "ACK Skale: screen on"
							} elseif {$value == $displayweight } {
								::bt::msg -INFO "ACK Skale: display weight"
							} elseif {$value == [binary decode hex "d0"] } {
								::bt::msg -INFO "ACK Skale: timer reset"
							} elseif {$value == [binary decode hex "d1"] } {
								::bt::msg -INFO "ACK Skale: timer stop"
							} elseif {$value == [binary decode hex "dd"] } {
								::bt::msg -INFO "ACK Skale: timer start"
							} elseif {$value == [binary decode hex "ee"] } {
								::bt::msg -INFO "ACK Skale: screen off"
							} else {
								::bt::msg -ERROR [format "Skale: write received: %s (unrecognized)" \
										      [binary encode hex $value]]
							}
						} else {
							if {$address == $::settings(bluetooth_address)} {
								if {$cuuid eq $::de1(cuuid_02)} {
									parse_state_change $value arr
									::bt::msg -INFO "ACK state change written to DE1: '[array get arr]'"
								} elseif {$cuuid eq $::de1(cuuid_06)} {
									if {$::de1(currently_erasing_firmware) == 1 && $::de1(currently_updating_firmware) == 0} {
										::bt::msg -INFO "firmware erase write ack recved: [string length $value] bytes: $value : [array get arr2]"
									} elseif {$::de1(currently_erasing_firmware) == 0 && $::de1(currently_updating_firmware) == 1} {

										::bt::msg -INFO "ACK firmware write:" \
											[::logging::format_mmr_short $value]
										firmware_upload_next
									} else {
										::bt::msg -INFO "ACK MMR write [::logging::format_mmr $value]"
									}
								} elseif {$cuuid eq $::de1(cuuid_09) && $::de1(currently_erasing_firmware) == 1} {
									::bt::msg -INFO "fw request to erase sent"
								} else {
								    ::bt::msg -INFO "ACK wrote to" \
									    [::logging::short_ble_uuid $cuuid] \
									    "of DE1: '$value_for_log'"
								}
							} elseif {$address == $::settings(scale_bluetooth_address)} {
							    ::bt::msg -INFO "ACK wrote to" \
							    [::logging::short_ble_uuid $cuuid] \
								    "of $::settings(scale_type): '$value_for_log'"
							} else {
								::bt::msg -ERROR "ACK for write to" \
									[::logging::short_ble_uuid $cuuid] \
									"of unknown device: '$value_for_log'"
							}
						}


					} else {
						::bt::msg -ERROR "weird characteristic received: [::logging::format_ble_event_short $data]"
					}

				}
			}
			service {

			}
			descriptor {

				if {$state eq "connected"} {

					if {$access eq "w"} {

					    if {$cuuid eq $::de1(cuuid_0D)} {
						::bt::msg -INFO "ACK DE1 temperature notifications: $data_for_log"

					    } elseif {$cuuid eq $::de1(cuuid_0E)} {
						::bt::msg -INFO "ACK DE1 state change notifications: $data_for_log"

					    } elseif {$cuuid eq $::de1(cuuid_12)} {
						::bt::msg -INFO "ACK DE1 calibration notifications: $data_for_log"

					    } elseif {$cuuid eq $::de1(cuuid_05)} {
						::bt::msg -INFO "ACK MMR write notifications: $data_for_log"

					    } elseif {$cuuid eq $::de1(cuuid_11)} {
						::bt::msg -INFO "ACK water level write: $data_for_log"

					    } elseif {$cuuid eq $::de1(cuuid_skale_EF81)} {
						::bt::msg -INFO "ACK Skale weight notifications: $data_for_log"

					    } elseif {$cuuid eq $::de1(cuuid_skale_EF82)} {
						::bt::msg -INFO "ACK Skale button notifications: $data_for_log"

					    } elseif {$cuuid eq $::de1(cuuid_acaia_ips_age)} {
						::bt::msg -INFO "ACK Acaia Lunar notifications: $data_for_log"

					    } elseif {$cuuid eq $::de1(cuuid_acaia_pyxis_status)} {
						::bt::msg -INFO "ACK Acaia Pyxis notifications: $data_for_log"

					    } elseif {$cuuid eq $::de1(cuuid_decentscale_read)} {
						# Was missing, so enabling Decent-scale weight notifications
						# logged a spurious ERROR ("unknown write: ... cuuid fff4")
						# on every single scale connect.
						::bt::msg -INFO "ACK Decent scale weight notifications: [::logging::format_ble_event_short $data]"
						if {$::android && [ifexists suuid] eq $::de1(suuid_decentscale)
								&& [::comms::is_cccd [ifexists duuid]]} {
							decentscale_confirm_notifications $handle [ifexists value]
						}

					    } elseif {$cuuid eq $::de1(cuuid_decentscale_writeback)} {
						::bt::msg -INFO "ACK Decent scale writeback notifications: [::logging::format_ble_event_short $data]"

					    } elseif {$cuuid eq $::de1(cuuid_13)} {
						# Was missing, so enabling BengleShotSample (0xA013)
						# notifications logged a spurious ERROR on every Bengle connect.
						::bt::msg -INFO "ACK BengleShotSample notifications: [::logging::format_ble_event_short $data]"

					    } else {
						::bt::msg -ERROR "ACK Descriptor unknown write: [::logging::format_ble_event_short $data]"
					    }

					    ble_queue_ack $handle $event $access $cuuid [ifexists duuid]

					} else {
					    ::bt::msg -ERROR "BLE unknown descriptor action; $state: ${event}: [::logging::format_ble_event_short $data]"
					}

					set run_this 0

					if {$run_this == 1} {
						set lst [ble userdata $handle]
						set cmds [unshift lst]
						ble userdata $handle $lst
						::bt::msg -DEBUG "$cmds"
						if {$cmds ne {}} {
							set cmd [lindex $cmds 0]
							set cmds [lrange $cmds 1 end]
							{*}[lindex $cmd 1]
							ble userdata $handle $cmds
						}
					}
				} else {
					#
				}

			}

			default {
				::bt::msg -ERROR "ble unknown callback $event [::logging::format_ble_event_short $data]"
			}
		}
	}
}

# john 1/15/2020 this is a bit of a hack to work around a firmware bug in 7C24F200 that has the fan turn on during sleep, if the fan threshold is set > 0
proc firmware_has_fan_sleep_bug {} {

	if {[ifexists ::settings(firmware_sha)] == "7C24F200"} {
		return 1
	}

	if {[ifexists ::settings(firmware_version_number)] != ""} {
		if {$::settings(firmware_version_number) <= 1174} {
			return 1
		}
	}

	return 0

}

proc calibration_ble_received {value} {

	#calibration_ble_received $value
	parse_binary_calibration $value arr2

	set varname ""
	if {[ifexists arr2(CalTarget)] == 0} {
		if {[ifexists arr2(CalCommand)] == 3} {
			set varname	"factory_calibration_flow"
		} else {
			set varname	"calibration_flow"
		}
	} elseif {[ifexists arr2(CalTarget)] == 1} {
		if {[ifexists arr2(CalCommand)] == 3} {
			set varname	"factory_calibration_pressure"
		} else {
			set varname	"calibration_pressure"
		}
	} elseif {[ifexists arr2(CalTarget)] == 2} {
		if {[ifexists arr2(CalCommand)] == 3} {
			set varname	"factory_calibration_temperature"
		} else {
			set varname	"calibration_temperature"
		}
	}

	set _readable [::logging::ellipsis_zeros \
			       [::logging::format_asc_bin $value]]

	if {$varname != ""} {
		# this BLE characteristic receives packets both for notifications of reads and writes, but also the real current value of the calibration setting
		if {[ifexists arr2(WriteKey)] == 0} {
			::bt::msg -INFO "ACK calibration: $varname value received: [array get arr2] ($_readable)"
			set ::de1($varname) $arr2(MeasuredVal)
		} else {
			::bt::msg -ERROR "ACK, no data, calibration:for $varname: [array get arr2] ($_readable) "
		}
	} else {
		::bt::msg -ERROR "unknown calibration data received: [array get arr2] ($_readable)"
	}

}

proc enable_de1_reconnect {} {
	::bt::msg -NOTICE "enable_de1_reconnect"
	set ::de1(disable_de1_reconnect) 1
	ble_connect_to_de1
}

proc disable_de1_reconnect {} {
	::bt::msg -NOTICE "disable_de1_reconnect"
	set ::de1(disable_de1_reconnect) 1
}

proc scanning_state_text {} {
	if {$::scanning == 1} {
		return [translate "Searching"]
	}

	if {$::currently_connecting_de1_handle != 0} {
		return [translate "Connecting"]
	}

	if {[expr {$::de1(connect_time) + 5}] > [clock seconds]} {
		return [translate "Connected"]
	}

	#return [translate "Tap to select"]
	if {[ifexists ::de1_needs_to_be_selected] == 1 || [ifexists ::peripheral_needs_to_be_selected] == 1} {
		return [translate "Tap to select"]
	}

	return [translate "Search"]
}

# Android: BLE scanning requires BLUETOOTH_SCAN (Android 12+) / ACCESS_FINE_LOCATION.
# Returns the list of scan-critical permissions the user has NOT granted (empty on
# non-Android, or when all are granted).
proc android_scan_permission_missing {} {
	if {!$::android} { return {} }
	set missing {}
	foreach perm [android_permissions_needed scan] {
		catch { if {[borg checkpermission $perm] != 1} { lappend missing $perm } }
	}
	return $missing
}

proc scanning_restart {} {
	::bt::msg -NOTICE scanning_restart
	if {$::android && [lindex $::scale_scan_handoff 2] eq "stalled"} {
		set scanner [lindex $::scale_scan_handoff 0]
		if {$scanner eq $::ble_scanner} {
			if {[catch {ble close $scanner} message]} {
				::bt::msg -WARNING "Could not retire BLE scanner: $message"
				return
			}
			set ::ble_scanner {}
			set ::scanning 0
		}
		set ::scale_scan_handoff {}
	}
	if {$::android && $::scale_scan_handoff ne {}} {
		return
	}
	# AndroWish sends no idle event if the scan never started (e.g. Bluetooth was off).
	if {$::scanning == 1 && (!$::android || ![ble_scanner_is_idle $::ble_scanner])} {
		return
	}

	# Show the "Searching" state immediately. The USB-serial enumeration below
	# actively probes each port (open + arm + wait) and can take a few seconds; run
	# inline it blocks the event loop and the Search button looks hung with no
	# feedback. Set the scanning flag NOW and defer the probe (below) so the
	# "Searching" label paints on the next event-loop pass, before the probe runs.
	set ::scanning 1

	# Android: a BLE scan needs BLUETOOTH_SCAN + BLUETOOTH_CONNECT (12+) and
	# location. Ask for whatever is missing in one combined prompt; if the user
	# grants it, carry on and scan. If it is still missing (denied, and Android 12+
	# no longer re-prompts), explain how to fix it and DON'T scan: a scan without
	# BLUETOOTH_CONNECT crashes the app (the scan callback reads device names).
	# Non-Android returns early (android_scan_permission_missing is empty), so
	# this is a no-op everywhere else.
	set missing [android_scan_permission_missing]
	if {[llength $missing] > 0} {
		::bt::msg -NOTICE "scanning_restart: asking for missing Android permissions: $missing"
		set missing [android_request_permissions $missing]
	}
	if {[llength $missing] > 0} {
		::bt::msg -WARNING "scanning_restart: not scanning, Android permissions still missing: $missing"
		catch { popup [subst {[translate "Decent needs the Nearby devices / Location permission to find your DE1 over Bluetooth. Please enable it in Android Settings, Apps, Decent, Permissions, then tap Search again."]}] }
		set ::scanning 0
		return
	}
	if {!$::has_bluetooth} {

		# No BLE scanner available (was: "not Android and no ble command", which is
		# exactly !has_bluetooth): insert enough dummy devices to overfill the list,
		# to test whether scroll bars are working
		set ::de1_device_list [list [dict create address "12:32:16:18:90" name "ble3" type "ble"] [dict create address "10.1.1.20" name "wifi1" type "wifi"] [dict create address "12:32:56:78:91" name "dummy_ble2" type "ble"] [dict create address "12:32:56:78:92" name "dummy_ble3" type "ble"] [dict create address "ttyS0" name "dummy_usb" type "usb"] [dict create address "192.168.0.1" name "dummy_wifi2" type "wifi"]]
		set ::peripheral_device_list [list [dict create address "51:32:56:78:90" name "ACAIAxxx" connectiontype "ble" devicetype "scale" devicefamily "acaiascale"] [dict create address "12:32:56:78:93" name "Dummy123" connectiontype "ble" devicetype "scale" devicefamily "unknown"] ]

		# Defer the (blocking) USB probe so "Searching" paints first.
		after 100 {
			catch { add_usb_devices_to_list }
			catch { add_usb_scales_to_list }
			catch { fill_peripheral_listbox }
			catch { fill_ble_listbox }
		}
		after 3000 { set scanning 0 }
		return
	} else {
		# A real BLE scanner runs below; also enumerate USB-C serial DE1s and
		# scales. That probe is synchronous and can take a few seconds, so defer it
		# to the next event-loop pass -- run inline it blocks the "Searching" repaint.
		after 100 {
			catch { add_usb_devices_to_list }
			catch { add_usb_scales_to_list }
			catch { fill_ble_listbox }
		}
		# only scan for a few seconds
		after 10000 { stop_scanner }
	}

	::bt::msg -NOTICE "Starting ble_scanner from ::scanning_restart"

	if {$::ble_scanner == ""} {
		set ::ble_scanner [ble scanner de1_ble_handler]
	}

	ble start $::ble_scanner
}

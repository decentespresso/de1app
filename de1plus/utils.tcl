package provide de1_utils 1.1

package require de1_logging 1.0
package require de1_metadata 1.0

package require struct::set  

proc setup_environment {} {
	global android
	global undroid
	global settings
	global fontm

	# Set DUI settings from the app stored settings
	foreach s {default_font_calibration use_finger_down_for_tap disable_long_press timer_interval enable_spoken_prompts 
			speaking_pitch speaking_rate } {
		if { [info exists settings($s)] } {
			dui config $s $settings($s)
		}
	}
	dui config language [language]
	dui font add_dirs "[homedir]/fonts/"	
	dui config preload_images $::settings(preload_all_page_images)
	dui sound set button_in "[homedir]/sounds/KeypressStandard_120.ogg" \
		button_out "[homedir]/sounds/KeypressDelete_120.ogg" \
		page_change "[homedir]/sounds/KeypressDelete_120.ogg"
	
	dui init $settings(screen_size_width) $settings(screen_size_height) $settings(orientation) [ifexists ::de1(fresh_install) 0]
	
	# Do this after dui init, so if the same image is on the current skin and in default, the one in the skin directory takes precedence
	dui image add_dirs "[homedir]/skins/default/"

	source "bluetooth.tcl"
	
	# Configure actions on specific pages (this was previously hardcoded on page_display_change, and should be moved 
	# later to the part of the GUI that builds those pages).
	dui page add_action off load ::off_page_onload
	dui page add_action saver load ::saver_page_onload
	dui page add_action {} load ::adjust_machine_nextpage
	dui page add_action {} load ::page_onload
	# Wire the espresso-machine simulator's playback updater on EVERY OS -- it
	# self-guards via espresso_simulation_active (runs only when no BLE/USB machine
	# is configured), so on first run the simulation works on desktop, Android and
	# iPad alike. (Was gated to non-Android; that blocked the sim on tablets.)
	dui page add_action {} update_vars ::set_dummy_espresso_vars
	
	# only calculate the tablet's dimensions once, then save it in settings for a faster app startup
	set ::screen_size_width [dui cget screen_size_width]
	set ::screen_size_height [dui cget screen_size_height]
	if { $settings(screen_size_width) != $::screen_size_width || $settings(screen_size_height) != $::screen_size_height } {
		set settings(screen_size_width) $::screen_size_width
		set settings(screen_size_height) $::screen_size_height
		save_settings
#	}
	# Enrique: This shouldn't be necessary anymore but still the $::rescale_*_ratio vars are used in a couple of procs
	if { ![file exists "skins/default/${::screen_size_width}x${::screen_size_height}"] } {
		set ::rescale_images_x_ratio [expr {$::screen_size_height / $::dui::_base_screen_height}]
		set ::rescale_images_y_ratio [expr {$::screen_size_width / $::dui::_base_screen_width}]
	}


	# Re-store what are now DUI namespace variables into the original global variables to ensure backwards-compatibility
	# with existing code, until all code is migrated.
	set ::globals(listbox_global_width_multiplier) [dui cget listbox_global_width_multiplier]
	set ::globals(listbox_length_multiplier) [dui cget listbox_length_multiplier] 
	set ::globals(entry_length_multiplier) [dui cget entry_length_multiplier]
	set fontm [dui cget fontm]
	#set ::fontw [dui cget fontw]
	
	# Create hardcoded fonts used in default and Insight skins. These should be replaced by DUI aspects in the future,
	# but are left at the moment to guarantee backwards-compatibility.
	set helvetica_font [dui aspect get dtext font_family -theme default]
	set helvetica_bold_font [dui aspect get dtext font_family -theme default -style bold]
	set global_font_name [dui aspect get dtext font_family -theme default -style global]
	set global_font_size [dui aspect get dtext font_size -theme default -style global]
	set fontawesome_brands [dui aspect get symbol font_family -theme default -style brands]
		
	if {$android == 1 || $undroid == 1} {
        font create Fontawesome_brands_11 -family $fontawesome_brands -size [expr {int($fontm * 20)}]

        font create global_font -family $global_font_name -size [expr {int($fontm * $global_font_size)}] 

        font create Helv_12_bold -family $helvetica_bold_font -size [expr {int($fontm * 22)}] 
        font create Helv_12 -family $helvetica_font -size [expr {int($fontm * 22)}] 
        font create Helv_11_bold -family $helvetica_bold_font -size [expr {int($fontm * 20)}] 
        font create Helv_11 -family $helvetica_font -size [expr {int($fontm * 20)}] 
        font create Helv_10_bold -family $helvetica_bold_font -size [expr {int($fontm * 19)}] 
        font create Helv_10 -family $helvetica_font -size [expr {int($fontm * 19)}] 
        font create Helv_1 -family $helvetica_font -size 1
        font create Helv_4 -family $helvetica_font -size [expr {int($fontm * 8)}]
        font create Helv_5 -family $helvetica_font -size [expr {int($fontm * 10)}]
        font create Helv_6 -family $helvetica_font -size [expr {int($fontm * 12)}]
        font create Helv_6_bold -family $helvetica_bold_font -size [expr {int($fontm * 12)}]
        font create Helv_7 -family $helvetica_font -size [expr {int($fontm * 14)}]
        font create Helv_7_bold -family $helvetica_bold_font -size [expr {int($fontm * 14)}]
        font create Helv_8 -family $helvetica_font -size [expr {int($fontm * 16)}]
        font create Helv_8_bold -family $helvetica_bold_font -size [expr {int($fontm * 16)}]
        
        font create Helv_9 -family $helvetica_font -size [expr {int($fontm * 18)}]
        font create Helv_9_bold -family $helvetica_bold_font -size [expr {int($fontm * 18)}] 
        font create Helv_15 -family $helvetica_font -size [expr {int($fontm * 24)}] 
        font create Helv_15_bold -family $helvetica_bold_font -size [expr {int($fontm * 24)}] 
        font create Helv_16_bold -family $helvetica_bold_font -size [expr {int($fontm * 27)}] 
        font create Helv_17_bold -family $helvetica_bold_font -size [expr {int($fontm * 30)}] 
        font create Helv_18_bold -family $helvetica_bold_font -size [expr {int($fontm * 32)}] 
        font create Helv_19_bold -family $helvetica_bold_font -size [expr {int($fontm * 35)}] 
        font create Helv_20_bold -family $helvetica_bold_font -size [expr {int($fontm * 37)}]
        font create Helv_30_bold -family $helvetica_bold_font -size [expr {int($fontm * 54)}]
        font create Helv_30 -family $helvetica_font -size [expr {int($fontm * 56)}]				
	} else {
		set regularfont $helvetica_font
		set boldfont $helvetica_bold_font
		font create Fontawesome_brands_11 -family $fontawesome_brands -size [expr {int($fontm * 25)}]
		
		font create global_font -family $global_font_name  -size [expr {int($fontm * 23)}] 
				
		set regularfont $helvetica_font
		set boldfont $helvetica_bold_font
        font create Helv_1 -family $regularfont -size 1
        font create Helv_4 -family $regularfont -size 10
        font create Helv_5 -family $regularfont -size 12
        font create Helv_6 -family $regularfont -size [expr {int($fontm * 14)}]
        font create Helv_6_bold -family $boldfont -size [expr {int($fontm * 14)}]
        font create Helv_7 -family $regularfont -size [expr {int($fontm * 16)}]
        font create Helv_7_bold -family $boldfont -size [expr {int($fontm * 16)}]
        font create Helv_8 -family $regularfont -size [expr {int($fontm * 19)}]
        font create Helv_8_bold_underline -family $boldfont -size [expr {int($fontm * 19)}] -underline 1
        font create Helv_8_bold -family $boldfont -size [expr {int($fontm * 19)}]
        font create Helv_9 -family $regularfont -size [expr {int($fontm * 23)}]
        font create Helv_9_bold -family $boldfont -size [expr {int($fontm * 21)}]
        font create Helv_10 -family $regularfont -size [expr {int($fontm * 23)}]
        font create Helv_10_bold -family $boldfont -size [expr {int($fontm * 23)}]
        font create Helv_11 -family $regularfont -size [expr {int($fontm * 25)}]
        font create Helv_11_bold -family $boldfont -size [expr {int($fontm * 25)}]
        font create Helv_12 -family $regularfont -size [expr {int($fontm * 27)}]
        font create Helv_12_bold -family $boldfont -size [expr {int($fontm * 30)}]
        font create Helv_15 -family $regularfont -size [expr {int($fontm * 30)}]
        font create Helv_15_bold -family $boldfont -size [expr {int($fontm * 30)}]
        font create Helv_16_bold -family $boldfont -size [expr {int($fontm * 33)}]
        font create Helv_17_bold -family $boldfont -size [expr {int($fontm * 37)}]
        font create Helv_18_bold -family $boldfont -size [expr {int($fontm * 40)}]
        font create Helv_19_bold -family $boldfont -size [expr {int($fontm * 45)}]
        font create Helv_20_bold -family $boldfont -size [expr {int($fontm * 48)}]
        font create Helv_30_bold -family $boldfont -size [expr {int($fontm * 69)}]
        font create Helv_30 -family $regularfont -size [expr {int($fontm * 72)}]
	}
	
	metadata init
	source "app_metadata.tcl"
	init_app_metadata
			
	after 60000 schedule_minute_task

	return
	
}


proc off_page_onload { page_to_hide page_to_show } {
	if {$page_to_hide == "sleep" && $page_to_show == "off"} {
		msg [namespace current] "discarding intermediate sleep/off state msg"
		return 0 
	}	
}

proc saver_page_onload { page_to_hide page_to_show } {
	if {[ifexists ::exit_app_on_sleep] == 1} {
		# We are QUITTING (the DE1 was put to sleep as part of app_exit), not entering
		# the screensaver -- so do NOT dim the screen. On iOS `borg brightness` is
		# applied ASYNChronously and close_all_ble_and_exit calls _exit() moments later:
		# a dim dispatched here gets flushed while the BLE teardown spins the run loop,
		# but the restore dispatched right before _exit does not -- so dimming here would
		# leave the iPad dark after the app is gone (the reported "screen dim on exit"
		# bug). Instead RESTORE the startup brightness now, before the teardown, so the
		# async set has time to take effect. close_all_ble_and_exit restores again too.
		exit_trace "saver_page_onload: exit_app_on_sleep=1 -> restore brightness (-1) + close_all_ble_and_exit"
		get_set_tablet_brightness -1
		close_all_ble_and_exit
	} else {
		if {$::settings(screen_saver_change_interval) == 0} {
			# black screen saver
			display_brightness 0
		} else {
			display_brightness $::settings(saver_brightness)
		}
		borg systemui $::android_full_screen_flags 
	}
}


proc page_onload { page_to_hide page_to_show } {
	if {$page_to_show ne "saver" } {
		display_brightness $::settings(app_brightness)
	}
	
	if {$::settings(stress_test) == 1 && $::de1_num_state($::de1(state)) == "Idle" && [info exists ::idle_next_step] == 1} {		
		msg "Doing next stress test step: '$::idle_next_step '"
		set todo $::idle_next_step 
		unset -nocomplain ::idle_next_step 
		eval $todo
	}
}


proc check_if_battery_low_and_give_message {} {
    if {[battery_percent] < 5 && $::android == 1} {
        info_page [subst {[translate "We noticed that your battery power is very low."]\n\n[translate "Maybe you are turning your DE1 off using the power switch on the back?"]\n\n[translate "If so, that prevents the tablet from charging."]\n\n[translate "Instead, put the DE1 to sleep by tapping the power icon in the App."]}] [translate "Ok"]
    }
}

proc battery_percent {} {

    array set powerinfo [sdltk powerinfo]
    set percent [ifexists powerinfo(percent)]
    # sdltk/SDL_GetPowerInfo reports the charge as -1 when it cannot determine it, and
    # omits the key (-> "") when there is no battery info at all. Both mean UNKNOWN, not
    # empty. On the iOS9/armv7 SDL build `sdltk powerinfo` returns "percent -1"
    # intermittently even while "state charged" (verified on an iPad mini 1, 2026-08-13:
    # consecutive reads alternated 100 and -1). A bare -1 flowed straight into
    # check_battery_low, where -1 < battery_very_low_trigger dimmed the screen to
    # battery_very_low_brightness -- the screen went dim on a tap after a >5s pause (a
    # fresh idle read happening to return -1), which the user saw as random dimming.
    # Treat any non-integer or negative reading as full so the low-battery auto-dim only
    # ever fires on a real, positive low percentage.
    if {![string is integer -strict $percent] || $percent < 0} {
        set percent 100
    }

    return $percent
}

proc battery_state {} {

    array set powerinfo [sdltk powerinfo]
    set state [ifexists powerinfo(state)]
    if {$state == ""} {
        set state "~"
    }

    return $state
}

proc check_battery_charger {} {

    set percent [battery_percent]

    # Only log when the reading actually changes. This proc runs on a timer, so
    # logging every pass floods log.txt with identical "100 %" lines; we only
    # need to know when the battery level or the smart-charging setting moves.
    set battery_snapshot "$percent|$::settings(smart_battery_charging)"
    if {![info exists ::last_battery_log] || $::last_battery_log ne $battery_snapshot} {
        set ::last_battery_log $battery_snapshot
        msg -INFO "Battery percent is: $percent %, smart charging = $::settings(smart_battery_charging)"
    }

    #####################

	if {$::settings(smart_battery_charging) == 1} {
	    # keep battery charged between 55% and 65%
		set bottom 55
		set top 65

	} elseif {$::settings(smart_battery_charging) == 2} {
	    # keep battery charged between 90% to 95% when the machine is being used
		set bottom 90
		set top 95

		# let battery discharge down to 15% if screen saver is on
		# don't cycle the power as often if currently on the screen saver
		if {$::de1(current_context) == "sleep" || $::de1(current_context) == "saver"} {
			set bottom 15
		}
	}

	if {$::settings(smart_battery_charging) == 1 || $::settings(smart_battery_charging) == 2} {

	    if {$percent <= $bottom} {
			# turn USB charger on
			set_usb_charger_on 1

			# indicate that usb should be kept on, we are now charging
			set ::de1(battery_discharging) 0

	    } elseif {$percent >= $top} {
			# turn USB charger off
			set_usb_charger_on 0

			# indicate that usb should be kept off until we reach under 55%, as we're now discharging
			set ::de1(battery_discharging) 1

	    } elseif {$::de1(battery_discharging) == 1} {
    		# if we're currently discharging, then tell the DE1 to keep USB power off
	    	# send a "usb charger off" message regularly, to keep it off, otherwise a de1 ten minute timeout turns it back on
			set_usb_charger_on 0
		} else {
			# we're in a charging cycle, so send a reminder to DE1 to have the charger on.
			# this isn't strictly needed, except to hand a unlikely case where the charger=on command was sent to the de1 by the app, but bluetooth connection was temporarily bad, and so the de1 didn't receive the message
			set_usb_charger_on 1
		}
    } else {
		set_usb_charger_on 1
    }

}

# dim the screen automaticaly if the battery is low
proc check_battery_low {brightness_to_use} {

    if {$::settings(dim_screen_when_battery_low) == 0} {
    	# if this feature is disabled, skip
    	return $brightness_to_use
    }

	#puts check_battery_low

    set current_brightness [get_set_tablet_brightness]
    if {$current_brightness == ""} {
        set current_brightness 100
    } else {
        set current_brightness [expr {abs($current_brightness)}]
    }

    
    set percent [battery_percent]

    #####################

    if {$percent < $::settings(battery_very_low_trigger_v2)} {
        if {$current_brightness > $::settings(battery_very_low_brightness)} {
            get_set_tablet_brightness $::settings(battery_very_low_brightness)
            msg -WARNING "Battery is very low ($percent < $::settings(battery_very_low_trigger_v2)) so lowering screen to $::settings(battery_very_low_brightness)"
        }
        if {$brightness_to_use > $::settings(battery_very_low_brightness)} {
            return $::settings(battery_very_low_brightness)
        }
    } elseif {$percent < $::settings(battery_low_trigger_v2)} {
        if {$current_brightness > $::settings(battery_low_brightness)} {
            get_set_tablet_brightness $::settings(battery_low_brightness)
            msg -WARNING "Battery is low ($percent < $::settings(battery_low_trigger_v2)) so lowering screen to $::settings(battery_low_brightness)"
        }
        if {$brightness_to_use > $::settings(battery_low_brightness)} {
            return $::settings(battery_low_brightness)
        }
        #return $brightness_to_use
    } elseif {$percent < $::settings(battery_medium_trigger_v2)} {
        if {$current_brightness > $::settings(battery_medium_brightness)} {
            get_set_tablet_brightness $::settings(battery_medium_brightness)
            msg -NOTICE "Battery is medium ($percent < $::settings(battery_medium_trigger_v2)) so lowering screen to $::settings(battery_medium_brightness)"
        }
        if {$brightness_to_use > $::settings(battery_medium_brightness)} {
            return $::settings(battery_medium_brightness)
        }
        #return $brightness_to_use
    }

    return $brightness_to_use
}

proc schedule_minute_task {} {
    catch {
    	check_battery_charger
    }
    catch {
	    check_battery_low $::settings(app_brightness)
	}
    after 60000 schedule_minute_task

}


proc reverse_array {arrname} {
    upvar $arrname arr
    foreach {k v} [array get arr] {
        set newarr($v) $k
    }
    return [array get newarr]
}

# name the procs in the stack
proc stackprocs {} {

    set stack {}
    for {set i 1} {$i < [info level]} {incr i} {
        set lvl [info level -$i]
        set pname [lindex $lvl 0]
        lappend stack $pname
        #foreach value [lrange $lvl 1 end] arg [info args $pname] {
        #    if {$value eq ""} {
        #        info default $pname $arg value
        #    }
        #    append stack " $arg='$value'"
        #}
        #append stack \n
    }
    return $stack
}

proc stacktrace {args} {

	set label_args [expr { "-label_args" in $args }]

	# Original code apparently from https://wiki.tcl-lang.org/page/List+the+call+stack
	# Notes there suggest that there are also problems with namespaces with the implementation
	# (This concern is not resolved at this time)

	set stack "Stack trace:\n"

	for {set i 1} {$i < [info level]} {incr i} {

		set level [info level -$i]
		set frame [info frame -$i]

		append stack [string repeat " " $i]

		if { ! $label_args } {

			append stack $level

		} else {
			set pname [lindex $lvl 0]
			if { [info proc $pname] } {
				append stack $pname
				foreach value [lrange $lvl 1 end] arg [info args $pname] {
					catch {
						if {$value eq ""} {
							info default $pname $arg value
						}
						append stack " $arg='$value'"
					}
				}

			} else {

				append stack $lvl
			}
		}
		append stack \n
	}
	return $stack
}

proc random_saver_file {} {


    if {[info exists ::saver_files_cache] != 1} {
        set ::saver_files_cache {}
 
        set savers {}
        catch {
            set savers [glob -nocomplain "[saver_directory]/${::screen_size_width}x${::screen_size_height}/*.jpg"]
        }


        if {$savers == ""} {
            catch {
                file mkdir "[saver_directory]/${::screen_size_width}x${::screen_size_height}/"
            }

            set rescale_images_x_ratio [expr {$::screen_size_height / 1600.0}]
            set rescale_images_y_ratio [expr {$::screen_size_width / 2560.0}]

            foreach fn [glob -nocomplain "[saver_directory]/2560x1600/*.jpg"] {
                popup [subst {[translate_toast "Resizing image"]\n\n[file tail $fn]}]
                borg spinner on
                msg -DEBUG "random_saver_file image create photo saver -file $fn"
                image create photo saver -file $fn
                photoscale saver $rescale_images_y_ratio $rescale_images_x_ratio

                set resized_filename "[saver_directory]/${::screen_size_width}x${::screen_size_height}/[file tail $fn]"
                msg -DEBUG  "saving resized image to: $resized_filename"
                borg spinner off

                saver write $resized_filename   -format {jpeg -quality 50}
            }
        }

	set saver_path "[saver_directory]/${::screen_size_width}x${::screen_size_height}/"
        set ::saver_files_cache [glob -nocomplain -path $saver_path {*.[Jj][Pp][Gg]}]

         if {$::settings(screen_saver_change_interval) == 0} {
            # remove all other savers if we are only showing the black one
            set ::saver_files_cache [glob -nocomplain "[saver_directory]/${::screen_size_width}x${::screen_size_height}/black_saver.jpg"]

        } else {
            # remove the black saver if we are not needing it
            set ::saver_files_cache [lsearch -inline -all -not -exact $::saver_files_cache "[saver_directory]/${::screen_size_width}x${::screen_size_height}/black_saver.jpg"]
        }
    }
    return [random_pick $::saver_files_cache]

}

proc tcl_introspection {} {

    catch {
        set txt ""

        append txt "Commands available: [llength [info commands]]\nInstructions run: [info cmdcount]\nGlobals: [llength [info globals]]\nProcs: [llength [info procs]]\nAfter commands: [llength [after info]]\n"

        set show_after_command_detail 0
        if {$show_after_command_detail == 1} {
            set acnt 0
            foreach a [after info] {
                incr acnt
                append txt "$acnt -  [after info $a]\n"
            }
        }

        append txt "Canvas objects: [llength [.can find all]]\n"
        append txt "Images loaded: [llength [image names]]\n"
        append txt "BLE queue: [llength $::de1(cmdstack)]\n"

        set show_image_detail 0
        if {$show_image_detail == 1} {
            set cnt 0
            foreach i [image names] {
                append txt "[incr cnt]. $i [image height $i]x[image width $i] in use:[image inuse $i]\n"
            }
            append txt \n
        }


        set vs [vector names]
        append txt "Vectors: [llength $vs]"
        set total 0
        foreach v $vs {
            set sz [$v length]
            set total [expr {$total + $sz}]
        }
        append txt "\nTOTAL vector length: $total bytes\n"



        set globs [info globals] 
        append txt "Globals [llength $globs]:\n"
        set txt2 ""
        set total 0
        set cnt 0
        foreach g $globs {
            if {[array exists $g] == 1} {   
                set sz [string length [array get $g]]
                if {$sz > 100} {
                    append txt "[incr cnt]. array $g : $sz\n"
                }
                set total [expr {$total + $sz}]
            } else {
                set sz [string length $g]
                if {$sz > 100} {
                    append txt "[incr cnt]. string $g : $sz\n"
                }
                set total [expr {$total + $sz}]
            }

        }
        append txt "TOTAL global variable memory used: $total bytes\n\n"

		if {$::enable_profiling == 1} {

			# this loads the overall app info
			append txt [profilerdata]

			# this gives you profiled run information about individual functions
			# feel free to change these to those you are investigating
			append txt [profilerdata ::load_skin]
			append txt [profilerdata ::add_de1_text]
			append txt [profilerdata ::add_de1_variable]
			append txt [profilerdata ::de1_ble_handler]
			append txt [profilerdata ::device::scale::process_weight_update]
		}

        msg -DEBUG $txt
    }

    after [expr {60 * 60 * 1000}] tcl_introspection
    #after [expr {1000}] tcl_introspection
}

proc add_commas_to_number { number } {
	regsub -all \\d(?=(\\d{3})+([regexp -inline {\.\d*$} $number]$)) $number {\0,}
}

proc array_keys_decr_sorted_by_number_val {arrname {sort_order -decreasing}} {
	upvar $arrname arr
	foreach k [array names arr] {
		#puts " $arr($k) "
		set k2 "[format {"%0.12i"} $arr($k)] $k"
		#puts "k2: $k2"
		set t($k2) $k
	}
	
	set toreturn {}
	foreach k [lsort -dictionary $sort_order [array names t]] {
		set v $t($k)
		lappend toreturn $v
	}
	return $toreturn
}



proc random_splash_file {} {
    if {[info exists ::splash_files_cache] != 1} {

        set ::splash_files_cache {}
 
        set savers {}
        catch {
            set savers [glob -nocomplain "[splash_directory]/${::screen_size_width}x${::screen_size_height}/*.jpg"]
        }
        if {$savers == ""} {
            catch {
                file mkdir "[splash_directory]/${::screen_size_width}x${::screen_size_height}/"
            }

            set rescale_images_x_ratio [expr {$::screen_size_height / 1600.0}]
            set rescale_images_y_ratio [expr {$::screen_size_width / 2560.0}]

            foreach fn [glob -nocomplain "[splash_directory]/2560x1600/*.jpg"] {
                popup [subst {[translate_toast "Resizing image"]\n\n[file tail $fn]}]
                borg spinner on
                msg -DEBUG "random_splash_file image create photo saver -file $fn"
                image create photo saver -file $fn
                photoscale saver $rescale_images_y_ratio $rescale_images_x_ratio

                set resized_filename "[splash_directory]/${::screen_size_width}x${::screen_size_height}/[file tail $fn]"
                msg -DEBUG "saving resized image to: $resized_filename"
                borg spinner off
                saver write $resized_filename   -format {jpeg -quality 50}
            }
            
        }

        set ::splash_files_cache [glob -nocomplain "[splash_directory]/${::screen_size_width}x${::screen_size_height}/*.jpg"]
    }
    return [random_pick $::splash_files_cache]

}

proc random_splash_file_obs {} {
    if {[info exists ::splash_files_cache] != 1} {
	msg -DEBUG "building splash_files_cache"
        set ::splash_files_cache {}
        if {[file exists "[splash_directory]/${::screen_size_width}x${::screen_size_height}/"] == 1} {
            set files [glob -nocomplain "[splash_directory]/${::screen_size_width}x${::screen_size_height}/*.jpg"]
        } else {
            set files [glob -nocomplain "[splash_directory]/2560x1600/*.jpg"]
        }

        borg spinner on
        foreach file $files {
            if {[string first $file resized] == -1} {
                lappend ::splash_files_cache $file
            }
        }
        borg spinner off
        msg -INFO "savers: $::splash_files_cache"

    }

    return [random_pick $::splash_files_cache]

}

proc language {} {
    global current_language

    if {[ifexists ::settings(language)] != "--" && [ifexists ::settings(language)] != ""} {
        return [ifexists ::settings(language)]
    } 


    if {$::android != 1} {
        # on non-android OS, we don't know the system language so use english if nothing else is set
        return "en"
    }

    # otherwise use the Android system language, if we can

    # the UI language for Decent Espresso is set as the UI language that Android is currently operating in
    if {[info exists current_language] == 0} {
        array set loc [borg locale]

        set current_language $loc(language)
        if {$loc(language) == "zh"} {
            # chinese traditional vs simplified is only differentiated by the country associated with it
            if {$loc(country) == "TW"} {
                set current_language "zh-hant"
            } else {
                set current_language "zh-hans"
            }
        } elseif {$loc(language) == "ko"} {
            # not sure why Android deviates from KR standard for korean
            set current_language "kr"
        }

    }

    return $current_language
}

proc translation_langs {} {
    set l {}
    foreach {k v} [translation_langs_array] {
        lappend l $k
    }
    return $l
}

# from wikipedia https://en.wikipedia.org/wiki/List_of_ISO_639-2_codes
# converted UTF8 chars to unicode with http://ratfactor.com/utf-8-to-unicode to avoid problems with this source being loaded on Windows (where UTF8 is not the default).
# new url: https://mothereff.in/js-escapes
# note that "Arabic" is the descriptor for that language because can make the correct arabic text render with this same font.
proc translation_langs_array {} {
    return [list \
        en English \
        kr "\uD55C\uAD6D\uC5B4" \
        fr "\u0066\u0072\u0061\u006E\u00E7\u0061\u0069\u0073" \
        ca Catalan \
        de Deutsch \
        de-ch Schwiizerd\u00FCtsch \
        de-oe "\u00D6sterreichisch" \
        it italiano \
        ar "Arabic" \
        da "dansk" \
        sv "svenska" \
        no "Nynorsk" \
        he "\u05EA\u05D9\u05E8\u05D1\u05E2" \
        es "\u0065\u0073\u0070\u0061\u00F1\u006F\u006C" \
        pt "\u0070\u006F\u0072\u0074\u0075\u0067\u0075\u00EA\u0073" \
        pl "\u004A\u119\u007A\u0079\u006B\u0020\u0070\u006F\u006C\u0073\u006B\u0069" \
        fi "suomen kieli" \
        zh-hans "\u7C21\u9AD4" \
        zh-hant "\u7E41\u9AD4" \
        th "\uE20\uE32\uE29\uE32\uE44\uE17\uE22" \
        jp "\u65E5\u672C\u8A9E" \
        el "\u39D\u3AD\u3B1\u0020\u395\u3BB\u3BB\u3B7\u3BD\u3B9\u3BA\u3AC" \
        sk "\u0073\u006C\u006F\u0076\u0065\u006E\u10D\u0069\u006E\u0061" \
        cs "\u10D\u0065\u161\u0074\u0069\u006E\u0061" \
        hu "magyar nyelv" \
        tr "\u0054\u00FC\u0072\u006B\u00E7\u0065" \
        ro "\u006C\u0069\u006D\u0062\u0061\u0020\u0072\u006F\u006D\u00E2\u006E\u103" \
        hi "\u939\u93F\u928\u94D\u926\u940" \
        nl "Nederlands" \
        ru "русский" 
    ]
}



proc popup {msg} {

	# complaints that some android themes use a black background theme, so these toast messages were not visible.  Reverting to using native toast messages based on the OS themes.
	borg toast $msg 1
	return
	
	if {$::app::build_timestamp > 1714054164} {
		# newer Androwish support HTML toasts, force them to be black to work around some tablets having incorrect toast colors
		if {[catch {
			borg toast "<b><font color='#000000'>$msg" 1 1
		} err] != 0} {
			borg toast $msg 1
		}
	} else {
		borg toast $msg 1
	}	
}

proc translate_toast {english} {
	return [translate $english 1]
}

proc translate {english {istoast 0} } {

    if {$english == ""} { 
        return "" 
    }

    if {[language] == "en"} {
        return $english
    }

    global translation

    if {[info exists translation($english)] == 1} {
        # this word has been translated
        array set available $translation($english)
        if {[info exists available([language])] == 1} {
            # this word has been translated into the desired non-english language

            if {[ifexists available([language])] != ""} {

            	if {$istoast == 1} {
            		# if this is a toast (a popup message) on Android, then we don't reverse the Left-to-Right languages
            		# but we do reverse it if it's not a toast

				} else {
					# reverse text for right-to-left languages

	                # if the translated version of the English is NOT blank, return it
	                if {[language] == "ar" && ($::some_droid)} {
	                    # use the "arb" column on Android/Undroid because they do not correctly right-to-left text like OSX does
	                    if {[ifexists available(arb)] != ""} {
	                        return $available(arb)
	                    }
	                }

	                if {[language] == "he" && ($::some_droid)} {
	                    # use the "heb" column on Android/Undroid because they do not correctly right-to-left text like OSX does
	                    if {[ifexists available(heb)] != ""} {
	                        return $available(heb)
	                    }
	                }
	            }

                return $available([language])
            } else {
                # if the translation is blank, show the English instead
                return $english
            }
        }
    } 

    # if no translation found, return the english text
    if {$::android != 1} {
        if {[info exists ::already_shown_trans($english)] != 1} {
            set kv {}
            foreach {l d} [translation_langs_array] {
                lappend kv $l $english
            }
            # [list] quotes phrases containing " { } $ or \ safely, and the leading newline
            # keeps the new entry off the end of a file that has no trailing newline
            # (either case used to make the whole translation.tcl unloadable).
            set t "\n[list $english $kv]"
            msg -NOTICE "Appending new phrase: '$english' to [homedir]/translation.tcl"
            append_file "[homedir]/translation.tcl" [encoding convertto utf-8 $t]

            set ::already_shown_trans($english) 1
        }
    }

    return $english
}


proc skin_directory {} {
    global screen_size_width
    global screen_size_height

    set skindir "skins"

    #if {[ifexists ::creator] == 1} {
        #set skindir "skinscreator"
    #}

    #set dir "[file dirname [info script]]/$skindir/default/${screen_size_width}x${screen_size_height}"
    set dir "[homedir]/$skindir/$::settings(skin)"
    return $dir
}

# Writable per-skin settings/state directory, under the DATA root -- so it works
# on a read-only package (iOS, or an in-place notarized run). A skin keeps its
# MUTABLE state (settings, caches, user sets, the enabled-plugins list) here,
# instead of writing inside its own (read-only) skin directory. Skins seed it
# from their shipped defaults on first run. The directory is created on demand.
proc skin_settings_directory {skin_name} {
    set d "[data_directory]/skin_settings/$skin_name"
    catch { file mkdir $d }
    return $d
}

# BLE/USB transport loaders -- moved here from updater.tcl so the FAILSAFE updater
# never loads BLE (determine_if_android now detects Android via `borg osbuildinfo`,
# not the `ble` command). Called once by android_specific_stubs at app runtime.
#
# Obtain the AndroWish-compatible `ble` command WITHOUT any OS-specific branching.
# Each platform ships BLE differently: Android -- a built-in `ble` (package `ble`);
# iOS/iWish -- a libble dylib registered as package `Ble` (+ a lowercase shim on
# newer builds); macOS desktop -- the bundled de1plus/ble subprocess driver. We
# just try each known way to get a `ble` command and stop at the first that works.
proc load_ble_command {} {

    if {[llength [info commands ble]]} { return 1 }

    foreach pkg {ble Ble} {
        catch { package require $pkg }
        if {[llength [info commands ble]]} { return 1 }
    }

    # Linux desktop (undroidwish): only `blz` (BlueZ) ships, not `ble`. Load the
    # bundled blz extension for this arch, then the blz_ble_shim package installs
    # an AndroWish-compatible `ble` command on top of it. Inert on other OSes.
    if {$::tcl_platform(os) eq "Linux"} {
        set blzdir [file join [file dirname [info script]] blz]
        set blzso  [file join $blzdir libblz-$::tcl_platform(machine).so]
        if {[file exists $blzso]} {
            catch { load $blzso Blz }
            if {[lsearch -exact $::auto_path $blzdir] < 0} { lappend ::auto_path $blzdir }
            catch { package require blz_ble_shim }
            if {[llength [info commands ble]]} { return 1 }
        }
    }

    # Last resort: source the bundled driver by path (used even when it isn't on
    # auto_path). On unsupported platforms it provides the package and returns
    # without creating a command -- harmless.
    set drv [file join [file dirname [info script]] ble ble.tcl]
    if {[file exists $drv]} { catch { uplevel #0 [list source $drv] } }

    return [expr {[llength [info commands ble]] > 0}]
}

# USB(-C) sibling of load_ble_command. Sources the bundled pure-Tcl serial
# driver (usb/usb.tcl), which creates the `usb` command -- the transport peer of
# `ble` -- and $::has_usb fills in from [info commands usb], on every OS with no
# OS branching. macOS/desktop is supported today (CDC-ACM via open+fconfigure);
# a native Android USB-host driver would slot in here later.
proc load_usb_command {} {
    if {[llength [info commands usb]]} { return 1 }
    # iOS/iPadOS sandboxes forbid opening arbitrary USB-CDC serial devices, so
    # the transport can never work there -- don't even load it, leaving
    # ::has_usb 0 (identical to pre-USB behavior on Apple mobile). Desktop
    # (macOS/Linux undroid) and a future Android native driver still load.
    if {[ifexists ::ios] == 1} { return 0 }
    set drv [file join [file dirname [info script]] usb usb.tcl]
    if {[file exists $drv]} { catch { uplevel #0 [list source $drv] } }
    return [expr {[llength [info commands usb]] > 0}]
}

proc android_specific_stubs {} {

    # Load the REAL BLE (and USB) transport drivers now, at app runtime -- NOT in
    # determine_if_android, so the failsafe updater stays lean and never loads BLE.
    # Done once (guarded), and BEFORE the no-op `ble` stub below, so $::has_bluetooth
    # captures the genuine driver rather than the stub. A launcher may pre-set has_usb.
    if {![info exists ::_transports_loaded]} {
        set ::has_bluetooth [load_ble_command]
        if {![info exists ::has_usb] || $::has_usb == 0} {
            set ::has_usb [load_usb_command]
        }
        set ::can_connect_de1 [expr {$::has_bluetooth || $::has_usb}]
        set ::_transports_loaded 1
    }

    # Only stub `ble` when there is no real one.  On macOS the de1plus/ble
    # package provides a genuine CoreBluetooth `ble` command (loaded just above by
    # load_ble_command), and this stub must NOT clobber it -- otherwise every
    # `ble scanner`/`ble start` becomes a no-op that returns 1 and never scans.
    if {[llength [info commands ble]] == 0} {
        proc ble {args} { msg -DEBUG "ble $args"; return 1 }
    }

    if {!$::some_droid} {
        proc sdltk {args} {
            if {[lindex $args 0] == "powerinfo"} {
                return [list "percent" 75]
            } elseif {[lindex $args 0] == "textinput"} {
                return 0
            } elseif {[lindex $args 0] == "screensaver"} {
                return 0
            } else {
                msg -ERROR "unknown sdktk comment: '$args'"
            }
        }
    }
    # Only stub `borg` when there is no real one. Under iWish (and macOS
    # undroidwish) the borg1.0 package provides a genuine borg command (brightness
    # via UIScreen/DisplayServices, osbuildinfo, toast, etc.); this stub must NOT
    # clobber it -- otherwise `borg brightness` becomes a no-op (screen brightness
    # control dead) and `borg osbuildinfo` loses its "os" key, so running_on_ios
    # and all iOS gating silently break.
    if {[llength [info commands borg]] == 0} {
    proc borg {args} {
        if {[lindex $args 0] == "locale"} {
            return [list "language" "en"]
        } elseif {[lindex $args 0] == "log"} {
            # do nothing
        } elseif {[lindex $args 0] == "beep"} {
            # do nothing
        } elseif {[lindex $args 0] == "systemui"} {
            # do nothing
        } elseif {[lindex $args 0] == "osbuildinfo"} {
            # do nothing
        } elseif {[lindex $args 0] == "screenorientation"} {
            # do nothing
            return ""
        } elseif {[lindex $args 0] == "spinner"} {
            # do nothing
        } elseif {[lindex $args 0] == "toast"} {
            msg -NOTICE "screen popup message: '$args'"
        } elseif {[lindex $args 0] == "brightness"} {
            if {[lindex $args 1] == ""} {
                return 70
            } else {
                msg -DEBUG "borg $args"
            }

        } else {
            msg -ERROR "unknown 'borg $args'"
        }
    }
    }
}

proc get_set_tablet_brightness { {setting ""} } {
    set actual [borg brightness]
    if {$setting == ""} {
        # no parameter means: return current value
        return $actual
    }

    # Brightness restore on exit: the exit path releases the brightness override
    # with `get_set_tablet_brightness -1` (the Android convention -- a negative
    # value tells the OS to restore its own brightness). But before that, the exit
    # path puts the DE1 to sleep, which makes the screensaver drop brightness to its
    # low `saver_brightness`. On some platforms `borg brightness -1` does NOT undo
    # that, so the app quits leaving the screen dim (iPad) or black (macOS, where -1
    # clamps to 0). Android's OS happens to reset app brightness on exit by itself.
    #
    # So instead of relying on the -1 behavior, we remember the user's brightness the
    # first time we change it (= the device brightness at app startup) and RESTORE
    # that value whenever a negative setting is requested. This is platform-agnostic:
    # on Android the OS resets brightness on exit anyway, so restoring the captured
    # value right before exit is harmless. If we never captured a starting value,
    # fall back to 70%.
    #
    # NB require a strictly POSITIVE reading to treat it as the real startup
    # brightness: on real iOS the `borg brightness` GETTER is unreliable (verified on
    # an iPad 2026-08-13 -- it returns a value decoupled from the live screen: 0 on a
    # cold launch even with the screen lit, and it does NOT reflect a `borg brightness
    # N` we just issued). A captured 0 would restore the screen to black/minimum on
    # exit -- the very bug we're fixing -- so a 0 (or negative) reading means
    # "unknown" and we fall back to 70% below.
    set force_set 0
    if {![info exists ::pre_de1_brightness] && [string is integer -strict $actual] && $actual > 0} {
        set ::pre_de1_brightness $actual
    }
    if {[string is integer -strict $setting] && $setting < 0} {
        set setting [expr {[info exists ::pre_de1_brightness] ? $::pre_de1_brightness : 70}]
        # This is the exit-time restore. FORCE the borg call: because the iOS getter
        # is unreliable, `$actual` may spuriously equal `$setting` and the
        # optimization below would skip the restore, leaving the iPad dim (the bug).
        set force_set 1
    }

    # only call the Android setting if the setting needs to be changed (but always
    # apply the exit-time restore -- see force_set above).
    if {$force_set || $actual != $setting} {
        borg brightness $setting

        # hide the bar that is made visible by changing brightness
        borg systemui $::android_full_screen_flags

    }
}

# exit_trace: append an UNBUFFERED, timestamped line to de1_exit.log in the
# writable home dir. Used to diagnose app-exit hangs -- the normal log.txt is
# 64KB-buffered, so a stalled or incomplete exit loses its tail before it reaches
# disk, whereas this flushes every line. Called from the exit path (app_exit,
# saver_page_onload, close_all_ble_and_exit) and the iWish launcher's exit
# wrapper. Harmless on every platform (any error is caught).
proc exit_trace {msg} {
    catch {
        set f [open [file join [homedir] de1_exit.log] a]
        fconfigure $f -buffering none
        puts $f "[clock format [clock seconds] -format {%Y-%m-%d %H:%M:%S}] $msg"
        close $f
    }
}

proc running_on_ios {} {
    # True only on real iOS hardware -- iPad/iPhone/iPod -- NOT Mac Catalyst or
    # the macOS desktop. Reads borg's STANDARD osbuildinfo keys: Apple
    # manufacturer + an iOS-family model. Android (manufacturer != Apple),
    # macOS/Catalyst ("Mac.." model), or no borg all return 0.
    if {[catch {borg osbuildinfo} bi]} { return 0 }
    if {![dict exists $bi manufacturer] || [dict get $bi manufacturer] ne "Apple"} { return 0 }
    if {![dict exists $bi model]} { return 0 }
    return [regexp {^(iPad|iPhone|iPod)} [dict get $bi model]]
}

proc running_on_macos_desktop {} {
    # True only on the macOS desktop (undroidwish / Mac Catalyst) build: an Apple
    # manufacturer with a NON-iOS model. iOS hardware (iPad/iPhone/iPod) and
    # Android (manufacturer != Apple) or no borg all return 0. Used to special-case
    # screen-brightness restore on exit (see get_set_tablet_brightness).
    if {[catch {borg osbuildinfo} bi]} { return 0 }
    if {![dict exists $bi manufacturer] || [dict get $bi manufacturer] ne "Apple"} { return 0 }
    if {![dict exists $bi model]} { return 0 }
    return [expr {![regexp {^(iPad|iPhone|iPod)} [dict get $bi model]]}]
}

proc ios_install_hardexit {} {
    # iWish on real iOS: Tcl's exit (Tcl_Finalize) hangs and leaves a white
    # window, so replace `exit` with an immediate _exit() via the hardexit dylib
    # (shipped in the app bundle next to the executable). Also guard de1app's own
    # startup exit() -- e.g. a transient bad battery reading -- for the first 25s
    # so boot survives; the user's Settings "app exit" fires long after that.
    # No-op anywhere except real iOS / the iOS simulator.
    if {![running_on_ios]} return
    if {[info exists ::_hardexit_installed]} return
    set ::_hardexit_installed 1
    set ::_launch_time [clock seconds]
    catch { load [file join [file dirname [info nameofexecutable]] libhardexit.dylib] Hardexit }
    exit_trace "ios_install_hardexit: hardexit_loaded=[llength [info commands hardexit]]"
    rename exit ::_real_exit
    proc exit {{code 0}} {
        set since [expr {[clock seconds] - $::_launch_time}]
        set he [llength [info commands hardexit]]
        exit_trace "exit($code) entered; since_launch=${since}s hardexit_loaded=$he"
        # The <25s boot guard exists ONLY to swallow de1app's OWN accidental startup
        # exit() (e.g. a transient bad battery reading) so boot survives. It must NOT
        # block a DELIBERATE user quit: app_exit sets ::user_requested_exit, and a user
        # who taps "app exit" a few seconds after launch expects the app to actually
        # close -- otherwise it lingers, the exit fails over into the scale
        # auto-reconnect loop, and the screen sits in a grey limbo with flickering
        # "check scale" toasts (reported on iPad 2026-08-13).
        if {$since < 25 && ![info exists ::user_requested_exit]} {
            exit_trace "exit($code) SUPPRESSED by boot guard (<25s, not user-requested)"
            return
        }
        exit_trace "exit($code) -> closing logfiles + terminating"
        catch {::logging::close_logfiles}
        # _exit() via hardexit terminates immediately; Tcl's exit hangs on iOS.
        if {$he} { hardexit $code } else { ::_real_exit $code }
    }
}
ios_install_hardexit


# Enrique: Not used anywhere in the code as of 25/06/2021, image directories now managed by DUI, so commenting
#proc settings_directory_graphics {} {
#    
#    global screen_size_width
#    global screen_size_height
#
#    set settingsdir "[homedir]/skins"
#    set dir "$settingsdir/$::settings(skin)/${screen_size_width}x${screen_size_height}"
#    
#    if {[info exists ::rescale_images_x_ratio] == 1} {
#        set dir "$settingsdir/$::settings(skin)/2560x1600"
#    }
#    return $dir
#}

proc skin_directory_graphics {} {
    global screen_size_width
    global screen_size_height

    set skindir "[homedir]/skins"
    #if {[ifexists ::de1(has_flowmeter)] == 1} {
    #    set skindir "[homedir]/skinsplus"
    #}

    #if {[ifexists ::creator] == 1} {
    #    set skindir "[homedir]/skinscreator"
    #}

    set dir "$skindir/$::settings(skin)/${screen_size_width}x${screen_size_height}"

    if {[info exists ::rescale_images_x_ratio] == 1} {
        set dir "$skindir/$::settings(skin)/2560x1600"
    }
    #set dir "[file dirname [info script]]/$skindir/default"
    return $dir
}



proc defaultskin_directory_graphics {} {
    global screen_size_width
    global screen_size_height

    set skindir "[homedir]/skins"
    #if {[ifexists ::de1(has_flowmeter)] == 1} {
    #    set skindir "[homedir]/skinsplus"
    #}

    #if {[ifexists ::creator] == 1} {
    #    set skindir "[homedir]/skinscreator"
    #}

    set dir "$skindir/default/${screen_size_width}x${screen_size_height}"
    
    if {[info exists ::rescale_images_x_ratio] == 1} {
        set dir "$skindir/default/2560x1600"
    }
    #set dir "[file dirname [info script]]/$skindir/default"
    return $dir
}

# Map an image SOURCE dir (under the read-only source root) to its writable
# resized-image-cache equivalent under the data root, so runtime-resized images
# are written to writable storage instead of back into the (read-only on iOS)
# source. On platforms where the two roots are equal this returns $dir unchanged,
# preserving today's in-place behaviour.
proc image_cache_dir_for {dir} {
    set src [source_directory]
    if {[string first $src $dir] == 0} {
        set rel [string trimleft [string range $dir [string length $src] end] "/"]
        return [file join [data_directory] $rel]
    }
    return $dir
}

proc saver_directory {} {

    global saver_directory
    if {[info exists saver_directory] != 1} {
        global screen_size_width
        global screen_size_height
        set saver_directory "[data_directory]/saver/${screen_size_width}x${screen_size_height}"
    }
    return $saver_directory 
}

proc splash_directory {} {
    global screen_size_width
    global screen_size_height
    set dir "[data_directory]/splash"
    return $dir
}



proc pop { { stack "" } { n 1 } } {
     set s [ uplevel 1 [ list set $stack ] ]
     incr n -1
     set data [ lrange $s 0 $n ]
     incr n
     set s [ lrange $s $n end ]
     uplevel 1 [ list set $stack $s ]
     set data
}

proc unshift { { stack "" } { n 1 } } {
     set s [ uplevel 1 [ list set $stack ] ]
     set data [ lrange $s end-[ expr { $n - 1 } ] end ]
     uplevel 1 [ list set $stack [ lrange $s 0 end-$n ] ]
     set data
}

set accelerometer_read_count 0
proc accelerometer_data_read {} {
    global accelerometer_read_count
    incr accelerometer_read_count

    #set reads {}
    #for {set x 0} {$x < 20} {incr x} {
    #   set a [borg sensor get 0]
    #   set xvalue [lindex [lindex $a 11] 0]
    #   lappend reads $xvalue
    #}

    #set a [borg sensor get 0]
    #set a 

    #set xvalue [lindex [lindex $a 11] 0]

    mean_accelbuffer
    set xvalue $::ACCEL(e3)


    return $xvalue;

    if {$xvalue != "" && $xvalue < 9.807} {
        set accelerometer $xvalue
        set angle [expr {(180/3.141592654) * acos( $xvalue / 9.807) }]
        return $angle
    } else {
        return -1
    }

}

#proc flight_mode_enable {} {
#   return 1
#}

proc mean_accelbuffer {} {
    #after cancel mean_accelbuffer
    #after 250 mean_accelbuffer
    foreach x {1 2 3} {
        set list [sdltk accelbuffer $x]
        set ::ACCEL(f$x) [::tcl::mathop::/ [::tcl::mathop::+ {*}$list] [llength $list]]
        set ::ACCEL(e$x) [expr {$::ACCEL(f$x) / 364}]
    }

    set ::settings(accelerometer_angle) $::ACCEL(e3)
}

proc accelerometer_check {} {
    #global accelerometer
    return

    #set e [borg sensor enable 0]
    set e2 [borg sensor state 0]
    if {$e2 != 1} {
        borg sensor enable 0
    }
    
    set angle [accelerometer_data_read]

    if {$::settings(flight_mode_enable) == 1} {
        if {$angle > "$::settings(flight_mode_angle)"} {
            if {$::de1_num_state($::de1(state)) == "Idle"} {
                start_espresso
            } else {
                if {$::de1_num_state($::de1(state)) == "Espresso"} {
                    # we're currently flying, so use the angle to change the flow/pressure
                }
            }
            set ::settings(flying) 1
        } elseif {$angle < $::settings(flight_mode_angle) && $::settings(flying) == 1 && $::de1_num_state($::de1(state)) == "Espresso"} {
            set ::settings(flying) 0
            start_idle
        }
    }
    after 200 accelerometer_check
}



proc say {txt sndnum} {
	# Handle the old hardcoded numbers associated  to sound files
	if {$sndnum == 8} {
		set sound_name button_in
	} elseif {$sndnum == 11} {
		set sound_name button_out
	} else {
		set sound_name $sndnum
	}

	dui say $txt $sound_name
	
#    if {$::android != 1} {
#        #return
#    }
#
#    if {$::settings(enable_spoken_prompts) == 1 && $txt != ""} {
#        borg speak $txt {} $::settings(speaking_pitch) $::settings(speaking_rate)
#    } else {
#        catch {
#            # sounds from https://android.googlesource.com/platform/frameworks/base/+/android-5.0.0_r2/data/sounds/effects/ogg?autodive=0%2F%2F%2F%2F%2F%2F
#            set path ""
#            if {$sndnum == 8} {
#                #set path "/system/media/audio/ui/KeypressDelete.ogg"
#                #set path "file://mnt/sdcard/de1beta/KeypressStandard_120.ogg"
#                set path "sounds/KeypressStandard_120.ogg"
#            } elseif {$sndnum == 11} {
#                #set path "/system/media/audio/ui/KeypressStandard.ogg"
#                set path "sounds/KeypressDelete_120.ogg"
#            }
#            borg beep $path
#            #borg beep $sounds($sndnum)
#        }
#    }
}


proc append_file {filename data} {
    set success 0
    set errcode [catch {
        set fn [open $filename a]
        fconfigure $fn -translation binary
        puts $fn $data
        close $fn
        set success 1
    }]
    if {$errcode != 0} {
        msg -ERROR "append_file $::errorInfo"
    }
    return $success
}

proc god_shot_save {} {
    set ::settings(god_espresso_pressure) [espresso_pressure range 0 end]
    set ::settings(god_espresso_temperature_basket) [espresso_temperature_basket range 0 end]
    set ::settings(god_espresso_flow) [espresso_flow range 0 end]
    set ::settings(god_espresso_flow_weight) [espresso_flow_weight range 0 end]
    set ::settings(god_espresso_elapsed) [espresso_elapsed range 0 end]

    set ::settings(god_espresso_flow) [espresso_flow range 0 end]
    set ::settings(god_espresso_flow_weight) [espresso_flow_weight range 0 end]

    save_settings
    god_shot_reference_reset
    #clear_espresso_chart
}


proc god_shot_clear {} {
    set ::settings(god_espresso_pressure) {}
    set ::settings(god_espresso_temperature_basket) {}
    set ::settings(god_espresso_flow) {}
    set ::settings(god_espresso_elapsed) {}
    set ::settings(god_espresso_flow_weight) {}

    god_espresso_pressure length 0
    god_espresso_elapsed length 0
    god_espresso_temperature_basket length 0
    god_espresso_flow length 0
    god_espresso_flow_weight length 0
    god_espresso_flow_2x length 0
    god_espresso_flow_weight_2x length 0

    save_settings
}

# 1 if text can be loaded with [array set]: a well-formed, even-length Tcl list.
proc settings_contents_valid {contents} {
    if {[catch {llength $contents} n]} {return 0}
    return [expr {$n % 2 == 0}]
}

# A settings key is always a single bare word. Content that is not a legacy
# settings list parses as ONE giant list element, which [foreach {k v}] then
# stores AS a key. Such a key is not itself a parseable list, so every later
# [huddle create {*}[array get ::settings]] dies with "list element in quotes
# followed by \":\" instead of space" -- i.e. no shot is saved to history,
# on every shot, until the key is gone.
proc valid_setting_key {k} {
    if {[catch {llength $k} n]} {return 0}
    return [expr {$n == 1}]
}

# Which format a profile file actually holds: the extension and folder say
# nothing, users rename a v2 profile to .tcl and drop it into profiles/. A legacy
# file is a Tcl "key value" list whose first key never needs bracing, so only
# JSON ever starts with { or [.
proc looks_like_json {contents} {
    return [expr {[string index [string trimleft $contents "\uFEFF \t\r\n"] 0] in [list "\{" "\["]}]
}

# ponytail: prune, not repair -- a key that is not a setting name carries no
# value worth keeping.
proc prune_invalid_settings {} {
    foreach k [array names ::settings] {
        if {![valid_setting_key $k]} {
            msg -ERROR "discarding damaged settings key: '[string range $k 0 60]'"
            unset ::settings($k)
        }
    }
}

# Keep a copy of a damaged settings file before anything replaces it, so it can
# still be looked at by hand.
proc preserve_damaged_settings {filename contents} {
    if {[string trim $contents] eq ""} {return}
    if {[catch {file copy -force $filename "${filename}.damaged"} err]} {
        msg -ERROR "could not keep a copy of the damaged settings file: $err"
    }
}

# settings.tdb exists but is empty or unreadable (e.g. power was lost during a
# save). Fall back to the previous good copy that save_settings keeps in .bak.
# Returns the contents to load, or "" to start from default settings.
proc recover_damaged_settings {filename contents} {
    msg -ERROR "settings file is damaged ([string length $contents] characters)"
    preserve_damaged_settings $filename $contents
    set backup ""
    if {[file exists "${filename}.bak"]} {
        set backup [encoding convertfrom utf-8 [read_binary_file "${filename}.bak"]]
    }
    if {[string trim $backup] ne "" && [settings_contents_valid $backup]} {
        msg -WARNING "settings restored from ${filename}.bak"
        catch {popup [translate_toast "Your settings were damaged and have been restored from a backup"]}
        return $backup
    }
    msg -ERROR "no usable settings backup, starting with default settings"
    catch {popup [translate_toast "Your settings were damaged and have been reset"]}
    return ""
}

proc save_settings {} {
    set filename [settings_filename]
    # Compare a fresh disk snapshot, including removed keys and exact strings.
    set disk [encoding convertfrom utf-8 [read_binary_file $filename]]
    set disk_valid [settings_contents_valid $disk]
    if {$disk_valid} {
        array set saved $disk
    } else {
        # A damaged file must not block saving, or it could never be repaired.
        msg -WARNING "settings file is damaged, replacing it"
        preserve_damaged_settings $filename $disk
    }
    set changed [expr {![file exists $filename] || !$disk_valid}]
    foreach k [lsort [array names ::settings]] {
        set v $::settings($k)
        set sv [ifexists saved($k)]
        if {![info exists saved($k)] || $sv ne $v} {
            set changed 1
            msg -DEBUG "Setting changed (name and values omitted)"
        }
    }
    foreach k [array names saved] {
        if {![info exists ::settings($k)]} {set changed 1}
    }
    if {$changed} {
        # The previous good copy becomes the backup that load_settings recovers from.
        if {$disk_valid && [string trim $disk] ne ""} {
            write_file_atomic "${filename}.bak" [string trimright $disk \n]
        }
        msg -INFO "saving settings"
        save_array_to_file ::settings $filename 1
    }
    # Keep the chart refresh even when persistence work is unnecessary.
    catch {update_temperature_charts_y_axis}
}

proc load_settings {} {


    set osbuildinfo_string [borg osbuildinfo]

    # Parse via osbuildinfo_as_dict (updater.tcl), not a bare [array set]: on some
    # devices borg returns an ODD-length list (a Build field with an empty value
    # emitted as a bare key), which makes [array set] throw -- leaving osbuildinfo
    # empty and tablet_model blank. The helper rebuilds it pair-by-pair.
    array set osbuildinfo [osbuildinfo_as_dict $osbuildinfo_string]

    set tablet_model "[ifexists osbuildinfo(manufacturer)] [ifexists osbuildinfo(model)]"

    set settings_file_contents [encoding convertfrom utf-8 [read_binary_file [settings_filename]]]
    if {[file exists [settings_filename]] && ([string trim $settings_file_contents] eq "" \
            || ![settings_contents_valid $settings_file_contents])} {
        set settings_file_contents [recover_damaged_settings [settings_filename] $settings_file_contents]
    }


    # A fresh install has no settings.tdb yet. We use this to apply one-time
    # auto-detected defaults (e.g. Samsung resolution/font) ONLY on new installs,
    # and never when an existing user merely upgrades their app.
    set fresh_install [expr {[string length $settings_file_contents] == 0}]

    # Expose the first-launch flag so dui::init can gate its one-time screen
    # resolution / font / orientation auto-detection on it: that auto-detection
    # must run ONLY on a genuine first launch, never on an upgrade (where it
    # would overwrite the user's saved resolution / font / orientation).
    set ::de1(fresh_install) $fresh_install

    if {$fresh_install} {

        # if there are no settings, then set some based on what we know about this machine's settings
        # nb : we could
        if {[ifexists osbuildinfo(product)] == "P80X_EEA"} {
            # this "Teclast" tablet firmware version has an Android metadata configuration bug, and needs 20% larger fonts
            # other Teclast tablets do not have this error.
            # set ::settings(default_font_calibration) 0.6
            # not clear if this is still needed
        }
    } else {
        array set ::settings $settings_file_contents
        prune_invalid_settings

        msg -NOTICE "OS build info: $osbuildinfo_string"

    }

    # Invariant: a machine is paired over exactly ONE transport, so at most one of
    # bluetooth_address / usb_address is ever set (this is what keeps a single
    # checkbox ticked on the pairing screen). An older build could persist BOTH to
    # settings.tdb; clean that up here, right after load, favouring the BLE
    # address (the historical default). A clean USB pairing clears
    # bluetooth_address, so this never drops a legitimately USB-only pairing.
    if {[ifexists ::settings(bluetooth_address)] ne "" && [ifexists ::settings(usb_address)] ne ""} {
        msg -NOTICE "load_settings: both bluetooth_address and usb_address set; clearing usb_address (transports are mutually exclusive)"
        set ::settings(usb_address) ""
    }

    # ::has_bluetooth is computed at source time (determine_if_android in
    # updater.tcl) purely from whether a real `ble` command loaded. On some
    # platforms/launches that check can come up false even though the device is
    # perfectly capable of BLE -- e.g. Bluetooth hasn't finished powering on yet.
    # If settings.tdb already remembers a paired DE1 (a non-empty
    # bluetooth_address), then this device demonstrably has Bluetooth, so force
    # ::has_bluetooth true here now that settings.tdb has been read. We only ever
    # promote false->true; we never clear a genuine `ble` command.
    if {[ifexists ::settings(bluetooth_address)] ne "" && ![ifexists ::has_bluetooth 0]} {
        msg -NOTICE "load_settings: forcing has_bluetooth=1 because settings.tdb has a paired DE1 bluetooth_address"
        set ::has_bluetooth 1
    }

    # Samsung tablets get one-time smart defaults (screen resolution + font
    # scaling, and smart-charging off) auto-detected on a FRESH INSTALL only.
    # This was previously gated on tablet_model changing, but an existing user
    # upgrading from any app version that never stored tablet_model had an empty
    # stored value -- which counted as "changed" and made the upgrade rewrite
    # their resolution/font. That is the cause of the Samsung "huge/unreadable
    # fonts after a nightly update" reports. John's intent: auto-detect on new
    # installs, and never touch an existing install's settings on upgrade.
    # (A genuine tablet swap still has its screen_size handled separately by
    # create_de1app_icon.tcl.)
    if {$fresh_install} {
    	# record the tablet model for reference
    	set ::settings(tablet_model) $tablet_model

		
		if {[tablet_is_samsung_brand] == 1} {

			# disable smart charging on samsung tablets
			popup [subst {[translate_toast "Smart charging has been automatically turned off"]}]
			set ::settings(smart_battery_charging) 0

			# reset font size if it is out of bounds for samsung tablets
			if {$::settings(default_font_calibration) < 0.5 || $::settings(default_font_calibration) > 0.8} {
				popup [subst {[translate_toast "Font scale reset"]}]
				set ::settings(default_font_calibration) 0.5			
			}

			# set the resolution correctly for known Samsung tablets
			array set displaymetrics [borg displaymetrics]
			if {[ifexists displaymetrics(width)] == 1920 && [ifexists displaymetrics(height)] == 1128} {

				# samsung a9+
				if {$::settings(screen_size_width) != 1920 || $::settings(screen_size_height) != 1200} {
					popup [subst {[translate_toast "Screen resolution reset"]}]
					set ::settings(screen_size_width) 1920
					set ::settings(screen_size_height) 1200

					# a9+ needs a larger font scaling
					set ::settings(default_font_calibration) 0.60
				}

			} elseif {[ifexists displaymetrics(width)] == 1920 && [ifexists displaymetrics(height)] == 1177} {

				# samsung galaxy tab A 10.1 SM-T510
				if {$::settings(screen_size_width) != 1920 || $::settings(screen_size_height) != 1200} {
					popup [subst {[translate_toast "Screen resolution reset"]}]
					set ::settings(screen_size_width) 1920
					set ::settings(screen_size_height) 1200
				}

			
			} elseif {[ifexists displaymetrics(width)] == 2800 && [ifexists displaymetrics(height)] == 1650} {

				# samsung S8+ SM-X800 
				if {$::settings(screen_size_width) != 2800 || $::settings(screen_size_height) != 1752} {
					popup [subst {[translate_toast "Screen resolution reset"]}]
					set ::settings(screen_size_width) 2800
					set ::settings(screen_size_height) 1752
				}

			}
		} else {
			# smart defaults for other tablet brands can go here
		}
	}



    # integrity check on some settings, that should only ever be integers.  Some FLOAT math logic in the software might set it to something non-integer by accident
	foreach round_to_integer_setting [list steam_timeout flush_seconds water_volume water_temperature] {
		if {[info exists ::settings($round_to_integer_setting)] == 1} {
			set ::settings($round_to_integer_setting) [round_to_integer $::settings($round_to_integer_setting)]
		}
	}




    if {[ifexists ::settings(language)] == "ar" || [ifexists ::settings(language)] == "arb" || [ifexists ::settings(language)] == "he" || [ifexists ::settings(language)] == "heb"} {
        set ::de1(language_rtl) 1
    }


    # remove no-longer-supported extensions from settings
	set ::settings(enabled_plugins) [lsearch -all -inline -not -exact $::settings(enabled_plugins) "DPx_Flow_Calibrator"]
	set ::settings(enabled_plugins) [lsearch -all -inline -not -exact $::settings(enabled_plugins) "dpx_steam_stop"]
	set ::settings(enabled_plugins) [lsearch -all -inline -not -exact $::settings(enabled_plugins) "skip_first_step_notice"]
	# the core sleep path (scale_timer_start) already powers the Decent Scale off
	# before disconnecting it; the plugin re-delayed that write by 3s, by which
	# time the scale could be gone. Must be removed HERE as well as skipped in
	# plugins list: plugins init loads straight from enabled_plugins, so the skip
	# list alone would leave it loading for everyone who already has it on.
	set ::settings(enabled_plugins) [lsearch -all -inline -not -exact $::settings(enabled_plugins) "decentscale_off"]
	# A skin that no longer comes with the app (it moved to Decent Commons) is
	# missing after a fresh install with restored settings: start on Insight
	# instead of failing, and let the decent_commons extension reinstall it.
	if {[ifexists ::settings(skin)] ne "" && ![file exists "[homedir]/skins/$::settings(skin)/skin.tcl"]} {
		msg -WARNING "skin '$::settings(skin)' is not installed: using Insight"
		set ::skin_missing $::settings(skin)
		set ::settings(skin) "Insight"
	}
	# Decent Commons (finding, installing and updating skins, extensions and
	# profiles) is turned on once for everyone; turned off later, it stays off.
	if {[ifexists ::settings(decent_commons_turned_on)] ne "1"} {
		if {"decent_commons" ni $::settings(enabled_plugins)} {
			set ::settings(enabled_plugins) [linsert $::settings(enabled_plugins) 0 decent_commons]
		}
		set ::settings(decent_commons_turned_on) 1
	}

    #set ::de1(language_rtl) 1
    
    set ::settings(stress_test) 0

    # Cup warmer must not auto-activate after a power cut / app restart. The
    # target temperature and pre-warm settings persist, but the enable flag
    # always returns to 0 on app start. User / scheduler explicitly turns it
    # back on. Mirrors the firmware's RAM-only CupWarmerMode behaviour.
    set ::settings(cupwarmer_enable) 0


    # rao request to increase these defaults to 300 (from 120) to aid in pour-overs. Will remove this settings.tdb override in the future, once 
    # everyone's settings.tdb has had time to save this new default
    set ::settings(seconds_to_display_done_espresso) 300
    set ::settings(seconds_to_display_done_steam) 300
    set ::settings(seconds_to_display_done_flush) 300
    set ::settings(seconds_to_display_done_hotwater) 300

	if {[string is double -strict $::settings(calibration_flow_multiplier)] != 1 || $::settings(calibration_flow_multiplier) == "0.13"} {
		msg --WARNING "Flow calibration had invalid value: '$::settings(calibration_flow_multiplier)'"
		set ::settings(calibration_flow_multiplier) 1
	}

    set skintcl [read_file "[skin_directory]/skin.tcl"]

    # copy the BLE address from Skale to the new generic "scale" BLE address (20-9-19 added support for two kinds of scales)
    if {$::settings(skale_bluetooth_address) != ""} {
        set ::settings(scale_bluetooth_address) $::settings(skale_bluetooth_address)
        set ::settings(scale_type) "atomaxskale"
        set ::settings(skale_bluetooth_address) ""
    }

    # if we don't know what kind of scale it is, assume it's a historical Atomax Skale
    if {$::settings(scale_type) == "" && $::settings(scale_bluetooth_address) != ""} {
        set ::settings(scale_type) "atomaxskale"
    }

    # Transitional for v1.35 where this adjustment became relative to expected delay
    # There is no physical reason for this limit, only to assist users upgrading

    if {[ifexists ::settings(stop_weight_before_seconds)] > 1.5 } {
        set ::settings(stop_weight_before_seconds) 0.15
    }

    if {[ifexists ::settings(refill_kit_override)] == -1 } {
    	# ray added a new MMR setting where 2=auto-detect
        set ::settings(refill_kit_override) 2
    }

    # Starting with v1.35, logging is always enabled
    # Variable may be accessed by skins, retain at this time
    # Variable is a placebo, there is no check in ::logging

    set ::settings(log_enabled) True


    blt::vector create espresso_elapsed god_espresso_elapsed god_espresso_pressure steam_pressure steam_temperature steam_temperature100th steam_flow steam_flow_goal steam_elapsed steam_milk_temperature espresso_pressure espresso_flow god_espresso_flow espresso_flow_weight god_espresso_flow_weight espresso_flow_weight_2x god_espresso_flow_weight_2x espresso_flow_2x god_espresso_flow_2x espresso_flow_delta espresso_pressure_delta espresso_temperature_mix espresso_temperature_basket espresso_temperature_basket10th god_espresso_temperature_basket espresso_state_change espresso_pressure_goal espresso_flow_goal espresso_flow_goal_2x espresso_temperature_goal espresso_temperature_goal10th espresso_weight espresso_weight_chartable espresso_resistance_weight espresso_resistance espresso_flow_weight_integrated espresso_weight_integrated espresso_weight_integrated_chartable
    blt::vector create espresso_de1_explanation_chart_pressure espresso_de1_explanation_chart_flow espresso_de1_explanation_chart_elapsed espresso_de1_explanation_chart_elapsed_flow espresso_water_dispensed espresso_flow_weight_raw espresso_de1_explanation_chart_temperature  espresso_de1_explanation_chart_temperature_10 espresso_de1_explanation_chart_selected_step
    blt::vector create espresso_de1_explanation_chart_flow_1 espresso_de1_explanation_chart_elapsed_flow_1 espresso_de1_explanation_chart_flow_2 espresso_de1_explanation_chart_elapsed_flow_2 espresso_de1_explanation_chart_flow_3 espresso_de1_explanation_chart_elapsed_flow_3
    blt::vector create espresso_de1_explanation_chart_elapsed_1 espresso_de1_explanation_chart_elapsed_2 espresso_de1_explanation_chart_elapsed_3 espresso_de1_explanation_chart_pressure_1 espresso_de1_explanation_chart_pressure_2 espresso_de1_explanation_chart_pressure_3

    # zoomed flow goal 2x
    blt::vector create espresso_de1_explanation_chart_flow_2x espresso_de1_explanation_chart_flow_1_2x espresso_de1_explanation_chart_flow_2_2x espresso_de1_explanation_chart_flow_3_2x

    # experimental chargts showing flow from the top, or 2x normal size
    blt::vector espresso_flow_delta_negative espresso_flow_delta_negative_2x

    #espresso_temperature_goal append [expr {$::settings(espresso_temperature) - 5}]
    #espresso_elapsed append 0    
    clear_espresso_chart
}

proc skin_xscale_factor {} {
	return [dui platform xscale_factor]	
#    global screen_size_width
#    return [expr {2560.0/$screen_size_width}]
}

proc skin_yscale_factor {} {
	return [dui platform yscale_factor]
#    global screen_size_height
#    return [expr {1600.0/$screen_size_height}]
}

proc rescale_x_skin {in} {
	return [dui platform rescale_x $in]
    #puts "rescale_x_skin $in / [skin_xscale_factor]"
    #return [expr {int($in / [skin_xscale_factor])}]
}

proc rescale_y_skin {in} {
	return [dui platform rescale_y $in]
#    return [expr {int($in / [skin_yscale_factor])}]
}

proc rescale_font {in} {
    return [expr {int($in * $::fontm)}]
}


proc skin_convert_all {} {
    skin_convert "[data_directory]/saver/2560x1600"
    skin_convert "[data_directory]/splash/2560x1600"
    
    foreach d [lsort -increasing [skin_directories]] {
        skin_convert "[homedir]/skins/$d/2560x1600"
    }
}

proc skin_convert {indir} {
    set pwd [pwd]
    cd $indir
    set skinfiles [concat [glob -nocomplain "*.png"] [glob -nocomplain  "*.jpg"]]

    if {$skinfiles == ""} {
        msg -DEBUG "No jpg files found in '$indir'"
        return
    }

    set dirs [list \
        "1280x800" 2 2 \
    ]

    set nondirs [list \
        "2048x1536" 1.25 1.041666666 \
        "2048x1440" 1.25 1.11111 \
        "1920x1200" 1.333333 1.333333 \
        "1920x1080" 1.333333 1.4814814815 \
        "1280x720"  2 2.22222 \
        "2560x1440" 1 1.11111 \
    ]


    # convert all the skin PNG files
    foreach {dir xdivisor ydivisor} $dirs {
        set started 0


        foreach skinfile $skinfiles {
            if {[file exists "../$dir/$skinfile"] == 1} {
                if {[file mtime $skinfile] < [file mtime "../$dir/$skinfile"]} {
                    # skip files that have not been modified.
                    continue
                }
            }

            if {$started == 0} {
                set started 1
                msg -DEBUG "skin_convert: Making $dir skin $indir"
            }

            file mkdir ../$dir

            msg -DEBUG "skin_convert: /$skinfile"
            flush stdout
            if {[file extension $skinfile] == ".png"} {
                catch {
                    #-format png8
                    exec convert $skinfile -strip -resize $dir!   ../$dir/$skinfile 
                    
                    # additional optional PNG compression step 
		    msg -DEBUG "skin_convert:" "zopflipng: $skinfile"
                    #exec zopflipng -q --iterations=1 -y   ../$dir/$skinfile   ../$dir/$skinfile 
                    exec zopflipng -m --iterations=1 -y   ../$dir/$skinfile   ../$dir/$skinfile 

                    exec convert $skinfile -strip -resize $dir!   ../$dir/$skinfile 
                    
                }
            } else {

                catch {
                    exec convert $skinfile -resize $dir!  -quality 90 ../$dir/$skinfile 
                    msg -DEBUG "skin_convert:" "convert $skinfile -resize $dir!  -quality 90 ../$dir/$skinfile "
                }
                if {$skinfile == "icon.jpg"} {
                    # icon files are reduced to 25% of the screen resolution
                    #catch {
                        exec convert ../$dir/$skinfile -resize 25%  ../$dir/$skinfile 
                    #}
                }
            }
        }
    }

    cd $pwd
}


proc regsubex {regex in replace} {
    set escaped [string map {\[ \\[ \] \\] \$ \\$ \\ \\\\} $in]
    regsub -all $regex $escaped $replace result
    set result [subst $result]
    return $result
}

proc round_date_to_nearest_day {now} {
    set rounded [clock format $now -format "%m/%d/%Y"]  
    return [clock scan $rounded]
}

# from Barney  https://3.basecamp.com/3671212/buckets/7351439/documents/2208672342#__recording_2349428596
proc load_font {name fn pcsize {androidsize {}} {weight {}} } {
#	if { $androidsize ne "" } {
#		msg -WARNING "BEWARE load_font with non-empty androidsize"
#	}
	if {$weight != ""} {
		return [dui font load $fn $pcsize -name $name -weight $weight]
	} else {
		return [dui font load $fn $pcsize -name $name]
	}
	
#    # calculate font size
#    set familyname ""
#
#    if {($::some_droid) && $androidsize != ""} {
#        set pcsize $androidsize
#    }
#    set platform_font_size [expr {int(1.0 * $::fontm * $pcsize)}]
#
#    if {[language] == "zh-hant" || [language] == "zh-hans"} {
#        set fn ""
#        set familyname $::helvetica_font
#    } elseif {[language] == "th"} {
#        set fn "[homedir]/fonts/sarabun.ttf"
#    }
#
#    if {[info exists ::loaded_fonts] != 1} {
#        set ::loaded_fonts list
#    }
#    set fontindex [lsearch $::loaded_fonts $fn]
#    if {$fontindex != -1} {
#        set familyname [lindex $::loaded_fonts [expr $fontindex + 1]]
#    } elseif {($::some_droid) && $fn != ""} {
#        catch {
#            set familyname [lindex [sdltk addfont $fn] 0]
#        }
#
#        if {$familyname == ""} {
#            msg "Unable to get familyname from 'sdltk addfont $fn'"
#        } else {
#            lappend ::loaded_fonts $fn $familyname
#        }
#    }
#
#    if {[info exists familyname] != 1 || $familyname == ""} {
#        msg "Font familyname not available; using name '$name'."
#        set familyname $name
#    }
#
#    catch {
#        font create $name -family $familyname -size $platform_font_size
#    }
#    msg "added font name: \"$name\" family: \"$familyname\" size: $platform_font_size filename: \"$fn\""
}

# Barney writes: https://3.basecamp.com/3671212/buckets/7351439/documents/2208672342#__recording_2349428596
# I created a wrapper function that you might be interested in adopting. It makes working with fonts even simpler by removing the need to pre-load fonts before using them.
# Here's the syntax for using the get_font function in a call to add_de1_text:
# add_de1_text "off" 100 100 -text "Hi!" -font [get_font "Comic Sans" 12] 
proc get_font { font_name size } {
	return [dui font get $font_name $size]
    
#	if {[info exists ::skin_fonts] != 1} {
#        set ::skin_fonts list
#    }
#
#    set font_key "$font_name $size"
#    set font_index [lsearch $::skin_fonts $font_key]
#    if {$font_index == -1} {
#        # load the font if needed. 
#
#        # support for both OTF and TTF files
#        if {[file exists "[skin_directory]/fonts/$font_name.otf"] == 1} {
#            load_font $font_key "[skin_directory]/fonts/$font_name.otf" $size
#            lappend ::skin_fonts $font_key
#        } elseif {[file exists "[skin_directory]/fonts/$font_name.ttf"] == 1} {
#            load_font $font_key "[skin_directory]/fonts/$font_name.ttf" $size
#            lappend ::skin_fonts $font_key
#        } else {
#            msg "Unable to load font '$font_key'"
#        }
#    }
#
#    return $font_key
}

proc load_font_obsolete {name fn pcsize {androidsize {}} } {

	msg -WARNING "Unexpected use of load_font_obsolete [stacktrace]"

    if {$androidsize == ""} {
        set androidsize $pcsize
    }

    msg -DEBUG "loadfont: [language]"
 
    if {[language] == "zh-hant" || [language] == "zh-hans"} {

        if {$::some_droid} {
            font create $name -family $::helvetica_font -size [expr {int(1.0 * $::fontm * $androidsize)}]
        } else {
            font create "$name" -family $::helvetica_font -size [expr {int(1.0 * $pcsize * $::fontm)}]
        }
        return
    } elseif {[language] == "th"} {

        if {$::some_droid} {
            if {[info exists ::thai_fontname] != 1} {
                set fn "[homedir]/fonts/sarabun.ttf"
                set ::thai_fontname  [sdltk addfont $fn]
            }
            font create $name -family $::thai_fontname -size [expr {int(1.0 * $::fontm * $androidsize)}]
        } else {
            font create "$name" -family "sarabun" -size [expr {int(1.0 * $pcsize * $::fontm)}]
        }
        return
    } else {
        if {$::some_droid} {
            set result ""
            catch {
                set result [sdltk addfont $fn]
            }
            msg -DEBUG "addfont of '$fn' finished with fonts added: '$result'"
            if {$name != $result} {
                msg -WARNING "font name used does not equal Android font name added: '$name' != '$result'"
            }
            catch {
                font create $name -family $name -size [expr {int(1.0 * $::fontm * $androidsize)}]
            }
            
        } else {
            font create "$name" -family "$name" -size [expr {int(1.0 * $pcsize * $::fontm)}]
            msg -DEBUG "font create \"$name\" -family \"$name\" -size [expr {int(1.0 * $pcsize * $::fontm)}]"
        }

    }
}


proc list_remove_element {list toremove} {
    set newlist [lsearch -all -inline -not -exact $list $toremove]
    return $newlist
}

proc any_in_list { x list } {
	if { $x eq "" } {
		return 0
	}	
	set match 0
	set i 0
	while { !$match && $i < [llength $x] } {
		set match [expr {[lindex $x $i] in $list}]
		incr i
	}
	return $match
}

proc all_in_list { x list } {
	if { $x eq "" } {
		return 0
	}
	set match 1
	set i 0
	while { $match && $i < [llength $x] } {
		set match [expr {[lindex $x $i] in $list}]
		incr i
	}
	return $match
}

proc launch_os_wifi_setting {} {
	if { $::android == 1 } {
		borg activity android.settings.WIFI_SETTINGS {} {} {} {} {}
	}
}

proc launch_os_time_setting {} {
	if { $::android == 1 } {
		borg activity android.settings.DATE_SETTINGS {} {} {} {} {}
	}

}


# useful for self-updating Androwish or adding more packages
proc apk_install {path} {
    msg -INFO "Install APK '$path'"
	if { $::android == 1 } {
		#borg activity android.intent.action.VIEW $url text/html [list package com.android.chrome]
		borg activity android.intent.action.VIEW "file://$path" application/vnd.android.package-archive
	}		
}

##############################################################################################################################################################################################################################################################################
# Decaid installer: the "[install Decaid]" link in Settings > App > Update App (skins/default/de1_skin_settings.tcl).
#
# Downloads the newest STABLE Decaid build for this OS from GitHub and installs it. Every stable Decaid release carries
# assets named decaid-<os>-latest.<ext>, and betas never take GitHub's "Latest" flag, so releases/latest/download/<asset>
# always resolves to the current stable build.
#
# Decaid's app id is net.tadel.reaprime everywhere. Detection:
#   android  borg packageinfo (needs <queries><package android:name="net.tadel.reaprime"/> in the APK manifest on Android 11+)
#   macos    Decaid.app in /Applications or ~/Applications
#   linux    ~/Applications/Decaid.AppImage (where we install it), or Decaid's install.json marker (see decaid_marker_file)
#   windows  %LOCALAPPDATA%\Programs\Decaid\decaid.exe (where we install it), or Decaid's install.json marker
#   ios      not offered (Decaid only ships an unsigned IPA)
# Set the environment variable DE1_DECAID_PRETEND_MISSING to test the link on a machine that already has Decaid.
##############################################################################################################################################################################################################################################################################

# macOS system Applications folder (a variable so the tests can point it elsewhere)
set ::decaid_macos_apps_dir /Applications

proc decaid_platform {} {
	if {[ifexists ::iwish 0]} { return ios }
	if {[ifexists ::android 0] == 1} { return android }
	if {$::tcl_platform(os) eq "Darwin"} { return macos }
	if {$::tcl_platform(platform) eq "windows"} { return windows }
	if {$::tcl_platform(os) eq "Linux"} { return linux }
	return ""
}

# GitHub release asset for a platform; "" when Decaid can't be installed there.
proc decaid_asset_name {platform {machine ""}} {
	switch -- $platform {
		android { return decaid-android-latest.apk }
		macos   { return decaid-macos-latest.zip }
		windows { return decaid-windows-x64-latest.zip }
		linux {
			if {$machine in {aarch64 arm64}} { return decaid-linux-aarch64-latest.AppImage }
			return decaid-linux-x86_64-latest.AppImage
		}
	}
	return ""
}

proc decaid_download_url {asset} {
	return "https://github.com/decentespresso/decaid/releases/latest/download/$asset"
}

proc decaid_env {name {default ""}} {
	if {[info exists ::env($name)] && $::env($name) ne ""} { return $::env($name) }
	return $default
}

# The user's home folder (Tcl 9 no longer expands ~).
proc decaid_home {} {
	return [decaid_env HOME [decaid_env USERPROFILE [pwd]]]
}

proc decaid_windows_install_dir {} {
	return [file join [decaid_env LOCALAPPDATA [file join [decaid_home] AppData Local]] Programs Decaid]
}

# Where Decaid writes its install marker (proposed in https://github.com/decentespresso/decaid/issues/1223): a small JSON file
# naming the program file, so hand-installed copies on Windows and Linux can be found too.
proc decaid_marker_file {platform} {
	switch -- $platform {
		linux   { return [file join [decaid_env XDG_CONFIG_HOME [file join [decaid_home] .config]] decaid install.json] }
		windows { if {[decaid_env APPDATA] ne ""} { return [file join [decaid_env APPDATA] Decaid install.json] } }
	}
	return ""
}

# Pulls "executable" out of the marker JSON without needing a JSON package.
proc decaid_marker_executable {json} {
	if {[regexp {"executable"\s*:\s*"((?:[^"\\]|\\.)*)"} $json -> path]} {
		return [string map [list "\\\\" "\\" "\\/" "/" "\\\"" "\""] $path]
	}
	return ""
}

# Program files that mean "Decaid is installed", for the desktop platforms.
proc decaid_app_candidates {platform} {
	set home [decaid_home]
	switch -- $platform {
		macos { return [list [file join [ifexists ::decaid_macos_apps_dir /Applications] Decaid.app] [file join $home Applications Decaid.app]] }
		linux { return [list [file join $home Applications Decaid.AppImage]] }
		windows {
			set dir [decaid_windows_install_dir]
			return [concat [list [file join $dir decaid.exe]] [glob -nocomplain -directory $dir -- */decaid.exe]]
		}
	}
	return {}
}

# Uncached check. Unsupported platforms count as installed, so the link is never offered there.
# Decaid's APK has minSdk 28 (Android 9). Older Android refuses it with "There was a problem parsing the package".
set ::decaid_android_min_sdk 28

# Android API level, or 0 when unknown.
proc decaid_android_sdk {} {
	if {[catch {osbuildinfo_as_dict [borg osbuildinfo]} bi]} { return 0 }
	set sdk [expr {[dict exists $bi version.sdk] ? [dict get $bi version.sdk] : 0}]
	if {![string is integer -strict $sdk]} { return 0 }
	return $sdk
}

proc decaid_check_installed {platform} {
	if {[decaid_env DE1_DECAID_PRETEND_MISSING] ne ""} { return 0 }
	switch -- $platform {
		android {
			# too old for Decaid: count it as installed so no link is offered
			set sdk [decaid_android_sdk]
			if {$sdk > 0 && $sdk < $::decaid_android_min_sdk} { return 1 }
			if {[catch {borg packageinfo net.tadel.reaprime} info]} { return 0 }
			return [expr {[llength $info] > 0}]
		}
		macos - linux - windows {
			foreach p [decaid_app_candidates $platform] {
				if {[file exists $p]} { return 1 }
			}
			set marker [decaid_marker_file $platform]
			if {$marker ne "" && [file readable $marker]} {
				set exe [decaid_marker_executable [read_file $marker]]
				if {$exe ne "" && [file exists $exe]} { return 1 }
			}
			return 0
		}
	}
	return 1
}

# Cached for max_age_ms, because the settings page re-evaluates the link text on every screen refresh.
proc decaid_is_installed {{max_age_ms 10000}} {
	set now [clock milliseconds]
	if {![info exists ::decaid_installed] || $now - [ifexists ::decaid_installed_checked 0] >= $max_age_ms} {
		set ::decaid_installed [decaid_check_installed [decaid_platform]]
		set ::decaid_installed_checked $now
	}
	return $::decaid_installed
}

proc decaid_install_link_text {} {
	if {[ifexists ::decaid_install_status] ne ""} { return $::decaid_install_status }
	if {[decaid_is_installed]} { return "" }
	return "\[[translate {install Decaid}]\]"
}

proc decaid_set_status {txt} {
	set ::decaid_install_status $txt
	catch { update_onscreen_variables }
	catch { update }
}

proc decaid_install_tapped {} {
	if {[ifexists ::decaid_install_busy 0] || [decaid_is_installed 0]} { return }
	if {[decaid_asset_name [decaid_platform] $::tcl_platform(machine)] eq ""} { return }
	dui page open_dialog dui_confirm_dialog \
		[translate "Download and install Decaid, Decent's new app?"] \
		[list [translate "Install"] [translate "Cancel"]] \
		-coords {0.5 0.5} -anchor center -size {1500 450} -disable_items 1 -return_callback ::decaid_install_confirmed
	# white out the page behind this dialog; the shared backdrop is transparent for other dialogs.
	# Tk widgets (e.g. the Connect lists) always draw above canvas shapes, so hide them too.
	set can [dui canvas]
	set ::decaid_hidden_widgets {}
	catch { $can itemconfigure _dlg_bg -fill white }
	foreach item [$can find all] {
		if {[$can type $item] eq "window" && [$can itemcget $item -state] ne "hidden"} {
			lappend ::decaid_hidden_widgets $item [$can itemcget $item -state]
			$can itemconfigure $item -state hidden
		}
	}
}

proc decaid_install_confirmed {{choice {}}} {
	catch {
		set can [dui canvas]
		$can itemconfigure _dlg_bg -fill {}
		foreach {item state} [ifexists ::decaid_hidden_widgets] { $can itemconfigure $item -state $state }
	}
	set ::decaid_hidden_widgets {}
	if {$choice eq "1"} { after 100 decaid_install }
}

proc decaid_download_dir {platform} {
	if {$platform eq "android"} {
		# must be under the app's files/ folder, which the APK's FileProvider shares with the package installer
		return [homedir]
	}
	foreach v {TMPDIR TEMP TMP} {
		if {[file isdirectory [decaid_env $v]]} { return [decaid_env $v] }
	}
	return /tmp
}

# APKs before 1.46.1.217 (patch 09) have no FileProvider or REQUEST_INSTALL_PACKAGES, so Android silently drops our
# install intent. Our own provider authorities are always visible to us, so its presence identifies a capable APK.
proc decaid_android_can_install_apk {} {
	if {[catch {borg providerinfo} providers]} { return 0 }
	return [expr {"com.decentespresso.de1app.fileprovider" in $providers}]
}

proc decaid_install {} {
	if {[ifexists ::decaid_install_busy 0]} { return }
	set platform [decaid_platform]
	set asset [decaid_asset_name $platform $::tcl_platform(machine)]
	if {$platform eq "android" && ![decaid_android_can_install_apk]} {
		# hand the download to the browser, which is allowed to install APKs
		msg -NOTICE "Decaid install: this APK can't install apps, opening [decaid_download_url $asset] in the browser"
		if {[catch {borg activity android.intent.action.VIEW [decaid_download_url $asset]} err]} {
			msg -ERROR "Decaid install: couldn't open the browser: $err"
			decaid_set_status [translate "Install failed"]
		} else {
			decaid_set_status [translate "See browser"]
		}
		set ::decaid_installed_checked 0
		after 15000 {decaid_set_status ""}
		return
	}
	set ::decaid_install_busy 1
	set file [file join [decaid_download_dir $platform] $asset]
	msg -NOTICE "Decaid install: downloading [decaid_download_url $asset] to '$file'"
	set failed [catch {
		decaid_set_status [translate "Downloading"]
		decaid_download [decaid_download_url $asset] $file
		decaid_set_status [translate "Installing"]
		decaid_install_file $platform $file
	} err]
	set ::decaid_install_busy 0
	set ::decaid_installed_checked 0
	if {!$failed} {
		msg -NOTICE "Decaid install: done"
		if {$platform eq "android"} {
			# Android's installer takes over from here; the link hides once the package shows up.
			# The status replaces the link text, so every status must stay as short as "[install Decaid]".
			decaid_set_status [translate "Installing"]
		} else {
			decaid_set_status [translate "Installed"]
		}
	} else {
		msg -ERROR "Decaid install failed: $err"
		decaid_set_status [translate "Install failed"]
	}
	after 15000 {decaid_set_status ""}
}

proc decaid_download_progress {dltotal dlnow ultotal ulnow} {
	catch {
		set now [clock milliseconds]
		if {$now - $::_decaid_dl_last >= 250} {
			set ::_decaid_dl_last $now
			if {$dltotal > 0} {
				decaid_set_status "[translate {Downloading}] [expr {int(100.0 * $dlnow / $dltotal)}]%"
			} else {
				catch { update }
			}
		}
	}
	return 0
}

# Blocking download with libcurl; the progress callback keeps the UI drawing (same approach as the app updater's
# decent_http_get_to_file). decent_http_async isn't used because it buffers the whole body as a UTF-8 string.
proc decaid_download {url file} {
	package require TclCurl
	set part "$file.part"
	file delete -force $part
	set ::_decaid_dl_last 0
	set hdl [curl::init]
	set code [catch {
		$hdl configure -url $url -file $part -useragent "de1app" \
			-connecttimeout 20 -lowspeedlimit 1 -lowspeedtime 60 \
			-followlocation 1 -failonerror 1 \
			-noprogress 0 -progressproc decaid_download_progress
		set ca "[homedir]/allcerts.pem"
		if {[file exists $ca]} { $hdl configure -sslverifypeer 1 -cainfo $ca }
		$hdl perform
	} err opts]
	catch { $hdl cleanup }
	if {$code} {
		file delete -force $part
		return -options $opts $err
	}
	if {![file exists $part] || [file size $part] < 1000000} {
		file delete -force $part
		error "download of $url is missing or too small"
	}
	file rename -force $part $file
}

proc decaid_install_file {platform file} {
	switch -- $platform {
		android {
			apk_install $file
		}
		macos {
			set dest [ifexists ::decaid_macos_apps_dir /Applications]
			if {![file writable $dest]} {
				set dest [file join [decaid_home] Applications]
				file mkdir $dest
			}
			exec /usr/bin/ditto -x -k $file $dest
			file delete $file
			exec /usr/bin/open [file join $dest Decaid.app] &
		}
		linux {
			set dir [file join [decaid_home] Applications]
			file mkdir $dir
			set app [file join $dir Decaid.AppImage]
			file rename -force $file $app
			file attributes $app -permissions 0755
			catch { decaid_write_linux_desktop_entry $app }
			exec $app >/dev/null 2>@1 &
		}
		windows {
			set dir [decaid_windows_install_dir]
			file mkdir $dir
			exec powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command \
				"Expand-Archive -LiteralPath [decaid_ps_quote [file nativename $file]] -DestinationPath [decaid_ps_quote [file nativename $dir]] -Force"
			file delete $file
			set exe [lindex [decaid_app_candidates windows] 0]
			if {![file exists $exe]} { set exe [lindex [glob -nocomplain -directory $dir -- */decaid.exe] 0] }
			if {$exe eq ""} { error "decaid.exe not found in $dir" }
			catch { decaid_windows_shortcut $exe }
			exec $exe &
		}
		default {
			error "Decaid can't be installed on this platform"
		}
	}
}

# PowerShell single-quoted string literal
proc decaid_ps_quote {s} {
	return "'[string map {' ''} $s]'"
}

proc decaid_windows_shortcut {exe} {
	set lnk [file join [decaid_env APPDATA] Microsoft Windows {Start Menu} Programs Decaid.lnk]
	exec powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command \
		"\$s = (New-Object -ComObject WScript.Shell).CreateShortcut([decaid_ps_quote [file nativename $lnk]]); \$s.TargetPath = [decaid_ps_quote [file nativename $exe]]; \$s.Save()"
}

proc decaid_write_linux_desktop_entry {app} {
	set dir [file join [decaid_env XDG_DATA_HOME [file join [decaid_home] .local share]] applications]
	file mkdir $dir
	set f [open [file join $dir decaid.desktop] w]
	puts $f "\[Desktop Entry\]\nType=Application\nName=Decaid\nComment=Decent espresso app\nExec=\"$app\"\nTerminal=false\nCategories=Utility;"
	close $f
}

proc web_browser {url} {
    msg -INFO "Browser '$url'"
	if { [ifexists ::iwish 0] } {
		# iWish (iOS/iPadOS/simulator/Mac Catalyst): no `exec open` or Android
		# intents in the sandbox; open the URL via the borg shim (UIApplication).
		borg openurl $url
	} elseif { $::android == 1 } {
		#borg activity android.intent.action.VIEW $url text/html [list package com.android.chrome]
		borg activity android.intent.action.VIEW $url text/html 
	} elseif { $::tcl_platform(platform) eq "windows" } {
		eval exec [auto_execok start] $url
	} elseif { $::tcl_platform(os) eq "Darwin" } {
		eval exec open $url
	}		
}

proc font_width {untranslated_txt font} {
    set x [font measure $font -displayof .can [translate $untranslated_txt]]
    #if {$::android != 1} {    
        # not sure why font measurements are half off on osx but not on android
        return [expr {2 * $x}]
    #}
    return $x
}

proc array_item_difference {arr1 arr2 keylist} {
    upvar $arr1 a1
    upvar $arr2 a2
    foreach k $keylist {
        if {[ifexists a1($k)] != [ifexists a2($k)]} {
            return 1
        }
    }
    return 0
}


proc array_keyvalue_sorted_by_val_limited {arrname {sort_order -increasing} {limit -1} } {
    upvar $arrname arr
    foreach k [array names arr] {
        set k2 "$arr($k) $k"
        #set k2 "[format {"%0.12i"} $arr($k)] $k"
        set t($k2) $k
    }
    
    set toreturn {}

    set keys [lsort $sort_order -dictionary [array names t]]
    foreach k $keys {
        set v $t($k)
        lappend toreturn $v [lindex $k 0]
        if {$limit != -1 && [llength $toreturn] >= $limit} {
            break
        }
    }
    return $toreturn
}


proc shot_history_count_profile_use {} {

    set dirs [lsort -dictionary [glob -nocomplain -tails -directory "[data_directory]/history/" *.shot]]
    set dd {}
    foreach d $dirs {
        unset -nocomplain arr
        unset -nocomplain sett
        catch {
            array set arr [read_file "history/$d"]
            array set sett [ifexists arr(settings)]
        }
            if {[array size arr] == 0} {
                msg -ERROR "Corrupted shot history item during count: 'history/$d'"
                continue
            }

        #return
        set profile [ifexists sett(profile)]
        if {$profile != ""} {

            incr profile_all_shot_count($profile)
        }
    }

    # only keep the top 5 profiles in this global array, which will be marked with a heart symbol to indicate that they are the user's favrite profiles
    array set ::profile_shot_count [array_keyvalue_sorted_by_val_limited profile_all_shot_count -decreasing 6]
    if {[array size ::profile_shot_count] < 3} {
        # indicate that the DEFAULT profile is a favorite, if there are less than 3 faves, as it's a good basic choice
        array set ::profile_shot_count [list "default" 1]
        
    } 

    if {[array size ::profile_shot_count] < 3} {
        # indicate that the 'Blooming espresso' profile is a favorite, if there are less than 3 faves, as it's a good choice
        array set ::profile_shot_count [list "Blooming espresso" 1]
        
    } 

    if {[array size ::profile_shot_count] < 3} {
        # indicate that the 'Gentle and sweet' profile is a favorite, if there are less than 3 faves, as it's a good choice
        array set ::profile_shot_count [list "Gentle and sweet" 1]
    }
}


proc shot_history_upload_to_decent {} {

	return

	if {[ifexists ::settings(decent_login_password_encrypted)] != ""} {
		set result [fetch_decent_api "login_test"]
		if {$result == "0"  || $result == ""} {
			msg -INFO "shot_history_upload_to_decent: link to a Decent Espresso account no longer works, cannot upload history"
			return
		} else {
			# all good, decent login works
		}
	} else {
		msg -INFO "shot_history_upload_to_decent: this app is not linked to a Decent Espresso account, cannot upload history"
		return
	}

	set shots_uploaded_file "history/shots_uploaded_to_decent.tdb"
	set previously_uploaded_shots [read_file $shots_uploaded_file]
    set historical_shots [struct::set difference $previously_uploaded_shots [glob -nocomplain -tails -directory "[data_directory]/history/" *.shot]]


    set dirs $historical_shots
    set dd {}

    foreach d $dirs {
        set tailname [file tail $d]
        set newfile [file rootname $tailname]
        set fname "history/$newfile.csv" 
        if {[file exists $fname] != 1} {
            unset -nocomplain arr
            set txt ""
            catch {
            	set txt [read_file "history/$d"]
                array set arr $txt
            }
            if {[array size arr] == 0} {
                msg -ERROR "Corrupted shot history item: 'history/$d'"
                continue
            }

            if {[ifexists arr(uploaded_to_decent)] != 1} {
            	msg -INFO "Exporting history item: $fname"
	            #export_csv arr $fname
            	msg -INFO "shot_history_upload_to_decent: uploading $fname to Decent"
	            set result [upload_shot_to_decent $txt]
            } else {
            	# shot was previously uploaded to Decent, should have been in our cached list
            	msg -INFO "shot_history_upload_to_decent: shot $fname was previously uploaded to Decent, should have been in our cached list"
            	set result 1
            }	
            if {$result == 1} {
            	#set arr(uploaded_to_decent) 1
            	lappend previously_uploaded_shots $fname
            	write_file $fn "$txt\nuploaded_to_decent 1"
            } else {
            	msg -INFO "shot_history_upload_to_decent: failed to upload shot $fname to Decent"
            }
        }
    }

    # quicky cache of what files have already been uploaded, so we don't have to check every one 
    write_file $shots_uploaded_file $previously_uploaded_shots

    return 
}

proc upload_shot_to_decent {txt} {
	set result [fetch_decent_api "upload_shot"]
	return $result
}

proc fetch_decent_api { path } {
	set url "[decent_espresso_website_url]/support/api/$path"
	puts $url
	set reply [string trim [geturl_auth $url $::settings(decent_login_email) $::settings(decent_login_password_encrypted)]]

	puts "reply: '$reply'"
	return $reply
}

proc fetch_decent_de1_serial_numbers_for_current_login {} {
	return [fetch_decent_api "sn"]
	#return [split [fetch_decent_api "sn"] \n]
}


proc decent_login_status_show {} {

	if {[ifexists ::settings(decent_login_email)] != ""} {
		return [subst  {[translate "Logged in as:"] [ifexists ::settings(decent_login_email)]}]
	} 
	
	return [subst {\[[translate "Link your Decent Espresso Account"]\]}]
}



proc shot_history_export {} {

    # optionally disable this feature
    if {$::settings(enable_shot_history_export) != "1"} {    
        return
    }

    set dirs [lsort -dictionary [glob -nocomplain -tails -directory "[data_directory]/history/" *.shot]]
    set dd {}

    foreach d $dirs {
        set tailname [file tail $d]
        set newfile [file rootname $tailname]
        set fname "history/$newfile.csv" 
        if {[file exists $fname] != 1} {
            array unset -nocomplain arr
            catch {
                array set arr [read_file "history/$d"]
            }
            if {[array size arr] == 0} {
                msg -ERROR "Corrupted shot history item: 'history/$d'"
                continue
            }
            msg -INFO "Exporting history item: $fname"
            export_csv arr $fname
        }

        set enable_json_export_history 0
        if {$enable_json_export_history == 1} {
            set jsonfname "history/$newfile.json" 
            if {[file exists $jsonfname] != 1} {
                array unset -nocomplain arr
                set ftxt ""
                catch {
                    set ftxt [read_file "history/$d"]
                    array set arr $ftxt

                }
                if {[array size arr] == 0} {
                    msg -ERROR "Corrupted shot history item: 'history/$d'"
                    continue
                }
                msg -INFO "Exporting history item to JSON: $jsonfname"
                export_json $ftxt $jsonfname
            }
        }
    }

    return [lsort -dictionary -increasing $dd]
}

# Export one shot from memory, to a file
proc export_csv {arrname fn} {
    upvar $arrname arr
    set x 0
    set lines {}
    set lines [subst {espresso_elapsed,espresso_pressure,espresso_flow,espresso_flow_weight,espresso_temperature_basket,espresso_temperature_mix,espresso_weight\n}]

    set elapsed [llength $arr(espresso_elapsed)]
    for {set x 0} {$x < $elapsed} {incr x} {
        catch {
            set failed 1
            set line [subst {[lindex $arr(espresso_elapsed) $x],[lindex $arr(espresso_pressure) $x],[lindex $arr(espresso_flow) $x],[lindex $arr(espresso_flow_weight) $x],[lindex $arr(espresso_temperature_basket) $x],[lindex $arr(espresso_temperature_mix) $x],[lindex $arr(espresso_weight) $x]\n}]
            append lines $line
            set failed 0
        } err

        if {$failed == 1} {
            msg -ERROR "export_csv:" "$err: '$fn'"
        }

    }

    #set newfile "[file rootname $rootname].csv"
    msg -DEBUG "export_csv about to write"
    #write_file "history/$newfile" $lines
    write_file $fn $lines

}


proc dict2json {dictToEncode} {
    ::json::write object {*}[dict map {k v} $dictToEncode {
        set v [::json::write string $v]
    }]
}

# Export one shot from memory, to a file
proc export_json {ftxt fn} {
    package require json::write

    set d [dict create]
    foreach {k v} $ftxt {
        dict set d $k $v
    }
    set v [dict2json $d]

    msg -DEBUG "export_json about to write"
    write_file "$fn" $v
}
# Export one shot from memory, to an EEX format file
proc export_csv_common_format {arrname fn} {
    upvar $arrname arr
    set x 0
    set roast_date_seconds [clock seconds]
    catch {
        set roast_date_seconds [clock scan $::settings(roast_date)]
    }

    set lines [subst {information_type,elapsed,pressure,current_total_shot_weight,flow_in,flow_out,water_temperature_boiler,water_temperature_in,water_temperature_basket,metatype,metadata,comment
meta,,,,,,,,,Name,$::settings(god_espresso_name),text
meta,,,,,,,,,Description,$::settings(espresso_notes),text
meta,,,,,,,,,Date,[iso8601clock [clock seconds]],ISO8601 formatted date
meta,,,,,,,,,Operator,$::settings(my_name),text
meta,,,,,,,,,Espresso machine brand,Decent,text
meta,,,,,,,,,Espresso machine model,DE1+,text
meta,,,,,,,,,Basket diameter,58,number
meta,,,,,,,,,Basket make,,text
meta,,,,,,,,,Boiler temperature,$::settings(espresso_temperature),celsius
meta,,,,,,,,,Boiler Pressure,9,bar
meta,,,,,,,,,Brewing temperature,$::settings(espresso_temperature),celsius
meta,,,,,,,,,Roastery,$::settings(bean_brand),text
meta,,,,,,,,,Beans,$::settings(bean_type),text
meta,,,,,,,,,Roasting date,[iso8601clock $roast_date_seconds],ISO8601 formatted date
meta,,,,,,,,,Roast color,$::settings(roast_level),number in range 1 .. 10
meta,,,,,,,,,Grinder brand,$::settings(grinder_model),text
meta,,,,,,,,,Grinder model,$::settings(grinder_model),text
meta,,,,,,,,,Grinder setting,$::settings(grinder_setting),number
meta,,,,,,,,,Dose,$::settings(grinder_dose_weight),grounds weight in g
meta,,,,,,,,,Espresso weight,$::settings(drink_weight),drink weight in g
meta,,,,,,,,,Extraction time,[lindex $arr(espresso_elapsed) end],,sec
meta,,,,,,,,,TDS,,$::settings(drink_tds)
meta,,,,,,,,,EY,,$::settings(drink_ey)
meta,,,,,,,,,Unit system,metric,metric or imperial
meta,,,,,,,,,Attribution,Decent Espresso,
meta,,,,,,,,,Software,DE1+ App,
meta,,,,,,,,,Url,https://decentespresso.com/de1plus,
meta,,,,,,,,,Export version,1.1.0,
}]

#meta,,,,,,,,,Avarage flow rate,[round_to_two_digits [::math::statistics::mean $arr(espresso_flow)]],g/sec

    for {set x 0} {$x < [llength $arr(espresso_elapsed)]} {incr x} {
        set line [subst {[lindex $arr(espresso_elapsed) $x],[lindex $arr(espresso_pressure) $x],[lindex $arr(espresso_flow) $x],[lindex $arr(espresso_flow_weight) $x],[lindex $arr(espresso_temperature_basket) $x],[lindex $arr(espresso_temperature_mix) $x]\n}]

        append lines [subst {moment,[lindex $arr(espresso_elapsed) $x],[lindex $arr(espresso_pressure) $x],[lindex $arr(espresso_weight) $x],[lindex $arr(espresso_flow) $x],[lindex $arr(espresso_flow_weight) $x],[lindex $arr(espresso_temperature_mix) $x],[lindex $arr(espresso_temperature_mix) $x],[lindex $arr(espresso_temperature_basket) $x],,,,,\n}]

        #append lines $line
    }

    #set newfile "[file rootname $rootname].csv"
    msg -DEBUG "export_csv_common_format about to write"
    #write_file "history/$newfile" $lines
    write_file $fn $lines

}

#The following procedure is used to extract all ASCII string parts from the Unicode string. in tk_messageBox after rendering to Arabic they come reversed
#So this fix has been added
# It will give the pairs :  (ASCII string part | ASCII string starting index in the Unicode string) .
proc list_of_all_ascii_parts_a_unicode_string { arabic_string} {

set ascii_parts_list [list]
set length [string length $arabic_string]
    for {set i 0} {$i< $length} {incr i} {
        set start_of_ascii $i
        
        set end_of_ascii  $start_of_ascii 
        while {[string is ascii [
            string range $arabic_string $start_of_ascii $end_of_ascii]] ==  1
            && $i<$length}  {
          
                msg -DEBUG "list_of_all_ascii_parts_a_unicode_string:" [
                    string range $arabic_string $start_of_ascii $end_of_ascii]
                incr i
                incr end_of_ascii 
        }
        
        incr end_of_ascii -1
        
        set ascii_part [
            string range $arabic_string $start_of_ascii $end_of_ascii]
        
        if {[string trim $ascii_part] ne {}} {
          set ascii_parts_list [
              linsert $ascii_parts_list end [list $ascii_part $start_of_ascii]]
        }
    }
    return $ascii_parts_list
}

#a procedure to make Arabic readable when displayed in a Tk widget.
    
proc render_arabic args {

    set  arabic_string [lindex $args 0]
    set  is_messageBox [lindex $args 1]

    #The given of the problem is an Arabic sentence
    
    #Break the sentence into words
    set  words [split [string trim $arabic_string]]
    
    #Display the sentence the way TCL receives it
    #The problem is:
    #Tcl receives the Arabic letters: (i) in the reverse order (ii)
    #disconnected.  We want to re-render the Arabic to be displayed correctly
    #tk_messageBox -message $words
    
    #$count is the word index in the arabic sentence   
    set count 0
    
    #the following is just an example of how to get an arabic character index
    #number in the unicode character charts
    #set z {} ; foreach el [split ل {}] {puts [scan $el %c]}
     
    #foreach word in the arabic sentence 
    foreach word $words {
        if {[string is ascii $word]} {
            incr count
            continue
        } 
         
        #else {
        #    set splits [split $word "!@#$%^&*()_+-=~`123456790/\\"]
        #    if {[llength $splits] > 1} {
        #        set split_counter 0
        #        foreach splitting $splits {
        #            set splitting [render_arabic $splitting]
        #            lset splits $split_counter $splitting
        #            incr split_counter
        #        }
        #        set word [join splits]
        #        incr count
        #        continue
        #    }
        #}
         
        #1-get the  substring in the word without the last letter
        #we will deal with the connection of the last letter later
        set original_word $word
        set sub_word [string range $word 0 end-1]
        
        #All the letters from baa2 to yaa2 when they are NOT the last letter;
        #TCL initially has and reads them in their isolated form as in ل م س;
        #they must be converted into their initial form e.g ل م س
        #so replace and convert every occurrence of each of such letters

        #Also other Arabic-like characters like Urdu, Persian, Kurdish... etc, 
        #You may add them similarly over here
        
        set sub_word [ string map {\u0628 \ufe91} $sub_word] ;#ba2
        set sub_word [ string map {\u062A \ufe97} $sub_word] ;#Ta2
        set sub_word [ string map {\u062B \ufe9b} $sub_word] ;#thaa2
        set sub_word [ string map {\u062C \ufe9f} $sub_word] ;#Jeem
        set sub_word [ string map {\u062d \ufea3} $sub_word] ;#7aa2
        set sub_word [ string map {\u062e \ufeA7} $sub_word] ;#5aa2
        set sub_word [ string map {\u0633 \ufeb3} $sub_word] ;#seen
        set sub_word [ string map {\u0634 \ufeb7} $sub_word] ;#sheen
        set sub_word [ string map {\u0635 \ufebb} $sub_word] ;#SSaad
        set sub_word [ string map {\u0636 \ufebf} $sub_word] ;#DDhahd
        set sub_word [ string map {\u0637 \ufec3} $sub_word] ;#TTaa2
        set sub_word [ string map {\u0638 \ufec7} $sub_word] ;#tthaa2 Zah
        set sub_word [ string map {\u0639 \ufeCb} $sub_word] ;#3eyn
        set sub_word [ string map {\u063A \ufeCF} $sub_word] ;#ghyn
        set sub_word [ string map {\u0641 \ufeD3} $sub_word] ;#faa2
        set sub_word [ string map {\u0642 \ufeD7} $sub_word] ;#quaaf
        set sub_word [ string map {\u0643 \ufeDb} $sub_word] ;#kaaf
        set sub_word [ string map {\u0644 \ufedf} $sub_word] ;#lam
        set sub_word [ string map {\u0645 \ufee3} $sub_word] ;#meem
        set sub_word [ string map {\u0646 \ufee7} $sub_word] ;#noon
        set sub_word [ string map {\u0647 \ufeeb} $sub_word] ;#haa2
        set sub_word [ string map {\u064A \ufef3} $sub_word] ;#yaa2
        set sub_word [ string map {\u0626 \ufe8b} $sub_word] ;#hamza 3ala nabera (initial form of yaa2)
        
        #now replace the whole part of the word that excludes the last letter
        #with the conversion done above
        
        set word [string replace $word 0 end-1 $sub_word]
        
        #The following list of characters are the characters initial form
        #mentioned above + the tatweel chacracter
        set initials [list \u0640 \ufe90 \ufe97 \ufe9b \ufe9f \ufea3 \ufeA7 \
            \ufb3 \ufeb7 \ufebb \ufebf \ufec3 \ufec7 \ufeCb \ufeCF \ufeD3 \
            \ufeD7 \ufeDb \ufedf \ufee3 \ufee7 \ufeeb \ufef3]
        
     
        #find the character before the last.
        
        set before_last_char [string index $word end-1]

        #for debugging purposes just print the character before the last.
        
        #and try to see if  the character before the last is a word in the list
        #$initials defined in the previous line.
        #and if its true, then convert the last character to it's final linked
        #form
        #this way they will be joined
        if {[lsearch -ascii -inline $initials $before_last_char]
            eq $before_last_char} {
            
            #now get also last chacracter
            set last_character [string index $word end]
            
            #print it for debugging purposes
            
            #just to make sure that we we are matching correctly print the unicode
            #index number of the character
            if {[string is ascii $last_character]} {
                set before_last_char [render_arabic $before_last_char]
            }
            
            #\u0627 {
            #    #aleph
            #    set word [ string replace $word end end \ufe8e ]
            #}
            #now convert the last character into its final linked form
            switch -- $last_character {
                \u0628 {
                    #baa2
                    set word [string replace $word end end \ufe90]
                }
                \u0629 {
                    #taa2 marbootta
                    set word [string replace $word end end \ufe94]
                }
                \u062A {
                    #ta2 maftoo7a
                    set word [string replace $word end end \ufe96]
                }
                \u062B {
                    #thaa2
                    set word [string replace $word end end \ufe9A]
                }
                \u062c {
                    #jeem
                    set word [string replace $word end end \ufe9e]
                    msg -DEBUG "render_arabic \\u062B:" $word
                }
                \u062d {
                    #7aa2
                    set word [string replace $word end end \ufeA2]
                }

                \u062e {
                    #5aa2
                    set word [string replace $word end end \ufea6]
                }

                \u062f {
                    #dal
                    set word [string replace $word end end \ufeaa]
                }

                \u0630 {
                    #tthal
                    set word [string replace $word end end \ufeac]
                }
                \u0631 {
                    #raa2
                    set word [string replace $word end end \ufeae]
                }
                \u0632 {
                    #zyn
                    set word [string replace $word end end \ufeaf]
                }

                \u0633 {
                    #seen
                    set word [string replace $word end end \ufeb2]
                }
                \u0634 {
                    #sheen
                    set word [string replace $word end end \ufeb6]
                }
                \u0635 {
                    #ssaad
                    set word [string replace $word end end \ufeba]
                }
                \u0636 {
                    #ddaad
                    set word [string replace $word end end \ufebe]
                }
                \u0637 {
                    #ttaa2
                    set word [string replace $word end end \ufec2]
                }
                \u0638 {
                    #tthaa2
                    set word [string replace $word end end \ufec8]
                }
                \u0639 {
                    #3ayn
                    set word [string replace $word end end \ufeca]
                }
                \u063a {
                    #ghyn
                    set word [string replace $word end end \ufece]
                }
                \u0641 {
                    #faa2
                    set word [string replace $word end end \ufed2]
                }
                \u0642 {
                    #quaaf
                    set word [string replace $word end end \ufed6]
                }
                \u0643 {
                    #kaaf
                    set word [string replace $word end end \ufeda]
                }
                  \u0644 {
                    #laam
                    set word [ string replace $word end end \ufede]
                }
                \u0645 {
                    #meem
                    set word [string replace $word end end \ufee2]
                }
                \u0646 {
                    #noon
                    set word [string replace $word end end \ufee6]
                }
                \u0647 {
                    #haa2
                    set word [string replace $word end end \ufeea]
                }
                \u0648 {
                    #waaw
                    set word [string replace $word end end \ufeee]
                }
                \u0624 {
                    #waaw with hamza above
                    set word [ string replace $word end end \ufe86]
                }
                \u0649 {
                    #alef maqsura
                    set word [string replace $word end end \ufef0]
                }
                \u064a {
                    #yaa2
                    set word [string replace $word end end \ufef1]
                }
                default {
                    #default is nothing to do
                }
            }
     
        }
        # end of if the character before the last is a member of the list
        # $initials
         
        #now reverse every occurrence of the word for correct displaying on the
        #screen

        set failed 1
        catch {
            set arabic_string [regsub -all "\\m$original_word\\M" $arabic_string $word]
            set failed 0
        } err

        if {$failed == 1} {
	    #
	    # Here have to hope that the string is "printable"
	    #
            msg -ERROR "render_arabic failed: $err: '$arabic_string'"
        }

        #add and replace the corrected/conversion-of word with malformed one. in
        #the arabic sentence
        #the whole words in the sentence yet are still in the reverse order
        #lset words $count $word
        
        #move to the  next word
        incr count
    }
    
    #The following 2 line is left for you to see the final result. just remove
    #the comment sign (#)
    #tk_messageBox -message $words
    
    #reverse the whole string
    set arabic_string [string reverse $arabic_string]
     
    #If you see that the ASCII string parts of the whole Arabic/Unicode are
    #reversed, then add another one and only one additional parameter to the
    #Arabic/Unicode string and set it only to
    #"1" (the number ONE).

    if { $is_messageBox ==1 } {
    foreach part [list_of_all_ascii_parts_a_unicode_string $arabic_string] {
        set part_string [string reverse [ lindex $part 0 ]]
        set start_of_ascii [ lindex $part 1 ]
        set length_part_string [string length $part_string]
        
        set arabic_string [string replace $arabic_string $start_of_ascii [expr $start_of_ascii + $length_part_string -1] $part_string]
      
    }
  }
  return $arabic_string 
}

proc iso8601clock {{now {}}} {
    if {$now == ""} {
        set now [clock seconds]
    }

    return [clock format $now -format "%Y-%m-%dT%H:%M:%SZ" -gmt 1 ]
}

proc iso8601stringparse {in} {
    set date ""
    set time ""
    regexp {([0-9-]+)T([0-9:]+)\.?[0-9]+?Z} $in discard date time
    if {$date == ""} {
        msg -ERROR "No date found in: '$in'"
        return 0
    }
    if {$time == ""} {
        msg -ERROR "No time found in: '$in'"
        return 0
    }
    set timestring "$date $time UTC"
    return [clock scan $timestring]
}

proc zero_pad {number len} {

	# handle non integers
	if {[round_to_integer $number] != $number} {
		set parts [split $number .]

	    set out [lindex $parts 0]
	    while {[string length $out] < $len} {
	        set out "0$out"
	    }

	    if {[lindex $parts 1] != ""} {
	    	append out ".[lindex $parts 1]"
	    }
	    return $out
	} 

    set out $number
    while {[string length $out] < $len} {
        set out "0$out"
    }
    return $out
}


# similar to wrapped_string_part{} but looks for a / in the title, and uses that as the delimeter if it is there, otherwise wrapping as per normal
# useful for espresso profiles, which contain a category/ in their title
proc wrapped_profile_string_part {input threshold partnumber} {

    set slashpos [string first / $input]
    if {$slashpos != -1} {
        if {$partnumber == 0} {
            return [subst {[string range [string range $input 0 $slashpos] 0 $threshold]}]
        } else {
            return [subst {[string range [string range $input $slashpos+1 end] 0 $threshold]}]
        }
    } 
    set w [wrapped_string_part $input $threshold $partnumber]
    return $w
}

proc wrapped_string_part {input threshold partnumber} {
    if {[string length $input] == [expr {1 + $threshold}] } {
        # wrap algorithm seems to chop off last character if there is just 1 character too many, so 
        # work around that by adding a space when needed.
        append input " "
    }
    set l [wrap_string $input $threshold 1]
    return [lindex $l $partnumber]
}

##
# wrap_string --- line wraps a given paragraph of text
#
# DESCRIPTION
#
# This function will line wrap the given text paragraph.
#
# PROTOTYPE
#
# [proc text::wrap_string {input {threshold 75}}]
#
# EXAMPLE
#
# [
#    set para "asdfas dasdf klasljdf aslkdfj alk jsdlfkja sld kfaslkdfj laksdj flas dfla jsdlfj alskdj flaksj dflkaj sdlfkj asdf\naa sdfhakj sdfkjah sdkfh asf\n\nasjdf ajksdh fkjash dfkha sdfh aksjdh fkjash df\nasdf akjsdhf kjha sdkfja hsdkfhas\nasdfasdf"
#    puts $para
#    puts "================================="
#    set newpara [wrap_string $para]
#    puts $newpara
# ]
#
##
# wraps a string to be no wider than 80 columns by inserting line breaks
proc wrap_string {input {threshold 75} {returnlist 0}} {
    set result_rows [list]
    set start_of_line_index 0

    # john there's a bug in this proc, which I borrowed from the tcl wiki and did not write.  
    # A string of length theshold+1 gets truncated by 1 character
    # this "if" statement is a work around, where we simply accept a +1 overage on the threshold, instead of wrapping it
    if {([string length $input] - 1) <= $threshold} {
        #return $input
    }

    while 1 {
        
        set this_line [string range $input $start_of_line_index [expr $start_of_line_index + $threshold - 1]]
        if { $this_line == "" } {
            if {$returnlist == 0} {
                return [join $result_rows "\n"]
            } else {
                return $result_rows
            }
        }
        
        set first_new_line_pos [string first "\n" $this_line]
        if { $first_new_line_pos != -1 } {
            # there is a newline
            lappend result_rows [string range $input $start_of_line_index [expr $start_of_line_index + $first_new_line_pos - 1]]
            set start_of_line_index [expr $start_of_line_index + $first_new_line_pos + 1]
            continue
        }
        if { [expr $start_of_line_index + $threshold + 1] >= [string length $input] } {
            # we're on the last line and it is < threshold so just return it
            lappend result_rows $this_line
            #return [join $result_rows "\n"]
            if {$returnlist == 0} {
                return [join $result_rows "\n"]
            } else {
                return $result_rows
            }
        }
        
        set last_space_pos [string last " " $this_line]
        if { $last_space_pos == -1 } {
            # no space found!  Try the first space in the whole rest of the string
            set next_space_pos [string first " " [string range $input $start_of_line_index end]]
            set next_newline_pos [string first "\n" [string range $input $start_of_line_index end]]
            if {$next_space_pos == -1} {
                set last_space_pos $next_newline_pos
                
            } elseif {$next_space_pos < $next_newline_pos} {
                set last_space_pos $next_space_pos
                
            } else {
                set last_space_pos $next_newline_pos
            }
            
            if { $last_space_pos == -1 } {
                # didn't find any more whitespace, append the whole thing as a line
                lappend result_rows [string range $input $start_of_line_index end]
                if {$returnlist == 0} {
                    return [join $result_rows "\n"]
                } else {
                    return $result_rows
                }
                #return [join $result_rows "\n"]
            } 
        }
        
        # OK, we have a last space pos of some sort
        set real_index_of_space [expr $start_of_line_index + $last_space_pos]
        lappend result_rows [string range $input $start_of_line_index [expr $real_index_of_space - 1]]
        set start_of_line_index [expr $start_of_line_index + $last_space_pos + 1]
    }
    
}

proc zero_if_empty {in} {
	puts "in: $in"
	if {$in == ""} {
		puts "returning 0"
		return 0
	}
	return $in
}

proc toggle_0_1 {in} {
	if {$in == 1} {
		return 0
	}
	return 1

}

proc geturl_auth {url username password {postcontents {}} } {
    #puts "geturl_auth $url $username $password"
    
    #set auth "Basic [base64::encode $username:$password]"
	set res ""
    set tok ""
	catch {

		set auth "Basic [binary encode base64 $username:$password]"

		if {$postcontents == ""} {
		    set headerl [list Authorization $auth]
            set tok [http::geturl $url -headers $headerl -timeout 10000]
	    } else {
            set headerl [list Authorization $auth]
            # The argument is plain text; no base64-transfer header is needed.
            set tok [::http::geturl $url -headers $headerl -type "text/plain" \
                -query $postcontents -timeout 10000]

	    }
        if {[http::status $tok] eq "ok"} {
            set res [http::data $tok]
        }
	}
    # Release an owned token even if status/data handling raises an error.
    if {$tok ne ""} {catch {http::cleanup $tok}}
    return $res
}


proc decent_espresso_website_url {} {
    #return "http://localhost:8000"

    return "http://decentespresso.com"
}

proc number_of_preinfusion_steps {} {

	set profile_type [::profile::fix_profile_type [ifexists ::settings(settings_profile_type)]]

	if { $profile_type eq "settings_2a" || $profile_type eq "settings_2b" } {
		set preinfusion_end_step 1

		if {[ifexists ::settings(preinfusion_time)] == 0} {
			# if preinfusion is disabled then assume none
			set preinfusion_end_step 0
		}

		if {[ifexists ::settings(insert_preinfusion_pause)] == 1} {
			incr preinfusion_end_step 
		}

		if {[ifexists ::settings(espresso_temperature_steps_enabled)] == 1} {
			incr preinfusion_end_step
		}
		
	} else {
		set preinfusion_end_step [ifexists ::settings(final_desired_shot_volume_advanced_count_start)]
	}

	#msg -INFO "number_of_preinfusion_steps: $preinfusion_end_step"

	return $preinfusion_end_step
}

proc tablet_is_samsung_brand {} {
	if {[string first "samsung" [string tolower [borg osbuildinfo]]] == -1} {
		return 0
	}
	return 1
}

##############################################################################################################################################################################################################################################################################
# Non-blocking HTTP POST/GET for plugins (shot_upload, visualizer_upload).
#
#   decent_http_async <url> <callback> ?-body <bytes>? ?-headers {"Name: value" ...}? ?-timeout <secs>? ?-connecttimeout <secs>? ?-useragent <ua>?
#
# Runs the transfer on libcurl's multi interface and drives it with short `after` polls, so the Tk event
# loop -- and the UI -- keeps running for the whole transfer. When it finishes, <callback> is evaluated at
# global level with one dict appended:  ncode <HTTP status, 0 if none>  body <response, decoded as UTF-8>  error <"" or message>
# The callback always runs from the event loop, never before decent_http_async returns.
#
# -body is sent as BYTES (POST). Pass binary data (e.g. [zlib gzip ...]) as-is, and convert text with
# [encoding convertto utf-8 ...] first. Without -body the request is a GET.
#
# Returns 1 when the transfer was started, 0 when TclCurl is unavailable or the handle could not be set up
# (the callback is then NOT called, and the caller should fall back to ::http).
#
# Why not simpler TclCurl calls:
#  - `$easy perform` blocks the event loop for the whole transfer.
#  - TclCurl's `$multi auto` event source select()s for up to 1 s per check (generic/multi.c,
#    curlMultiGetActiveTransfers), which freezes the UI in 1-second chunks while waiting on the server.
#  - `-postfields` goes through Tcl_GetString(), which re-encodes every byte >= 0x80 of a binary body as two
#    bytes, so a gzip body arrives corrupt. -readproc uses Tcl_GetByteArrayFromObj() and is binary-safe.
#
# Caveat: libcurl's DNS lookup is still blocking (no c-ares in our builds); normally a few ms.
##############################################################################################################################################################################################################################################################################

namespace eval ::decent_http_async {
    variable seq 0
    # per-transfer state, keyed by id: easy multi callback body offset deadline
    variable xfer
    array set xfer {}
    # poll interval while a transfer is running, in ms
    variable poll_ms 25
}

proc decent_http_async {url callback args} {
    array set opt {-body {} -headers {} -timeout 30 -connecttimeout 15 -useragent "de1app" -post 0}
    foreach {k v} $args {
        if {![info exists opt($k)]} { error "decent_http_async: unknown option $k" }
        set opt($k) $v
    }
    if {[llength $args] % 2} { error "decent_http_async: options must be key/value pairs" }
    if {[dict exists $args -body]} { set opt(-post) 1 }

    if {[catch {package require TclCurl}]} { return 0 }

    set id [incr ::decent_http_async::seq]
    # TclCurl only fills -bodyvar after an easy `perform`, never on the multi interface, so collect the
    # response with -writeproc. It is invoked as a bare command name (no extra args), hence one proc per transfer.
    set ::decent_http_async::resp$id ""
    proc ::decent_http_async::_w$id {data} "append ::decent_http_async::resp$id \$data"
    set easy ""
    set multi ""
    if {[catch {
        set easy [curl::init]
        $easy configure -url $url -writeproc ::decent_http_async::_w$id \
            -useragent $opt(-useragent) -connecttimeout $opt(-connecttimeout) -timeout $opt(-timeout) \
            -failonerror 0 -followlocation 1 -nosignal 1
        if {[llength $opt(-headers)]} { $easy configure -httpheader $opt(-headers) }
        if {$opt(-post)} {
            $easy configure -post 1 -postfieldsize [string length $opt(-body)] \
                -readproc [list ::decent_http_async::_read $id]
        }
        if {[string match -nocase "https:*" $url]} {
            set ca "[homedir]/allcerts.pem"
            if {[file exists $ca]} { $easy configure -sslverifypeer 1 -cainfo $ca }
        }
        set multi [curl::multiinit]
        $multi addhandle $easy
    } err]} {
        catch { msg -WARNING "decent_http_async: could not set up transfer for '$url': $err" }
        if {$multi ne ""} { catch { $multi removehandle $easy }; catch { $multi cleanup } }
        if {$easy ne ""} { catch { $easy cleanup } }
        unset -nocomplain ::decent_http_async::resp$id
        catch { rename ::decent_http_async::_w$id {} }
        return 0
    }

    # libcurl enforces -timeout itself; the deadline is only a backstop so a wedged handle can never poll forever.
    set deadline [expr {[clock milliseconds] + ($opt(-timeout) + $opt(-connecttimeout) + 10) * 1000}]
    set ::decent_http_async::xfer($id) [dict create easy $easy multi $multi callback $callback \
        body $opt(-body) offset 0 deadline $deadline]
    after 0 [list ::decent_http_async::_poll $id]
    return 1
}

# libcurl asks for the next chunk of the POST body (at most $size bytes).
proc ::decent_http_async::_read {id size} {
    variable xfer
    if {![info exists xfer($id)]} { return "" }
    set off [dict get $xfer($id) offset]
    set chunk [string range [dict get $xfer($id) body] $off [expr {$off + $size - 1}]]
    dict set xfer($id) offset [expr {$off + [string length $chunk]}]
    return $chunk
}

proc ::decent_http_async::_poll {id} {
    variable xfer
    variable poll_ms
    if {![info exists xfer($id)]} { return }
    set multi [dict get $xfer($id) multi]
    set easy  [dict get $xfer($id) easy]

    set running 1
    set err ""
    if {[catch { set running [$multi perform] } e]} {
        set running 0
        set err "curl multi perform failed: $e"
    } elseif {$running < 0} {
        set running 0
        set err "curl multi perform failed"
    } elseif {$running > 0 && [clock milliseconds] > [dict get $xfer($id) deadline]} {
        set running 0
        set err "timed out"
    }
    if {$running > 0} {
        after $poll_ms [list ::decent_http_async::_poll $id]
        return
    }

    # Finished (or failed). Collect the per-transfer result code, then release everything before the callback.
    if {$err eq ""} {
        if {![catch { $multi getinfo } info] && [llength $info] >= 3} {
            set exitcode [lindex $info 2]
            if {$exitcode != 0} {
                set err "curl error $exitcode"
                catch { set err "curl error $exitcode: [curl::easystrerror $exitcode]" }
            }
        }
    }
    set ncode 0
    catch { set ncode [$easy getinfo responsecode] }
    # response arrives as raw bytes; servers we talk to answer in UTF-8
    set body [set ::decent_http_async::resp$id]
    catch { set body [encoding convertfrom utf-8 $body] }
    set callback [dict get $xfer($id) callback]

    catch { $multi removehandle $easy }
    catch { $easy cleanup }
    catch { $multi cleanup }
    unset -nocomplain xfer($id) ::decent_http_async::resp$id
    catch { rename ::decent_http_async::_w$id {} }

    if {[catch { uplevel #0 [linsert $callback end [dict create ncode $ncode body $body error $err]] } cberr]} {
        catch { msg -ERROR "decent_http_async: callback failed: $cberr" }
    }
}

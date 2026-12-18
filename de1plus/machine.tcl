package provide de1_machine 1.2

package require de1_comms 1.1
package require de1_logging 1.0

###
### NB: The array ::de1() is a global variable and not in the namespace ::de1
###
###     The namespace ::de1 is described after the existing globals
###


#set ::debugging 0

# ray's DE1 address (usb key #?)
# de1_address "EE:01:68:94:A5:48"

# john's DE1 (usb key #2)
#	de1_address "C5:80:EC:A5:F9:72"

# USB KEY #1
# de1_address "C1:80:A7:32:CD:A3"

#	de1_address "C1:80:A7:32:CD:A3"
#	has_flowmeter 0


array set ::de1 {
	firmware_crc ""
	current_frame_number 0
	in_eco_steam_mode 0
	calibration_pressure {}
	steam_eco_temperature 136
	steam_eco_delay_seconds 600
	calibration_temperature {}
	calibration_flow {}
	factory_calibration_pressure {}
	factory_calibration_temperature {}
	factory_calibration_flow {}
	scale_max_connection_retry_attempts 20
	advanced_shot_moveone_enabled 1
  found    0
  decentscale_timer_on 0
  bluetooth_scale_connection_attempts_tried 0
  battery_discharging 0
  refill_kit_detected {}
  scanning 1
  usb_charger_on 1
  device_handle 0
  scale_battery_level 100
  scale_fw_version 0
  scale_usb_powered 0
  language_rtl 0
  scale_device_handle 0
  decentscale_device_handle 0
	suuid "0000A000-0000-1000-8000-00805F9B34FB"
	sinstance 12
	cuuid "0000A002-0000-1000-8000-00805F9B34FB"
	cuuid_01 "0000A001-0000-1000-8000-00805F9B34FB"
	cuuid_02 "0000A002-0000-1000-8000-00805F9B34FB"
	cuuid_05 "0000A005-0000-1000-8000-00805F9B34FB"
	cuuid_06 "0000A006-0000-1000-8000-00805F9B34FB"
	cuuid_09 "0000A009-0000-1000-8000-00805F9B34FB"
	cuuid_0A "0000A00A-0000-1000-8000-00805F9B34FB"
	cuuid_0B "0000A00B-0000-1000-8000-00805F9B34FB"
	cuuid_0C "0000A00C-0000-1000-8000-00805F9B34FB"
	cuuid_0D "0000A00D-0000-1000-8000-00805F9B34FB"
	cuuid_0E "0000A00E-0000-1000-8000-00805F9B34FB"
	cuuid_0F "0000A00F-0000-1000-8000-00805F9B34FB"
	cuuid_10 "0000A010-0000-1000-8000-00805F9B34FB"
	cuuid_11 "0000A011-0000-1000-8000-00805F9B34FB"
	cuuid_12 "0000A012-0000-1000-8000-00805F9B34FB"
	cuuid_13 "0000A013-0000-1000-8000-00805F9B34FB"
	cuuid_skale_EF80 "0000EF80-0000-1000-8000-00805F9B34FB"
	cuuid_skale_EF81 "0000EF81-0000-1000-8000-00805F9B34FB"
	cuuid_skale_EF82 "0000EF82-0000-1000-8000-00805F9B34FB"
	suuid_skale "0000FF08-0000-1000-8000-00805F9B34FB"
	cuuid_decentscale_read "0000FFF4-0000-1000-8000-00805F9B34FB"
	cuuid_decentscale_write "000036F5-0000-1000-8000-00805F9B34FB"
	cuuid_decentscale_writeback "83CDC3D4-3BA2-13FC-CC5E-106C351A9352"
	suuid_decentscale "0000FFF0-0000-1000-8000-00805F9B34FB"
	cuuid_acaia_ips_age "00002A80-0000-1000-8000-00805F9B34FB"
	suuid_acaia_ips "00001820-0000-1000-8000-00805F9B34FB"
	cuuid_acaia_pyxis_status "49535343-1E4D-4BD9-BA61-23C647249616"
	cuuid_acaia_pyxis_cmd "49535343-8841-43F4-A8D4-ECBE34729BB3"
	suuid_acaia_pyxis "49535343-FE7D-4AE5-8FA9-9FAFD205E455"
	suuid_felicita "0000FFE0-0000-1000-8000-00805F9B34FB"
	cuuid_felicita "0000FFE1-0000-1000-8000-00805F9B34FB"
	cuuid_bookoo "0000FF11-0000-1000-8000-00805F9B34FB"
	cuuid_bookoo_cmd "0000FF12-0000-1000-8000-00805F9B34FB"
	suuid_bookoo "00000FFE-0000-1000-8000-00805F9B34FB"
	cuuid_atomheart_eclair "AD736C5F-BBC9-1F96-D304-CB5D5F41E160"
	cuuid_atomheart_eclair_cmd "4F9A45BA-8E1B-4E07-E157-0814D393B968"
	suuid_atomheart_eclair "B905EAEA-2E63-0E04-7582-7913F10D8F81"
	suuid_hiroiajimmy "06C31822-8682-4744-9211-FEBC93E3BECE"
	cuuid_hiroiajimmy_cmd "06C31823-8682-4744-9211-FEBC93E3BECE"
	cuuid_hiroiajimmy_status "06C31824-8682-4744-9211-FEBC93E3BECE"
	suuid_eureka_precisa "0000FFF0-0000-1000-8000-00805F9B34FB"
	cuuid_eureka_precisa_status "0000FFF1-0000-1000-8000-00805F9B34FB"
	cuuid_eureka_precisa_cmd "0000FFF2-0000-1000-8000-00805F9B34FB"
	suuid_solo_barista "0000FFF0-0000-1000-8000-00805F9B34FB"
	cuuid_solo_barista_status "0000FFF1-0000-1000-8000-00805F9B34FB"
	cuuid_solo_barista_cmd "0000FFF2-0000-1000-8000-00805F9B34FB"
	suuid_smartchef "0000FFF0-0000-1000-8000-00805F9B34FB"
	cuuid_smartchef_status "0000FFF1-0000-1000-8000-00805F9B34FB"
	cuuid_smartchef_cmd "0000FFF2-0000-1000-8000-00805F9B34FB"
	suuid_difluid "000000EE-0000-1000-8000-00805F9B34FB"
	cuuid_difluid "0000AA01-0000-1000-8000-00805F9B34FB"
	suuid_varia_aku "0000FFF0-0000-1000-8000-00805F9B34FB"
	cuuid_varia_aku "0000FFF1-0000-1000-8000-00805F9B34FB"
	cuuid_varia_aku_cmd "0000FFF2-0000-1000-8000-00805F9B34FB"
	suuid_timemore_dot "0000FFF0-0000-1000-8000-00805F9B34FB"
	cuuid_timemore_dot_status "0000FFF1-0000-1000-8000-00805F9B34FB"
	cuuid_timemore_dot_cmd "0000FFF2-0000-1000-8000-00805F9B34FB"


	cinstance 0
	fan_threshold 0
	tank_temperature_threshold 0
	listbox_global_width_multiplier 1
	pressure 0
	head_temperature 0
	mix_temperature 0
	flow 0
	currently_erasing_firmware 0
	currently_updating_firmware {}
	flow_delta 0
	pressure_delta 0
	timer 0
	hertz 50
	volume 0
	shot_session_id 0
	wrote 0
	cmdstack {}
	widget_current_profile_name_color_normal "#ff6b6b"
	widget_current_profile_name_color_changed "#969eb1"
	water_level_mm_correction 5
	app_autostop_triggered True
	app_stepskip_triggered False
	water_level_full_point 40
	connect_time 0
	water_level 20
	firmware_bytes_uploaded 0
	firmware_update_size 0
	firmware_update_button_label "Firmware Update"
	app_update_button_label ""
	state 0
	substate 0
	current_context ""
	serial_number 0
	scale_sensor_weight 0
	scale_weight {}
	scale_timestamp 0
	scale_weight_rate 0
	scale_weight_rate_raw 0
	integrated_scale_flow 0
	integrated_scale_weight 0
	final_water_weight 0
	voltage 110
	has_catering_kit 0
	has_plumbing_kit 0
	max_pressure 12.0
	max_flowrate 12.0
	max_flowrate_v11 20
	ble_protocol_version 1
	version ""
	min_temperature 80
	max_temperature 100
	goal_flow 2
	GroupPressure 0
	goal_pressure 6
	goal_temperature 90
	water_level_percent 0
	water_heater_wattage 1500
	steam_heater_wattage 1500
	group_heater_wattage 500
	maxpressure 10
	steam_min_temperature 120
	steam_max_temperature 170
	water_min_temperature 20
	water_max_temperature 95
	preinfusion_volume 0
	pour_volume 0
	water_time_min 1
	steam_time_min 1
	steam_time_max 255
	last_ping 0
	steam_heater_temperature 150
	connectivity "ble"
}

set ::de1(last_ping) [clock seconds]

set ::globals(time_last_idle_update) [clock seconds]

set ::de1(maxpressure) 12 


if {$android == 0 && $undroid == 0} {
	package require tkblt
}

if {$android == 0 || $undroid == 1} {
	# no 'borg' or 'ble' commands, so emulate
    android_specific_stubs
}

array set ::de1_cuuids_to_command_names {
	$::de1(cuuid_01) Version
	$::de1(cuuid_02) RequestedState
	#$::de1(cuuid_03) SetTime
	#$::de1(cuuid_04) ShotDirectory
	$::de1(cuuid_05) ReadFromMMR
	$::de1(cuuid_06) WriteToMMR
	#$::de1(cuuid_07) ShotMapRequest
	#$::de1(cuuid_08) DeleteShotRange
	$::de1(cuuid_09) FWMapRequest
	$::de1(cuuid_0A) Temperatures
	$::de1(cuuid_0B) ShotSettings
	$::de1(cuuid_0C) DeprecatedShotDesc
	$::de1(cuuid_0D) ShotSample
	$::de1(cuuid_0E) StateInfo
	$::de1(cuuid_0F) HeaderWrite
	$::de1(cuuid_10) FrameWrite
	$::de1(cuuid_11) WaterLevels
	$::de1(cuuid_12) Calibration
	$::de1(cuuid_13) BengleShotSample
}

array set ::de1_command_names_to_cuuids [reverse_array ::de1_cuuids_to_command_names]

array set ::settings {
	enable_rise 0
	use_simulated_data 1
	do_realtime_espresso_simulation 1
	dim_screen_when_battery_low 1
	smart_battery_charging 1
	force_fw_update 0
	preset_counter 1
	screen_size_width {}
	steam_two_tap_stop 0
	ble_debug 0
	cupwarmer_temp 70
	steam_stop_mode "time"
	target_milk_temp 60
	cupwarmer_enable 0
	cupwarmer_prewarm_enable 0
	cupwarmer_prewarm_minutes 30
	tank_desired_water_temperature 0
	screen_size_height {}
	log_enabled True
	app_updates_beta_enabled 0
	current_frame_description {}
	refill_kit_override 2
	mmr_enabled 0	
	default_font_calibration 0.5
	show_elapsed_time_to_load_pages 0
	benchmark_gui 0
	log_fast 0
	use_finger_down_for_tap 1
	linear_resistance_adjustment 1
	resistance_curve 0
	weight_detail_curve 0
	language en
	display_time_in_screen_saver 0
	enable_sounds 0
	insert_preinfusion_pause 0
	eco_steam 0
	steam_over_temp_threshold 180
	disable_long_press 0
	steam_over_pressure_threshold 8
  model "DE1"	
	chart_total_shot_flow 1
	app_auto_update 1
	steam_over_pressure_count_trigger 10
	keep_scale_on 0
	do_async_update_check 0
	heater_voltage ""
	steam_over_temp_count_trigger 10
	go_idle_before_all_operations 0
	mark_most_popular_profiles_used 0
	active_settings_tab settings_2a
	espresso_temperature_steps_enabled 0
	chart_total_shot_weight 1
	calibration_flow_multiplier "1.000"
	phase_1_flow_rate 20
	espresso_clock 0
	phase_2_flow_rate 40
	dui_number_editor_previous_values {}
	ghc_mode 0
	fan_threshold 60
	steam_flow 70
	hotwater_flow 10
	flush_flow 6.0
	steam_disabled 0
	flush_seconds 5.0
	color_stage_1 "#c8e7d5"
	color_stage_2 "#efdec2"
	hot_water_idle_temp "990"
	espresso_warmup_timeout "10"
	color_stage_3 "#edceca"
	start_espresso_only_if_scale_connected 0
	logfile "log.txt"
	firmware_sha {}
	water_refill_point 5
	led_front_awake_colour "#191919"
	led_rear_awake_colour "#191919"
	led_front_sleep_colour "#000000"
	led_rear_sleep_colour "#000000"
	led_target_mode "both"
	max_steam_pressure 3
	mmr_enabled 0
	insight_skin_show_embedded_profile 0
	flying 0
	ble_unpair_at_exit 1
	preload_all_page_images 0
	temp_bump_time_seconds 2
	enable_shot_history_export 0
	advanced_shot_chart_temp_max 100
	advanced_shot_chart_temp_min 80
	final_desired_shot_volume_advanced 36
	show_mixtemp_during_espresso 0
	enable_descale_steam_check 1
	bean_notes {}
	chart_dashes_flow ""
	chart_dashes_espresso_weight {2 1}
	chart_dashes_temperature ""
	steam_highflow_start 70
	zoomed_y_axis_scale 12
	name {}
	display_espresso_water_temp_difference 0
	chart_dashes_pressure ""
	insight_skin_show_weight_activity_bar 0
	debuglog_window_size 35
	water_level_sensor_max 50
	espresso_notes {}
	profile_graph_smoothing_technique "quadratic"
	live_graph_smoothing_technique "linear"
	preview_graph_smoothing_technique "quadratic"
	espresso_count 0
	steaming_count 0
	profile_has_changed 0
	water_count 0
	also_load_god_shot 1
	advanced_shot {}
	water_time_max 60
	battery_medium_trigger_v2 30
	battery_medium_brightness 70
	battery_low_trigger_v2 20
	battery_low_brightness 50
	battery_very_low_trigger_v2 10
	battery_very_low_brightness 10
	orientation "landscape"
	grinder_dose_weight 0
	grinder_setting 0
	scentone {}
	after_flow_complete_delay 5
	display_volumetric_usage 0
	one_tap_mode 0
	allow_unheated_water 1
	minimum_water_temperature 99
	seconds_to_display_done_espresso 300
	seconds_to_display_done_steam 300
	seconds_to_display_done_flush 300
	seconds_to_display_done_hotwater 300
	waterlevel_blink_start_offset 5
	waterlevel_indicator_blink_rate 1000
	waterlevel_indicator_on 1
	waterlevel_indicator_blink 1
	drink_weight 0
	espresso_enjoyment 0
	god_espresso_filename {}
	god_espresso_name {}
	god_espresso_pressure {}
	god_espresso_temperature_basket {}
	god_espresso_flow {}
	god_espresso_flow_weight {}
	drink_tds 0
	drink_ey 0
	display_connected_msg_seconds 5
	flow_rise_timeout 10
	scheduler_enable 0
	max_ble_connect_attempts 3
	scheduler_wake 3600
	scheduler_sleep 6000
	timer_interval 200
	screen_saver_delay 60
	screen_saver_change_interval 10
	enable_fluid_ounces 0
	has_refractometer 1
	my_name ""
	espresso_chart_over 3
	espresso_chart_under 10
	display_group_head_delta_number 0
	display_espresso_water_delta_number 1
	display_fluid_ounces_option 0
	has_scale 1
    scale_type ""
	enable_fahrenheit 0
	enable_ampm 0
	settings_1_page settings_1
	settings_profile_type "settings_2"
	steam_max_time 120
	scale_bluetooth_address {}
	scale_bluetooth_name {}
	skale_bluetooth_address {}
	usb_scale_address {}
	bluetooth_address {}
	usb_address {}
	water_max_vol 500
	water_temperature 85
	final_desired_shot_weight 36
	final_desired_shot_volume 36
	final_desired_shot_weight_advanced 36
	final_desired_shot_volume_advanced 36
	espresso_max_time 60
	scale_button_starts_espresso 0
	espresso_temperature 92
	espresso_decline_time 25
	preinfusion_enabled 1
	preinfusion_time 5
	pressure_hold_time 10
	espresso_hold_time 10
	flow_profile_preinfusion 4
	flow_profile_hold 2
	flow_profile_decline 1.2
	flow_profile_hold_time 8
	espresso_typical_volume 200
	enable_negative_flow_charts 0
	flow_profile_decline_time 17
	flow_profile_preinfusion_time 5
	shot_weight_percentage_stop 79
	history_saved 0
	should_save_history 1
	pressure_end 4 
	stop_weight_before_seconds 0.15
	max_stop_at_weight 500
	espresso_step_1 pressure
	espresso_step_2 pressure
	espresso_step_3 pressure
	espresso_pressure 9.2
	app_brightness 70
	saver_brightness 0
	accelerometer_angle 45
	goal_is_basket_temp 1
	flight_mode_angle 30
	display_pressure_delta_line 0
	display_flow_delta_line 0
	stress_test 0
	display_weight_delta_line 0
	machine_name "pretty decent"
	enable_spoken_prompts 0
	speaking_rate 1.5
	display_rate_espresso 1
	temperature_target "portafilter"
	flow_rate_transition "smooth"
	water_speed_type "flow"
	speaking_pitch 1.0
	show_only_most_popular_skins 1
	most_popular_skins {Insight "Insight Dark" DSx2 Streamline "Streamline Dark"}
	sound_button_in 8
	sound_button_out 11
	profile_notes {}
	flight_mode_enable 1
	profile default
	flow_profile_minimum_pressure 4
	preinfusion_flow_rate 4
	preinfusion_flow_rate2 4
	preinfusion_temperature 92
	preinfusion_stop_flow_rate 1
	preinfusion_stop_pressure 4
	profile_step ""
	preinfusion_stop_volumetric 100 
	preinfusion_stop_timeout 30
	pressure_rampup_timeout 20
	pressure_rampup_stop_volumetric 100
	pressure_hold_stop_volumetric 100
	flow_hold_stop_volumetric 100
	flow_decline_stop_volumetric 100
	pressure_decline_stop_volumetric 100
	running_weight 0
	steam_temperature 160
	steam_timeout 120
	skin "default"
	preheat_volume 50
	preheat_temperature 95
	water_volume 50
	water_stop_on_scale 1
	ghc_is_installed 0
	force_acaia_heartbeat 0
	reconnect_to_scale_on_espresso_start 1
	comms_debugging 0
	scale_stop_at_half_shot 0
	lock_screen_during_screensaver 0
	enabled_plugins {decent_commons visualizer_upload Graphical_Flow_Calibrator D_Flow_Espresso_Profile A_Flow}

	maximum_flow 0
	maximum_flow_range_default 1.0
	maximum_pressure 0
	maximum_pressure_range_default 0.9

	maximum_flow_range_advanced 0.6
	maximum_pressure_range_advanced 0.6
	high_vibration_scale_filtering False
	last_version "1.34"

	create_legacy_shotfiles 0

	show_scale_notifications 1
	scale_timer_espresso_only 0

	profile_editor {}
}

# default de1plus skin
set ::settings(skin) "Insight"

	# experimentally try matching refresh rate to DE1 data rate, instead of 2x as fast
	set ::settings(timer_interval) 200


# NB: do NOT force ghc_is_installed to 0 here based on has_bluetooth. Whether a GHC
# is fitted is remembered in settings across launches (persisted from the MMR read,
# see set_ghc_is_installed_from_machine) and must not be overwritten by connectivity
# state -- ~500 early machines shipped without a GHC and rely on the stored value.


set ::de1_device_list {}
if { $settings(bluetooth_address) != ""} {
	append_to_de1_list $settings(bluetooth_address) $settings(model) "ble"
}
if { [ifexists ::settings(usb_address)] ne ""} {
	append_to_de1_list $::settings(usb_address) $settings(model) "usb"
}

array set ::de1_state {
	Sleep \x00
	GoingToSleep \x01
	Idle \x02
	Busy \x03
	Espresso \x04
	Steam \x05
	HotWater \x06
	ShortCal \x07
	SelfTest \x08
	LongCal \x09
	Descale \x0A
	FatalError \x0B
	Init \x0C
	NoRequest \x0D
    SkipToNext \x0E
    HotWaterRinse \x0F
    SteamRinse \x10
	Refill \x11
    Clean \x12
    InBootLoader \x13
    AirPurge \x14
	SchedIdle \x15
	FWUpgrade \x16
}


array set ::de1_num_state {
  0 Sleep
  1 GoingToSleep
  2 Idle 
  3 Busy 
  4 Espresso 
  5 Steam
  6 HotWater
  7 ShortCal
  8 SelfTest
  9 LongCal 
  10 Descale
  11 FatalError 
  12 Init
  13 NoRequest
  14 SkipToNext
  15 HotWaterRinse
  16 SteamRinse
  17 Refill
  18 Clean
  19 InBootLoader
  20 AirPurge
  21 SchedIdle
  22 FWUpgrade
}



set ::peripheral_device_list ""
array set ::de1_num_state_reversed [reverse_array ::de1_num_state]


array set ::de1_substate_types {
	-   "starting"
	0	"ready"
	1	"heating"
	2	"final heating"
	3	"stabilising"
	4	"preinfusion"
	5	"pouring"
	6	"ending"
	7	"Steaming"
	8	"DescaleInit"
	9	"DescaleFillGroup"
	10	"DescaleReturn"
	11	"DescaleGroup"
	12	"DescaleSteam"
	13	"CleanInit"
	14	"CleanFillGroup"
	15	"CleanSoak"
	16	"CleanGroup"
	17  "refill"
	18	"PausedSteam"
	19	"UserNotPresent"
	20	"puffing"
	200 "Error_NaN"
	201 "Error_Inf"
	202 "Error_Generic"
	203 "Error_ACC"
	204 "Error_TSensor"
	205 "Error_PSensor"
	206 "Error_WLevel"
	207 "Error_DIP"
	208 "Error_Assertion"
	209 "Error_Unsafe"
	210 "Error_InvalidParm"
	211 "Error_Flash"
	212 "Error_OOM"
	213 "Error_Deadline"
	214 "Error_HiCurrent"
	215 "Error_LoCurrent"
	216 "Error_BootFill"
	217 "Error_NoAC"
}



array set ::de1_substate_type_description {
	-   "starting"
	0	"State is not relevant"
	1	"Cold water is not hot enough. Heating hot water tank."
	2	"Warm up hot water heater for shot."
	3	"Stabilize mix temp and get entire water path up to temperature."
	4	"Espresso only. Hot Water and Steam will skip this state."
	5	"Water is flowing, in espresso, hot water or steam"
	6	"The flush valve is now activated, only occurs in espresso"
	7	"Steam only"
	8	"Starting descale"
	9	"get some descaling solution into the group and let it sit"
	10	"descaling internals"
	11	"descaling group"
	12	"descaling steam"
	13	"Starting clean"
	14	"Fill the group"
	15	"Wait for 60 seconds so we soak the group head"
	16	"Flush through group"
	17  "Have we given up on a refill"
	18	"Are we paused in steam?"
	200 "Something died with a NaN"
	201 "Something died with an Inf"
	202 "An error for which we have no more specific description"
	203 "ACC not responding, unlocked, or incorrectly programmed"
	204 "We are getting an error that is probably a broken temperature sensor"
	205 "Pressure sensor error"
	206 "Water level sensor error"
	207 "DIP switches told us to wait in the error state."
	208 "Assertion failed"
	209 "Unsafe value assigned to variable"
	210 "Invalid parameter passed to function"
	211 "Error accessing external flash"
	212 "Could not allocate memory"
	213 "Realtime deadline missed"
	214 "Measured a current that is out of bounds."
	215 "Not enough current flowing, despite something being turned on."
	216 "Could not get up to pressure during boot pressure test, possibly because no water"
	217 "Front button off"
}


array set ::de1_substate_types_reversed [reverse_array ::de1_substate_types]

# A corrupt or truncated translation.tcl (for example a partial file left behind by
# an interrupted app update) makes this array-set throw at load time, which crashed
# the app silently on launch with no error message -- reported on several Samsung
# tablets, diagnosed by Damian (see Basecamp "App update font size issue"). Guard it
# so a bad translation file degrades to English-passthrough (translate returns the
# English string when a key is missing) instead of preventing the app from starting.
if {[catch {
	array set translation [encoding convertfrom utf-8 [read_binary_file "[homedir]/translation.tcl"]]
} translation_load_err]} {
	catch { msg -ERROR "Could not load translation.tcl ($translation_load_err); starting with no translations" }
	array unset translation
	array set translation {}
}

proc de1_substate_text {} {
	set num $::de1(substate)
	# Graceful fallback for substates the app does not map (e.g. the Bengle
	# reports 21/0x15 while in SchedIdle) -- matches decaid, which returns its
	# "noState" for any unknown value rather than throwing.
	set substate_txt [ifexists ::de1_substate_types($num) ""]
	return [translate $substate_txt]
}


proc next_espresso_step {} {
	msg -NOTICE "Tell DE1 to move to the next step in espresso making"

}


proc start_refill_kit {} {
	msg -NOTICE "Tell DE1 to start REFILL"
	set ::de1(timer) 0
	set ::de1(volume) 0

	if {!$::has_bluetooth} {
		#after [expr {1000 * $::settings(steam_max_time)}] {page_display_change "steam" "off"}
		#after 200 "update_de1_state $::de1_state(Descale)"
		after 200 [list update_de1_state "$::de1_state(Refill)\x5"]
		#after 1000 [list update_de1_state "$::de1_state(Idle)\x5"]
		after 2000 start_idle
	} else {
		de1_send_state "refill" $::de1_state(Refill)
	}

	if {[ifexists ::sleep_after_refill] == 1} {
		unset -nocomplain ::sleep_after_refill
	}
}

proc start_decaling {} {

	msg -NOTICE "Tell DE1 to start DESCALING"
	set ::de1(timer) 0
	set ::de1(volume) 0
	# firmware refuses Descale when cold unless a profile is loaded first which sets the goal to cold, so the machine is now ready and no longer heating
	de1_send_pre_maintenance_profile
	# wait ~1s so the firmware has applied the 1°C goal before we request the
	# state, otherwise the first (cold) Descale request is sometimes refused
	after 1000 [list de1_send_state "descale" $::de1_state(Descale)]

	if {!$::has_bluetooth} {
		#after [expr {1000 * $::settings(steam_max_time)}] {page_display_change "steam" "off"}
		#after 200 "update_de1_state $::de1_state(Descale)"
		after 200 [list update_de1_state "$::de1_state(Descale)\x5"]
	}
}


proc start_air_purge {} {

	msg -NOTICE "Tell DE1 to start TRAVEL DO"
	set ::de1(timer) 0
	set ::de1(volume) 0
	# firmware refuses AirPurge (travel) when cold unless a profile is loaded first which sets the goal to cold, so the machine is now ready and no longer heating
	de1_send_pre_maintenance_profile
	# wait ~1s so the firmware has applied the 1°C goal before we request the
	# state, otherwise the first (cold) AirPurge request is sometimes refused
	after 1000 [list de1_send_state "air purge" $::de1_state(AirPurge)]

	if {!$::has_bluetooth} {
		#after [expr {1000 * $::settings(steam_max_time)}] {page_display_change "steam" "off"}
		#after 200 "update_de1_state $::de1_state(Descale)"
		after 200 [list update_de1_state "$::de1_state(AirPurge)\x5"]
		after 5000 [list update_de1_state "$::de1_state(Idle)\x5"]
	}
}


proc start_cleaning {} {

	msg -NOTICE "Tell DE1 to start CLEANING"
	set ::de1(timer) 0
	set ::de1(volume) 0
	# firmware refuses Clean when cold unless a profile is loaded first which sets the goal to cold, so the machine is now ready and no longer heating
	de1_send_pre_maintenance_profile
	# wait ~1s so the firmware has applied the 1°C goal before we request the
	# state, otherwise the first (cold) Clean request is sometimes refused
	after 1000 [list de1_send_state "clean" $::de1_state(Clean)]

	if {!$::has_bluetooth} {
		after 200 [list update_de1_state "$::de1_state(Clean)\x5"]
	}
}


proc reset_gui_starting_hot_water_rinse {} {
	set ::de1(timer) 0
	set ::de1(volume) 0
}

proc start_hot_water_rinse {} {
	# here for backward compatiblity only
	start_flush
}

proc start_flush {} {

	if {$::settings(go_idle_before_all_operations) == 1} {
		msg -NOTICE "Tell DE1 to go idel before HOT WATER RINSE (flush)"
		de1_send_state "go idle" $::de1_state(Idle)
	}

	msg -NOTICE "Tell DE1 to start flush"
	de1_send_state "flush" $::de1_state(HotWaterRinse)


	#after 1000 read_de1_state
	if {[ghc_required] && $::settings(stress_test) != 1} {
		# show the user what button to press on the group head
		ghc_message ghc_flush
		return
	}


	if {!$::has_bluetooth} {
		#after [expr {1000 * $::settings(steam_max_time)}] {page_display_change "steam" "off"}
		after 200 [list update_de1_state "$::de1_state(HotWaterRinse)\x5"]
		after 10000 [list update_de1_state "$::de1_state(Idle)\x5"]
	}
}

proc start_steam_rinse {} {
	set ::de1(timer) 0
	set ::de1(volume) 0

	if {$::settings(go_idle_before_all_operations) == 1} {
		msg -NOTICE "Tell DE1 to go idle before steam rinse"
		de1_send_state "go idle" $::de1_state(Idle)
	}

	msg -NOTICE "Tell DE1 to start STEAM RINSE"
	de1_send_state "steam rinse" $::de1_state(SteamRinse)

	#after 1000 read_de1_state


	if {!$::has_bluetooth} {
		#after [expr {1000 * $::settings(steam_max_time)}] {page_display_change "steam" "off"}
		after 200 [list update_de1_state "$::de1_state(SteamRinse)\x5"]
	}
}

proc reset_gui_starting_steam {} {

	msg -INFO "reset_gui_starting_steam"

	set ::de1(timer) 0
	set ::de1(volume) 0

	incr ::settings(steaming_count)
	save_settings

	steam_elapsed length 0
	steam_pressure length 0
	steam_flow length 0
	steam_flow_goal length 0
	steam_temperature length 0
	steam_milk_temperature length 0	;# Bengle v2 milk probe: truncate on reset like the other steam vectors
	#steam_pressure append 0
	#steam_elapsed append 0
}

proc start_steam {} {

	if {$::settings(go_idle_before_all_operations) == 1} {
		msg -NOTICE "Tell DE1 to go idle before steam"
		de1_send_state "go idle" $::de1_state(Idle)
	}

	msg -NOTICE "Tell DE1 to start making STEAM"
	de1_send_state "make steam" $::de1_state(Steam)

	#after 1000 read_de1_state

	if {[ghc_required] && $::settings(stress_test) != 1} {
		# show the user what button to press on the group head
		ghc_message ghc_steam
		return
	}


	if {$::settings(stress_test) == 1} {
		set ::idle_next_step start_steam
	}

	if {!$::has_bluetooth} {
		#after [expr {1000 * $::settings(steam_max_time)}] {page_display_change "steam" "off"}
		after 200 [list update_de1_state "$::de1_state(Steam)\x5"]
		after 10000 [list update_de1_state "$::de1_state(Idle)\x5"]
	}
}

proc begin_shot_session {{mode "unknown"}} {

	incr ::de1(shot_session_id)

	set ::de1(timer) 0
	set ::de1(volume) 0
	set ::de1(final_water_weight) 0
	set ::de1(preinfusion_volume) 0
	set ::de1(pour_volume) 0
	set ::de1(final_espresso_weight) 0
	set ::de1(app_autostop_triggered) False
	set ::de1(app_stepskip_triggered) False

	::de1::state::reset_shotsample_tracking $mode

	msg -DEBUG "Starting shot session id=$::de1(shot_session_id) mode=$mode"
}

proc reset_gui_starting_espresso {} {

	set ::settings(history_saved) 0

	begin_shot_session espresso

	############
	# this sets the time the espresso starts, used for recording this espresso to a history file
	set ::settings(espresso_clock) [clock seconds]

	# clear any description of the previous espresso
#	set ::settings(scentone) ""
#	set ::settings(espresso_enjoyment) 0	
#	set ::settings(espresso_notes) ""
#	set ::settings(drink_tds) 0
#	set ::settings(drink_weight) 0
#	set ::settings(drink_ey) 0
	foreach field [metadata fields -domain shot -category description -propagate 0] {
		set data_type [metadata get $field data_type]
		if { $data_type eq "number" } {
			set ::settings($field) 0
		} else {
			set ::settings($field) {}
		}
	}
	
	############


	clear_espresso_chart

	incr ::settings(espresso_count)
	save_settings

	if {$::settings(stress_test) == 1} {
		# this will cease to work once the GHC is installed
		set ::idle_next_step start_espresso
	}
}

# these are machines known to have been stolen from customers, or which FEDEX/UPS "lost" in the last mile.
# This proc is the single source of truth for the list; it is also exported to
# stolen_serials.json for other clients to consume (see export_stolen_serials_json).
proc stolen_machine_sn_list {} {
	return [list 6654 5502 4291 380 317 8980 659 2276 2548 76 5317 11358 10079]
}

proc check_for_missing_sn {} {
		set sn $::settings(sn)

			set missing_machine_sn [stolen_machine_sn_list]
			if {$sn != "" && [lsearch -exact $missing_machine_sn $sn] != -1} {
					message_page "A problem has been detected with your espresso machine.\n\nPlease contact Decent Espresso Tech Support ($sn)" [translate "Quit"];
			}
}

# Export the stolen-SN list (stolen_machine_sn_list) to a committed JSON file so
# that other clients / apps can fetch it from a stable raw-GitHub URL:
#   https://raw.githubusercontent.com/decentespresso/de1app/main/de1plus/stolen_serials.json
#
# This runs ONLY on John's dev Mac. It is triple-gated on startup -- OS type
# (macOS / Darwin), hostname (john-m4.local) AND the repo's git user.name
# ("John Buckman") -- so it is a no-op on every field install and on every other
# machine, and the shipped detection logic above is entirely unaffected. When the
# SN list has actually changed it rewrites the file and auto-commits + pushes just
# that one file. Everything is wrapped in catch so it can never disrupt startup.

# Pull the stolen_sns array out of our own JSON file and return it as a sorted
# integer list, so we can detect whether the list has genuinely changed (and avoid
# churning a commit just because the "updated" date differs).
proc stolen_serials_sns_from_json {jsontext} {
	if {[regexp {"stolen_sns"\s*:\s*\[([^\]]*)\]} $jsontext -> body]} {
		return [lsort -integer [regexp -all -inline {\d+} $body]]
	}
	return {}
}

proc export_stolen_serials_json {} {
	# Cheap gates first, short-circuiting: bail on non-macOS, then on the wrong
	# hostname. ONLY if both of those pass do we shell out to git to check the
	# user.name -- so the git exec never runs on any other machine. (All the gates
	# are before the main catch so none of them uses a "return" inside a catch,
	# which would be reported as an error by that catch.)
	if {$::tcl_platform(os) ne "Darwin"} { return }
	if {[info hostname] ne "john-m4.local"} { return }
	set gituser ""
	catch { set gituser [string trim [exec -ignorestderr git -C [source_directory] config user.name]] }
	if {$gituser ne "John Buckman"} { return }

	if {[catch {
		set dir [source_directory]
		set fn [file join $dir "stolen_serials.json"]
		set sns [lsort -integer [stolen_machine_sn_list]]

		# Only rewrite when the actual SN list has changed (avoid churning a commit
		# just because the "updated" date differs). Note: no early "return" here --
		# a return inside this catch would be reported as an error by the outer catch.
		set changed 1
		if {[file exists $fn]} {
			catch { if {[stolen_serials_sns_from_json [read_file $fn]] eq $sns} { set changed 0 } }
		}

		if {$changed} {
			# Build JSON by hand (no package dependency).
			set items {}
			foreach s $sns { lappend items "\"$s\"" }
			set today [clock format [clock seconds] -format "%Y-%m-%d"]
			set json "{\n  \"updated\": \"$today\",\n  \"stolen_sns\": \[[join $items {, }]\]\n}\n"
			write_file $fn $json
			msg -NOTICE "export_stolen_serials_json: wrote $fn ([llength $sns] serials)"

			# Auto commit + push just this one file. -ignorestderr so git's normal
			# progress-on-stderr does not look like a Tcl error; -- <path> so only
			# stolen_serials.json is committed and John's other de1app WIP is untouched.
			if {[catch {
				exec -ignorestderr git -C $dir add stolen_serials.json
				exec -ignorestderr git -C $dir commit -m "Auto-export stolen_serials.json" -- stolen_serials.json
				exec -ignorestderr git -C $dir push origin HEAD
			} gerr]} {
				msg -ERROR "export_stolen_serials_json git commit/push failed (file written locally): $gerr"
			} else {
				msg -NOTICE "export_stolen_serials_json: committed & pushed stolen_serials.json"
			}
		}
	} err]} {
		msg -ERROR "export_stolen_serials_json failed: $err"
	}
}

proc ghc_message {type} {
	# display READY instead of START, because they have to tap the group head to start, they cannot tap the tablet, due to UL compliance limits
	if {[info exists ::nextpage(machine:off)] == 1} {
		set currentpage $::nextpage(machine:off)
	} else {
		set currentpage "off"
	}

	set_next_page off $type
	page_show $type
	after 1000 "set ::nextpage(machine:off) $currentpage"
}

# True when the on-screen espresso *simulator* should drive the shot.
#
# The simulator can run on ANY OS -- but ONLY while NO real machine is CONFIGURED,
# i.e. neither a Bluetooth address nor a USB connection is set in settings (even if
# not currently connected). So on first run of de1app, with nothing paired, the
# simulator is available everywhere (desktop, Android, iPad). The moment a
# bluetooth_address or a USB connection is defined, the real machine owns Espresso
# and the simulator is disabled so it cannot fight the hardware. This is purely a
# CONFIGURATION test -- not OS, not BLE *capability* (a build with the OSX BLE
# package still simulates until something is paired).
proc espresso_simulation_active {} {
	if { $::settings(bluetooth_address) ne "" } { return 0 }
	if { [ifexists ::settings(usb_address)] ne "" } { return 0 }
	return 1
}

proc start_espresso {} {

	if {$::settings(start_espresso_only_if_scale_connected) == 1 && ! [::device::scale::is_operational] && $::settings(scale_bluetooth_address) != ""} {
		msg -WARNING "Refusing to START espresso without the scale being connected"
		info_page [translate "Please connect your scale"] [translate "Ok"]
		return
	}

	if {$::settings(go_idle_before_all_operations) == 1} {
		msg -NOTICE "Tell DE1 to go idle before espresso"
		de1_send_state "go idle" $::de1_state(Idle)
	}

	msg -NOTICE "Tell DE1 to start making ESPRESSO"
	de1_send_state "make espresso" $::de1_state(Espresso)

	#after 1000 read_de1_state



	if {[ghc_required] && $::settings(stress_test) != 1} {
		# show the user what button to press on the group head
		ghc_message ghc_espresso
		return
	}

	if {$::de1(scale_device_handle) != 0} {
	}

	if {[espresso_simulation_active]} {
		# No real DE1 configured: drive the simulated Espresso state machine so
		# set_dummy_espresso_vars can play back a random simulations/ shot.
		#after [expr {1000 * $::settings(espresso_max_time)}] {page_display_change "espresso" "off"}
		after 200 [list update_de1_state "$::de1_state(Espresso)\x1"]
		after 90000 [list update_de1_state "$::de1_state(Idle)\x5"]
	}

	return	
}

proc start_next_step {} {

	if {$::de1_num_state($::de1(state)) != "Espresso"} {
		msg -INFO "Not in espresso state, skipping moving on"
		return
	}


	if {[ifexists ::de1_substate_types($::de1(substate)) ""] != "preinfusion" \
	 && [ifexists ::de1_substate_types($::de1(substate)) ""] != "pouring" } {
		msg -INFO "Espresso heating, skipping moving on"
	}

	msg -NOTICE "Tell DE1 to go to next frame"
	de1_send_state "skip to next frame" $::de1_state(SkipToNext)

	return	
}


proc reset_gui_starting_hotwater {} {
	begin_shot_session hotwater
	incr ::settings(water_count)

	save_settings
}

proc start_water {} {

	if {$::settings(go_idle_before_all_operations) == 1} {
		msg -NOTICE "Tell DE1 to go idle before hot water"
		de1_send_state "go idle" $::de1_state(Idle)
	}

	msg -NOTICE "Tell DE1 to start making HOT WATER"
	de1_send_state "make hot water" $::de1_state(HotWater)

	#after 1000 read_de1_state

	if {[ghc_required] && $::settings(stress_test) != 1} {
		# show the user what button to press on the group head
		ghc_message ghc_hotwater
		return
	}


	if {!$::has_bluetooth} {
		#after [expr {1000 * $::settings(water_max_time)}] {page_display_change "water" "off"}
		after 200 [list update_de1_state "$::de1_state(HotWater)\x5"]
		after 10000 [list update_de1_state "$::de1_state(Idle)\x5"]
	}

	if {$::settings(stress_test) == 1} {
		set ::idle_next_step start_water
		after 1200 [list update_de1_state "$::de1_state(Idle)\x5"]
	}

}

proc start_idle {} {

	msg -NOTICE "Tell DE1 to start to go IDLE (and stop whatever it is doing)"

	# Ensure we are not locking the screen during use.
	# This is only relevant when waking up the machine
	if  {[sdltk screensaver] == 1} {
		sdltk screensaver off
	}

	if {$::de1(device_handle) == 0} {
		update_de1_state "$::de1_state(Idle)\x0"
		ble_connect_to_de1
		return
	}


	# save the UI settings whenever we have done an operation
	#save_settings

	# change the substate to ending immediately to provide UI feedback
	#set ::de1(substate) 6

	if {$::settings(stress_test) == 1} {
		# pressing stop on any step will stop the stress test
		unset -nocomplain ::idle_next_step 
	}


	set ::settings(flying) 0
	de1_send_state "go idle" $::de1_state(Idle)

	# john 1/15/2020 this is a bit of a hack to work around a firmware bug in 7C24F200 that has the fan turn on during sleep, if the fan threshold is set > 0
	if {[firmware_has_fan_sleep_bug] == 1} {
		set_fan_temperature_threshold $::settings(fan_threshold)
	}

	#after 1000 read_de1_state
	
	if {$::de1(scale_device_handle) != 0} {
		scale_wake_display
	}

	if {!$::has_bluetooth} {
		#after [expr {1000 * $::settings(water_max_time)}] {page_display_change "water" "off"}
		after 200 [list update_de1_state "$::de1_state(Idle)\x0"]
	}

	# moved the scale reconnect to be after the other commands, because otherwise a scale disconnected would interrupt the IDLE command
	if {$::de1(scale_device_handle) == 0 && $::settings(scale_bluetooth_address) != "" && [ifexists ::currently_connecting_de1_handle] == 0} {
		#ble_connect_to_scale
		set ::de1(bluetooth_scale_connection_attempts_tried) 0
	}
}

proc unset_sent_scheduled_idle {} {
	unset -nocomplain ::globals(sent_scheduled_idle)
}

proc start_schedIdle {} {
	msg -NOTICE "Tell DE1 to start to go IDLE from a scheduler call"

	# Ensure we are not locking the screen during use.
	# This is only relevant when waking up the machine
	if  {[sdltk screensaver] == 1} {
		sdltk screensaver off
	}

	if {$::de1(device_handle) == 0} {
		start_idle
	}

	set idlecmd $::de1_state(Idle)
	set cmdd "go idle"
	catch {
		if {$::settings(firmware_version_number) >= 1293} {
			# new firmware scheduled-wake command was only working as of v1293 firmware
			set idlecmd $::de1_state(SchedIdle)
			set cmdd "go scheduled idle"
		}
	}


	# used to tell the "user is present" code that the IDLE state that just occured, was not caused by a user action
	set ::globals(sent_scheduled_idle) 1
	after 5000 unset_sent_scheduled_idle

	de1_send_state $cmdd $idlecmd

	
	if {$::de1(scale_device_handle) != 0} {
		scale_wake_display
	}
}




proc start_sleep {} {

	# obsolete, now done in fw
	#if {$::settings(refill_check_at_sleep) == 1} {
	#	set ::sleep_after_refill 1
	#	start_refill_kit
	#	return
	#}


	if {[firmware_has_fan_sleep_bug] == 1} {
		# john 1/15/2020 this is a bit of a hack to work around a firmware bug in 7C24F200 that has the fan turn on during sleep, if the fan threshold is set > 0
		set_fan_temperature_threshold 0
	}


    if {[ifexists ::app_updating] == 1} {
		msg -DEBUG "delaying screen saver because tablet app is updating"
		delay_screen_saver
		return
	}

    if {$::de1(currently_updating_firmware) == 1 || [ifexists ::de1(in_fw_update_mode)] == 1} {
		msg -DEBUG "delaying screen saver because firmware is updating"
		delay_screen_saver
		return
	}

	change_screen_saver_img
	stop_screen_saver_timer

	#de1_cause_refill_now_if_level_low

	msg -NOTICE "Tell DE1 to start to go to SLEEP (only send when idle)"
	de1_send_state "go to sleep" $::de1_state(Sleep)

	if {$::de1(scale_device_handle) != 0} {

		scale_sleep_display
		if {$::settings(keep_scale_on) != 1} {			
			userdata_append "SCALE: decentscale : disconnect" [list after 1000 scale_disconnect_now] 0
			popup [translate "Disconnecting from scale"]
		}

	}

	
	if {!$::has_bluetooth} {
		#after [expr {1000 * $::settings(water_max_time)}] {page_display_change "water" "off"}
		after 200 [list update_de1_state "$::de1_state(GoingToSleep)\x0"]
		after 800 [list update_de1_state "$::de1_state(Sleep)\x0"]
	}

	if {$::settings(lock_screen_during_screensaver) == 1} {
		sdltk screensaver on
	}
}

proc check_if_steam_clogged {} {

	if {[steam_pressure length] < 30} {
		# if steaming was for less than 3 seconds, then don't run this test, as that was just a short purge
		msg -DEBUG "Not checking steam for clogging because steam_pressure length : [steam_pressure length] < 30"
		return 
	}

	#msg -DEBUG "check_if_steam_clogged"	

	if {$::settings(enable_descale_steam_check) != 1} {
		return
	}

	set ::settings(steam_over_temp_threshold) 180
	if {$::settings(enable_fahrenheit) == 1} {
		# change temp threshold for clogging to a Fahrenheit number, as steam temp logging is in their temp system
		set ::settings(steam_over_temp_threshold) [celsius_to_fahrenheit 180]
	}
	
	set ::settings(steam_over_pressure_threshold) 8

	set bad_pressure 0
	set bad_temp 0
	if {$::settings(steam_over_pressure_count_trigger) != 0} {

		# remove the first 20 samples (2 seconds) of data, as pressure is high to start, by design
		steam_pressure dup trimmed_steam_pressure
		catch {trimmed_steam_pressure delete 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20}

		set over_pressure [trimmed_steam_pressure search $::settings(steam_over_pressure_threshold) 999]

		if {[llength $over_pressure] > $::settings(steam_over_pressure_count_trigger)} {
			set bad_pressure 1
		}

		msg -WARNING "check_if_steam_clogged: over_pressure: [llength $over_pressure] vs $::settings(steam_over_pressure_count_trigger) - over_pressure: $over_pressure - bad_pressure: $bad_pressure ($::settings(steam_over_pressure_threshold) bar)"

	}

	if {$::settings(steam_over_temp_count_trigger) != 0} {
		# steam_temperature is mapped to the charts at 1/100th scale, so we need to multiple the threshold here by 100
		set over_temp [steam_temperature search $::settings(steam_over_temp_threshold) 999]
		if {[llength $over_temp] > $::settings(steam_over_temp_count_trigger)} {
			set bad_temp 1
		}

		msg -WARNING "check_if_steam_clogged: over_temp: $over_temp -  $bad_temp (> $::settings(steam_over_temp_threshold)º)"

	}

	if {$bad_pressure == 1} {
		set_next_page off descalewarning;
		page_show descalewarning

	} elseif {$bad_temp == 1} {
		info_page [subst {[translate "Your steam is getting too hot."] [translate "Increase your steam flow rate or lower the steam temperature in the calibration settings."]}] [translate Ok] 
	} else {
		#msg -DEBUG "check_if_steam_clogged found no problem"	
	}

}

# The DE1 reports substate 217 (Error_NoAC, described as "Front button off")
# while the standby switch on the front of the machine is cutting AC power. It is
# a latching switch, so the condition persists until the user flips it back.
#
# Firmware v1337 is where this became trustworthy (it also drives the machine's
# own "disco" warning lights), so we stay silent below that rather than warn
# people on older firmware -- that spurious reporting is why the whole check was
# disabled on 2024-09-01.
proc front_switch_is_pressed {} {

	set fw [ifexists ::settings(firmware_version_number)]
	if {![string is integer -strict $fw] || $fw < 1337} {
		return 0
	}

	# Only meaningful while we are actually talking to the machine.
	# de1_disconnect_handler does NOT reset ::de1(substate), so after the DE1 powers
	# off the last value -- Error_NoAC -- would linger forever and pin the warning
	# page up. That page has no controls, so the tap that would normally wake the
	# app and retry the connection went nowhere and the app never reconnected.
	if {[ifexists ::de1(device_handle) 0] == 0} {
		return 0
	}

	set substate_txt [ifexists ::de1_substate_types([ifexists ::de1(substate)])]
	return [expr {$substate_txt eq "Error_NoAC"}]
}

# Label for the no_ac page's textvariable. Pure -- no side effects: it is
# evaluated on every redraw of that page.
proc check_front_switch {} {

	if {[front_switch_is_pressed]} {
		return [translate "Push the switch on"]
	}
	return ""
}

# Tapping anywhere on the no_ac page dismisses it. The warning is advisory -- the
# user may want to reach the rest of the UI (settings, sleep, or just to wake a
# reconnect) without first walking over to the machine. Dismissal lasts until the
# switch state actually changes, so we do not immediately redraw over the user.
proc dismiss_front_switch_page {} {

	set ::de1_front_switch_dismissed 1

	set back [ifexists ::de1_front_switch_return_page]
	if {$back eq "" || $back eq "no_ac"} {
		set back "off"
	}
	msg -NOTICE "no_ac page dismissed by tap: returning to page '$back'"
	page_show $back
}

# Driven by DE1 state-change EVENTS, not by a skin's textvariable: the old code
# hung off de1_connected_state, which only a handful of skins call at all --
# Insight and Streamline never do -- so in those skins the warning page could
# never appear. Routing it through the event listener makes it work in every skin
# that includes skins/default's page set.
proc update_front_switch_page {args} {

	# Deferred to `after idle`: on a MAJOR state change binary.tcl runs
	# on_all_state_change_callbacks (this one) and then
	# on_major_state_change_callbacks (page_change_due_to_de1_state_change).
	# Acting immediately meant our page was drawn and then instantly replaced.
	after idle ::_update_front_switch_page_now
}

proc _update_front_switch_page_now {} {

	set current [ifexists ::de1(current_context)]

	if {[front_switch_is_pressed]} {

		if {[ifexists ::de1_front_switch_dismissed 0]} {
			return
		}

		if {$current ne "no_ac"} {
			set ::de1_front_switch_return_page $current
			msg -NOTICE "front switch off (substate Error_NoAC): showing no_ac page"
			page_show no_ac
		}

	} else {

		# Condition cleared (switch flipped back, or the DE1 disconnected): a new
		# occurrence should warn again, so drop any earlier dismissal.
		set ::de1_front_switch_dismissed 0

		if {$current eq "no_ac"} {
			set back [ifexists ::de1_front_switch_return_page]
			if {$back eq "" || $back eq "no_ac"} {
				set back "off"
			}
			msg -NOTICE "front switch on: returning to page '$back'"
			page_show $back
		}
	}
}

proc has_flowmeter {} {
	return $::de1(has_flowmeter)
}



###
### ::de1 namespace NOT included here (linear inclusion expected by existing code)
###

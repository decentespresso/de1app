package provide de1_misc 1.0

proc make_de1_dir {srcdir destdirs} {
    set files {
        binary.tcl *
        bluetooth.tcl *
        hds_sleep.tcl *
        bengle.tcl *
        translation.tcl *
        de1plus.tcl *
        de1.tcl *
        de1app.tcl *
        de1_comms.tcl *
        de1_usb.tcl *
        de1_usb_scale.tcl *
        gui.tcl *
        history_viewer.tcl *
        dui.tcl *
        metadata.tcl *
        app_metadata.tcl *
        machine.tcl *
        utils.tcl *
        ios.tcl *
        osx.tcl *
        google_play_store.tcl *
        readonly_guard.tcl *
        main.tcl *
        plugins.tcl *
        vars.tcl *
        de1_comms.tcl *
        updater.tcl *
        logging.tcl *
        misc.tcl *
        pkgIndex.tcl *
        de1_icon_v2.png *
        de1plus_icon_v2.png *
        cloud_download_icon.png *
        create_de1app_icon.tcl *
        create_de1plus_icon.tcl *
        create_de1_update_icon.tcl *
        appupdate.tcl *
        cline_appupdate.tcl *
        autopair_with_de1.tcl *
        autopair_with_de1plus.tcl *
        history_export.tcl *
        version.tcl *
        profile.tcl *
        shot.tcl *
        de1_de1.tcl *
        device_scale.tcl *
        event.tcl *

        ble/pkgIndex.tcl *
        ble/ble.tcl *
        ble/bin/ble_helper.bin *

        usb/usb.tcl *

        blz/pkgIndex.tcl *
        blz/blz_ble_shim.tcl *
        blz/blz_sim.tcl *
        blz/libblz-aarch64.so *
        blz/libblz-x86_64.so *

        build-info.txt *

        profiles_v2/readme.txt *

        history/info.txt *
        history/export/readme.txt *

        history_v2/readme.txt *

        fw/bootfwupdate.dat *
        fw/benglefw.dat *
        wallpaper/spy_1280x800.jpg *
        wallpaper/spy_2560x1600.jpg *
        sounds/KeypressStandard_120.ogg *
        sounds/KeypressDelete_120.ogg *

        "fonts/Font Awesome 5 Brands-Regular-400.otf" *
        "fonts/Font Awesome 5 Duotone-Solid-900.otf" *
        "fonts/Font Awesome 5 Pro-Light-300.otf" *
        "fonts/Font Awesome 5 Pro-Regular-400.otf" *
        "fonts/Font Awesome 5 Pro-Solid-900.otf" *
        "fonts/Font Awesome 6 Pro-Regular-400.otf" *
        "fonts/Font Awesome 6 Brands-Regular-400.otf" *

        fonts/NotoSansCJKjp-Bold.otf *
        fonts/NotoSansCJKjp-Regular.otf *
        fonts/notosansuibold.ttf *
        fonts/notosansuiregular.ttf *
        fonts/sarabun.ttf *
        fonts/hebrew-regular.ttf *
        fonts/hebrew-bold.ttf *
        fonts/sarabunbold.ttf *
        fonts/Dubai-Bold.otf *
        fonts/Dubai-Regular.otf *
        fonts/NotoSansArabic-Regular.ttf *
        fonts/Roboto-Regular.ttf *

        "simulations/simulated_1.shot" *
        "simulations/simulated_2.shot" *
        "simulations/simulated_3.shot" *

        godshots/none.shot *
        godshots/import/readme.txt *
        godshots/import/common/readme.txt *
        godshots/export/readme.txt *
        godshots/export/common/readme.txt *
        godshots/export/columnar/readme.txt *

        splash/1280x800/de1.jpg *
        splash/2560x1600/de1.jpg *

        skins/default/de1_skin_settings.tcl *
        skins/default/skin.tcl *
        skins/default/standard_includes.tcl *
        skins/default/standard_stop_buttons.tcl *

        skins/Streamline/Inter-SemiBold.ttf *
        skins/Streamline/Inter-Black.ttf *
        skins/Streamline/Inter-ExtraLight.ttf *
        skins/Streamline/Inter-Regular.ttf *
        skins/Streamline/Inter-Thin.ttf *
        skins/Streamline/Inter-Bold.ttf *
        skins/Streamline/NotoSansMono-SemiBold.ttf *
        skins/Streamline/NotoSansMono-ExtraBold.ttf *
        skins/Streamline/icomoon.ttf *
        skins/Streamline/skin.tcl *
        skins/Streamline/plugins/readme.txt *
        skins/Streamline/1280x800/icon.jpg *
        skins/Streamline/2560x1600/icon.jpg *

        "skins/Streamline Dark/skin.tcl" *
        "skins/Streamline Dark/1280x800/icon.jpg" *
        "skins/Streamline Dark/2560x1600/icon.jpg" *

        skins/default/1280x800/nothing_on.png *
        skins/default/1280x800/firmware_upgrade.jpg *
        skins/default/1280x800/firmware_upgrade_on.jpg *
        skins/default/1280x800/firmware_upgrade_off.jpg *
        skins/default/1280x800/bengle_fw_update.jpg *
        skins/default/1280x800/espresso_on.png *
        skins/default/1280x800/steam_on.png *
        skins/default/1280x800/tea_on.png *
        skins/default/1280x800/sleep.jpg *
        skins/default/1280x800/filling_tank.jpg *
        skins/default/1280x800/fill_tank.jpg *
        skins/default/1280x800/cleaning.jpg *
        skins/default/1280x800/settings_message.png  *
        skins/default/1280x800/settings_pages_simple.png  *
        skins/default/1280x800/settings_3_choices.png  *
        skins/default/1280x800/ghc.jpg *
        skins/default/1280x800/descale_prepare.jpg *
        skins/default/1280x800/descaling.jpg *
        skins/default/1280x800/settings_1.png *
        skins/default/1280x800/settings_2.png *
        skins/default/1280x800/settings_2a.png *
        skins/default/1280x800/settings_2a2.png *
        skins/default/1280x800/settings_2b.png *
        skins/default/1280x800/settings_2b2.png *
        skins/default/1280x800/settings_2c.png *
        skins/default/1280x800/settings_2c2.png *
        skins/default/1280x800/settings_3.png *
        skins/default/1280x800/settings_4.png *
        skins/default/1280x800/icon.jpg *
        skins/default/1280x800/travel_do.jpg *
        skins/default/1280x800/travel_prepare.jpg *
        skins/default/1280x800/descalewarning.jpg *

        skins/default/2560x1600/firmware_upgrade.jpg *
        skins/default/2560x1600/firmware_upgrade_on.jpg *
        skins/default/2560x1600/firmware_upgrade_off.jpg *
        skins/default/2560x1600/bengle_fw_update.jpg *
        skins/default/2560x1600/nothing_on.png *
        skins/default/2560x1600/espresso_on.png *
        skins/default/2560x1600/steam_on.png *
        skins/default/2560x1600/tea_on.png *
        skins/default/2560x1600/sleep.jpg *
        skins/default/2560x1600/filling_tank.jpg *
        skins/default/2560x1600/fill_tank.jpg *
        skins/default/2560x1600/cleaning.jpg *
        skins/default/2560x1600/settings_message.png  *
        skins/default/2560x1600/settings_pages_simple.png  *
        skins/default/2560x1600/settings_3_choices.png  *
        skins/default/2560x1600/ghc.jpg *
        skins/default/2560x1600/descale_prepare.jpg *
        skins/default/2560x1600/descaling.jpg *
        skins/default/2560x1600/settings_1.png *
        skins/default/2560x1600/settings_2.png *
        skins/default/2560x1600/settings_2a.png *
        skins/default/2560x1600/settings_2a2.png *
        skins/default/2560x1600/settings_2b.png *
        skins/default/2560x1600/settings_2b2.png *
        skins/default/2560x1600/settings_2c.png *
        skins/default/2560x1600/settings_2c2.png *
        skins/default/2560x1600/settings_3.png *
        skins/default/2560x1600/settings_4.png *
        skins/default/2560x1600/icon.jpg *
        skins/default/2560x1600/travel_do.jpg *
        skins/default/2560x1600/travel_prepare.jpg *
        skins/default/2560x1600/descalewarning.jpg *
















        skins/Insight/1280x800/icon.jpg *
        skins/Insight/skin.tcl *
        skins/Insight/scentone.tcl *
        skins/Insight/1280x800/espresso_1.png *
        skins/Insight/1280x800/espresso_1_zoomed.png *
        skins/Insight/1280x800/espresso_2.png *
        skins/Insight/1280x800/espresso_2_zoomed.png *
        skins/Insight/1280x800/espresso_3.png *
        skins/Insight/1280x800/espresso_3_zoomed.png *
        skins/Insight/1280x800/steam_1.png *
        skins/Insight/1280x800/steam_2.png *
        skins/Insight/1280x800/steam_3.png *
        skins/Insight/1280x800/water_1.png *
        skins/Insight/1280x800/water_2.png *
        skins/Insight/1280x800/water_3.png *
        skins/Insight/1280x800/preheat_1.png *
        skins/Insight/1280x800/preheat_2.png *
        skins/Insight/1280x800/preheat_3.png *
        skins/Insight/1280x800/preheat_4.png *
        skins/Insight/1280x800/scentone_1.jpg *
        skins/Insight/1280x800/scentone_tropical.jpg *
        skins/Insight/1280x800/scentone_berry.jpg *
        skins/Insight/1280x800/scentone_citrus.jpg *
        skins/Insight/1280x800/scentone_stone.jpg *
        skins/Insight/1280x800/scentone_cereal.jpg *
        skins/Insight/1280x800/scentone_chocolate.jpg *
        skins/Insight/1280x800/scentone_flower.jpg *
        skins/Insight/1280x800/scentone_spice.jpg *
        skins/Insight/1280x800/scentone_vegetable.jpg *
        skins/Insight/1280x800/scentone_savory.jpg *
        skins/Insight/1280x800/describe_espresso0.jpg *
        skins/Insight/1280x800/describe_espresso.jpg *
        skins/Insight/1280x800/describe_espresso2.jpg *
        skins/Insight/2560x1600/icon.jpg *
        skins/Insight/2560x1600/espresso_1.png *
        skins/Insight/2560x1600/espresso_1_zoomed.png *
        skins/Insight/2560x1600/espresso_2.png *
        skins/Insight/2560x1600/espresso_2_zoomed.png *
        skins/Insight/2560x1600/espresso_3.png *
        skins/Insight/2560x1600/espresso_3_zoomed.png *
        skins/Insight/2560x1600/steam_1.png *
        skins/Insight/2560x1600/steam_2.png *
        skins/Insight/2560x1600/steam_3.png *
        skins/Insight/2560x1600/water_1.png *
        skins/Insight/2560x1600/water_2.png *
        skins/Insight/2560x1600/water_3.png *
        skins/Insight/2560x1600/preheat_1.png *
        skins/Insight/2560x1600/preheat_2.png *
        skins/Insight/2560x1600/preheat_3.png *
        skins/Insight/2560x1600/preheat_4.png *
        skins/Insight/2560x1600/scentone_1.jpg *
        skins/Insight/2560x1600/scentone_tropical.jpg *
        skins/Insight/2560x1600/scentone_berry.jpg *
        skins/Insight/2560x1600/scentone_citrus.jpg *
        skins/Insight/2560x1600/scentone_stone.jpg *
        skins/Insight/2560x1600/scentone_cereal.jpg *
        skins/Insight/2560x1600/scentone_chocolate.jpg *
        skins/Insight/2560x1600/scentone_flower.jpg *
        skins/Insight/2560x1600/scentone_spice.jpg *
        skins/Insight/2560x1600/scentone_vegetable.jpg *
        skins/Insight/2560x1600/scentone_savory.jpg *
        skins/Insight/2560x1600/describe_espresso0.jpg *
        skins/Insight/2560x1600/describe_espresso.jpg *
        skins/Insight/2560x1600/describe_espresso2.jpg *

        skins/Insight\ Dark/1280x800/icon.jpg *
        skins/Insight\ Dark/skin.tcl *
        skins/Insight\ Dark/1280x800/espresso_1.png *
        skins/Insight\ Dark/1280x800/espresso_1_zoomed.png *
        skins/Insight\ Dark/1280x800/espresso_2.png *
        skins/Insight\ Dark/1280x800/espresso_2_zoomed.png *
        skins/Insight\ Dark/1280x800/espresso_3.png *
        skins/Insight\ Dark/1280x800/espresso_3_zoomed.png *
        skins/Insight\ Dark/1280x800/steam_1.png *
        skins/Insight\ Dark/1280x800/steam_2.png *
        skins/Insight\ Dark/1280x800/steam_3.png *
        skins/Insight\ Dark/1280x800/water_1.png *
        skins/Insight\ Dark/1280x800/water_2.png *
        skins/Insight\ Dark/1280x800/water_3.png *
        skins/Insight\ Dark/1280x800/preheat_1.png *
        skins/Insight\ Dark/1280x800/preheat_2.png *
        skins/Insight\ Dark/1280x800/preheat_3.png *
        skins/Insight\ Dark/1280x800/preheat_4.png *
        skins/Insight\ Dark/1280x800/scentone_1.jpg *
        skins/Insight\ Dark/1280x800/scentone_tropical.jpg *
        skins/Insight\ Dark/1280x800/scentone_berry.jpg *
        skins/Insight\ Dark/1280x800/scentone_citrus.jpg *
        skins/Insight\ Dark/1280x800/scentone_stone.jpg *
        skins/Insight\ Dark/1280x800/scentone_cereal.jpg *
        skins/Insight\ Dark/1280x800/scentone_chocolate.jpg *
        skins/Insight\ Dark/1280x800/scentone_flower.jpg *
        skins/Insight\ Dark/1280x800/scentone_spice.jpg *
        skins/Insight\ Dark/1280x800/scentone_vegetable.jpg *
        skins/Insight\ Dark/1280x800/scentone_savory.jpg *
        skins/Insight\ Dark/1280x800/describe_espresso0.jpg *
        skins/Insight\ Dark/1280x800/describe_espresso.jpg *
        skins/Insight\ Dark/1280x800/describe_espresso2.jpg *
        skins/Insight\ Dark/2560x1600/icon.jpg *
        skins/Insight\ Dark/2560x1600/espresso_1.png *
        skins/Insight\ Dark/2560x1600/espresso_1_zoomed.png *
        skins/Insight\ Dark/2560x1600/espresso_2.png *
        skins/Insight\ Dark/2560x1600/espresso_2_zoomed.png *
        skins/Insight\ Dark/2560x1600/espresso_3.png *
        skins/Insight\ Dark/2560x1600/espresso_3_zoomed.png *
        skins/Insight\ Dark/2560x1600/steam_1.png *
        skins/Insight\ Dark/2560x1600/steam_2.png *
        skins/Insight\ Dark/2560x1600/steam_3.png *
        skins/Insight\ Dark/2560x1600/water_1.png *
        skins/Insight\ Dark/2560x1600/water_2.png *
        skins/Insight\ Dark/2560x1600/water_3.png *
        skins/Insight\ Dark/2560x1600/preheat_1.png *
        skins/Insight\ Dark/2560x1600/preheat_2.png *
        skins/Insight\ Dark/2560x1600/preheat_3.png *
        skins/Insight\ Dark/2560x1600/preheat_4.png *
        skins/Insight\ Dark/2560x1600/scentone_1.jpg *
        skins/Insight\ Dark/2560x1600/scentone_tropical.jpg *
        skins/Insight\ Dark/2560x1600/scentone_berry.jpg *
        skins/Insight\ Dark/2560x1600/scentone_citrus.jpg *
        skins/Insight\ Dark/2560x1600/scentone_stone.jpg *
        skins/Insight\ Dark/2560x1600/scentone_cereal.jpg *
        skins/Insight\ Dark/2560x1600/scentone_chocolate.jpg *
        skins/Insight\ Dark/2560x1600/scentone_flower.jpg *
        skins/Insight\ Dark/2560x1600/scentone_spice.jpg *
        skins/Insight\ Dark/2560x1600/scentone_vegetable.jpg *
        skins/Insight\ Dark/2560x1600/scentone_savory.jpg *
        skins/Insight\ Dark/2560x1600/describe_espresso0.jpg *
        skins/Insight\ Dark/2560x1600/describe_espresso.jpg *
        skins/Insight\ Dark/2560x1600/describe_espresso2.jpg *


        saver/1280x800/black_saver.jpg *
        saver/1280x800/emmyart1.jpg *
        saver/1280x800/Black\ Steel.jpg *
        saver/1280x800/Cozy-Home.jpg *
        saver/1280x800/Floral.jpg *
        saver/1280x800/Lomen.jpg *
        saver/1280x800/apartment.jpg *
        saver/1280x800/aztec.jpg *
        saver/1280x800/cafe_girls.jpg *
        saver/1280x800/cities.jpg *
        saver/1280x800/cups.jpg *
        saver/1280x800/dark_choices.jpg *
        saver/1280x800/green-cup.jpg *
        saver/1280x800/photomanipulation.jpg *
        saver/1280x800/graffiti_1.jpg *
        saver/1280x800/graffiti_2.jpg *
        saver/1280x800/graffiti_wall.jpg *
        saver/1280x800/jim_shaw.jpg *
        saver/1280x800/minimalism.jpg *
        saver/1280x800/splash_noir.jpg *
        saver/1280x800/splotch.jpg *
        saver/1280x800/steampunk_espresso.jpg *
        saver/1280x800/steampunk_latte.jpg *
        saver/1280x800/three_women.jpg *
        saver/1280x800/rainbow_dj.jpg *
        saver/2560x1600/black_saver.jpg *
        saver/2560x1600/emmyart1.jpg *
        saver/2560x1600/Black\ Steel.jpg *
        saver/2560x1600/Cozy-Home.jpg *
        saver/2560x1600/Floral.jpg *
        saver/2560x1600/Lomen.jpg *
        saver/2560x1600/apartment.jpg *
        saver/2560x1600/aztec.jpg *
        saver/2560x1600/cafe_girls.jpg *
        saver/2560x1600/cities.jpg *
        saver/2560x1600/cups.jpg *
        saver/2560x1600/dark_choices.jpg *
        saver/2560x1600/french_breakfast.jpg *
        saver/2560x1600/graffiti_1.jpg *
        saver/2560x1600/graffiti_2.jpg *
        saver/2560x1600/graffiti_wall.jpg *
        saver/2560x1600/jim_shaw.jpg *
        saver/2560x1600/minimalism.jpg *
        saver/2560x1600/green-cup.jpg *
        saver/2560x1600/photomanipulation.jpg *
        saver/2560x1600/splash_noir.jpg *
        saver/2560x1600/splotch.jpg *
        saver/2560x1600/steampunk_espresso.jpg *
        saver/2560x1600/steampunk_latte.jpg *
        saver/2560x1600/three_women.jpg *
        saver/2560x1600/rainbow_dj.jpg *

        profiles/A-Flow____default-dark.tcl *
        profiles/A-Flow____default-like-dflow.tcl *
        profiles/A-Flow____default-medium.tcl *
        profiles/A-Flow____default-very-dark.tcl *

        profiles/I_got_your_back.tcl *
        profiles/80s_Espresso.tcl *
        profiles/Extractamundo_Dos.tcl *
        profiles/easy_blooming_active_pressure_decline.tcl *
        profiles/TurboBloom.tcl *
        profiles/TurboTurbo.tcl *
        profiles/filter3.tcl *
        profiles/best_practice.tcl *
        profiles/flow_calibration.tcl *
        profiles/cleaning_forward_flush.tcl *
        profiles/Cleaning_forward_flush_x5.tcl *
        profiles/Best\ overall\ pressure\ profile.tcl *
        profiles/weber_spring_clean.tcl *
        profiles/Gentle\ and\ sweet.tcl *
        profiles/tea_portafilter.tcl *
        profiles/test_leak.tcl *
        profiles/test_for_a_small_low_pressure_leak.tcl *
        profiles/test_temperature.tcl *
        profiles/test_pressure_calibration.tcl *
        profiles/test_temperature_calibration.tcl *
        profiles/test_pressure_release.tcl *
        profiles/Cremina.tcl *
        profiles/Advanced\ spring\ lever.tcl *
        profiles/Blooming\ espresso.tcl *
        profiles/Blooming\ allonge.tcl *
        profiles/Classic\ Italian\ espresso.tcl *
        profiles/Flow\ profile\ for\ milky\ drinks.tcl *
        profiles/Flow\ profile\ for\ straight\ espresso.tcl *
        profiles/Traditional\ lever\ machine.tcl *
        profiles/default.tcl *
        profiles/rao_allonge.tcl *
        profiles/e61\ classic\ at\ 9\ bar.tcl *

        profiles/Damian's\ LM\ Leva.tcl *
        profiles/Damian's\ LRv2.tcl *
        profiles/Damian's\ LRv3.tcl *

        profile_editors/profile_editor_register.tcl *
        profile_editors/readme.txt *
        profile_editors/demo/test.tcl *

        plugins/decentscale_off/plugin.tcl *
        plugins/visualizer_upload/plugin.tcl *
        plugins/shot_upload/plugin.tcl *
        plugins/shot_upload/converter.tcl *
        plugins/applog_upload/plugin.tcl *
        plugins/decent_commons/plugin.tcl *
        plugins/D_Flow_Espresso_Profile/plugin.tcl *
        plugins/log_upload/plugin.tcl *


        allcerts.pem *
    }

    # Have skins deal with their own filelist if they want to
    set skin_folders [lsort -dictionary [glob -nocomplain -tails -type d -directory "$srcdir/skins" * ]]
    puts "Checking for skin filelists in $skin_folders"

    foreach s $skin_folders {
        set fbasename [file rootname [file tail $s]]

        if {[file exists "$srcdir/skins/$fbasename/filelist.txt"] == 1} {
            set log_files {}
            puts "Found filelist.txt in $srcdir/skins/$fbasename/filelist.txt"
            set a [open "$srcdir/skins/$fbasename/filelist.txt"]
            set lines [split [read $a] "\n"]
            close $a;
            foreach line $lines {
                if {$line eq {}} {
                    continue
                }
                lappend files "skins/$fbasename/$line" *
                lappend log_files "skins/$fbasename/$line"
            }
            puts "Files added from filelists: $log_files"
        }
    }

    set plugin_folders [lsort -dictionary [glob -nocomplain -tails -type d -directory "$srcdir/plugins" * ]]
    puts "Checking for plugin filelists in $plugin_folders"

    foreach s $plugin_folders {
        set fbasename [file rootname [file tail $s]]
        if {[file exists "$srcdir/plugins/$fbasename/filelist.txt"] == 1} {
            set log_files {}
            puts "Found filelist.txt in $srcdir/plugins/$fbasename/filelist.txt"
            set a [open "$srcdir/plugins/$fbasename/filelist.txt"]
            set lines [split [read $a] "\n"]
            close $a;
            foreach line $lines {
                if {$line eq {}} {
                    continue
                }
                lappend files "plugins/$fbasename/$line" *
                lappend log_files "plugins/$fbasename/$line"
            }
            puts "Files added from filelists: $log_files"
        }
    }

    set profile_editors_folders [lsort -dictionary [glob -nocomplain -tails -type d -directory "$srcdir/profile_editors" * ]]
    puts "Checking for profile_editors filelists in $profile_editors_folders"

    foreach s $profile_editors_folders {
        set fbasename [file rootname [file tail $s]]
        
        if {[file exists "$srcdir/profile_editors/$fbasename/filelist.txt"] == 1} {
            set log_files {}
            puts "Found filelist.txt in $srcdir/profile_editors/$fbasename/filelist.txt"
            set a [open "$srcdir/profile_editors/$fbasename/filelist.txt"]
            set lines [split [read $a] "\n"]
            close $a;
            foreach line $lines {
                if {$line eq {}} {
                    continue
                }
                lappend files "profile_editors/$fbasename/$line" *
                lappend log_files "profile_editors/$fbasename/$line"
            }
            puts "Files added from filelists: $log_files"
        }
    }

    set old_timestamp 0
    # load the local manifest into memory
    foreach {filename filesize filemtime filesha} [string trim [read_file "$srcdir/complete_manifest.txt"]] {
        #puts "$filename $filecrc"
        set lmanifest_mtime($filename) $filemtime
        set lmanifest_sha($filename) $filesha
        if {$filemtime > $old_timestamp} {
            set old_timestamp $filemtime
        }
    }

    array set original_manifest_sha [array get lmanifest_sha]

    set timestamp [clock seconds]
    set dircount  0
    foreach destdir $destdirs {
        if {[file exists $destdir] != 1} {
            file mkdir $destdir
        }


        set manifest ""
        set files_copied 0

        set prev_existing_file {}

        set filecnt 0
        foreach {file scope} $files {
            incr filecnt
            if {$filecnt > 10} {
                #break
            }

            set source "$srcdir/$file"
            set dest "$destdir/$file"

            if {[file exists $source] != 1} {
                puts "File '$source' ($file) does not exist, previous file was: '$prev_existing_file'"
                continue
            }

            set prev_existing_file $file

            set mtime [file mtime $source]
            set mtime_saved [ifexists lmanifest_mtime($file)]

            if {([info exists lmanifest_sha($file)] == 1) && ($mtime ==  $mtime_saved)} {
                set sha256 $lmanifest_sha($file)
            } else {
                puts -nonewline "Calculating SHA256 for $source ... "
                set sha256 [calc_sha $source]

                #puts $sha256
                if {[ifexists lmanifest_sha($file)] == $sha256} {
                    puts "Timestamp changed, file identical, skipping"
                } else {
                    set lmanifest_sha($file) $sha256
                    set lmanifest_mtime($file) $mtime
                    puts $sha256
                }
            }

            lappend complete_manifest "\"$file\" [file size $source] [file mtime $source] $sha256"

            if {$scope != $dircount && $scope != "*"} {
                # puts skip copying files that are not part of this scope
                continue
            }
            if {[file exists [file dirname $dest]] != 1} {
                file mkdir [file dirname $dest]
            }

            if {[file exists $source] != 1} {
                puts "File '$source' does not exist'"
                continue
            }

            append manifest "\"$file\" [file size $source] $mtime $sha256\n"

            if {[file exists $dest] == 1} {
                if {[file mtime $source] == [file mtime $dest]} {
                    # files are identical, do not copy
                    continue
                }
            }

            puts "Copying $file -> $destdir/"
            file copy -force $source $dest
            #puts "- done copying $file -> $destdir/"
        }

        foreach k [array names lmanifest_sha] {
            if {[ifexists original_manifest_sha($k)] != [set lmanifest_sha($k)]} {
                set files_copied 1
            }
        }
        
        if {$files_copied == 0} {
            puts "Not generating a new timestamp as no files are new"
            set timestamp [expr $old_timestamp + 1]
        }

        #puts "Writing timestamp to '$destdir/timestamp.txt'"
        write_file "$destdir/timestamp.txt" $timestamp

        #puts "Writing manifest txt to '$destdir/manifest.txt'"
        write_file "$destdir/manifest.txt" $manifest

        # it might be that .txt files are modified, so try another extension name
        #puts "Writing manifest tdb to '$destdir/manifest.tdb'"
        write_file "$destdir/manifest.tdb" $manifest

        #puts "Writing manifest gz to '$destdir/manifest.gz'"
        write_binary_file "$destdir/manifest.gz" [zlib gzip $manifest]

        incr dircount
    }

    write_file "$srcdir/complete_manifest.txt" [join [lsort -unique $complete_manifest] \n]
    return $files_copied
}

proc write_binary_file {filename data} {
    set fn [fast_write_open $filename w]
    fconfigure $fn -translation binary
    puts $fn $data
    close $fn
    return 1
}



proc calc_sha_obsolete {source} {

    #return [::crc::crc32 -filename $source]
    return [::sha2::sha256 -hex -filename $source]
}



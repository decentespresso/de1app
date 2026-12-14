# decent_commons -- find, install and update skins, extensions and profiles from
# Decent Commons (https://decentespresso.com/commons/), and install what's on the
# member's Commons to-do list.
#
# What's installable, and how, comes from the Commons API:
#   GET /api/commons/installs?app=de1app&os=<os>[&type=][&folders=][&files=1]
# Each entry names a GitHub repo, the commit Decent reviewed, and every file with
# its sha256. Files are fetched straight from GitHub (raw.githubusercontent.com at
# that commit) and checked against the sha256, like the app's own updater does;
# a moved tag changes nothing until Decent reviews the new release.
#
# Where things go: skins in [homedir]/skins/<folder>, extensions in
# [homedir]/plugins/<folder>, profiles in [data_directory]/profiles/<file>. App
# updates only write files that are in the app's own manifest, so they never touch
# a folder installed from the Commons. Files in an installed folder that the
# package doesn't list (settings.tdb, DSx_User_Set ...) are kept across updates.
#
# To-do list: the member adds items on the website; at startup this asks
#   GET /support/api/commons_todos?app=de1app&os=<os>   (HTTP Basic, the linked Decent account)
# offers what it can install, then POSTs action=done / remove.
#
# Updates: [check_updates] lists installed items with a newer reviewed commit and
# [apply_updates] installs them. The app updater calls them through its update
# hooks (updater.tcl, ::app_update_hooks) when it checks for and applies an app update.

set plugin_name "decent_commons"

namespace eval ::plugins::${plugin_name} {
    variable author "Decent"
    variable contact "john@decentespresso.com"
    variable version 0.1
    variable description "Find and install skins, extensions and profiles from Decent Commons, keep them up to date, and install what's on your Decent Commons to-do list."
    variable name "Decent Commons"

    variable settings
    array set settings {}

    # the browse page's state
    variable browse_kind skin
    variable browse_heading ""
    variable browse_back ""
    variable browse_items {}
    variable browse_shown {}
    variable browse_filter ""
    variable browse_status ""
    variable browse_title ""
    variable browse_detail ""
    variable browse_action ""
    variable browse_selected -1
    variable browse_image ""
    # the to-do dialog's state
    variable todos {}
    variable todo_text ""
    # the skin a to-do just installed, which the dialog offers to switch to ("" if none, or several)
    variable new_skin ""
    variable busy 0
}

proc ::plugins::decent_commons::_init_settings {} {
    variable settings
    # the Decent server; only changed for testing against a dev server
    if {![info exists settings(server)]}      { set settings(server) "https://decentespresso.com" }
    # what this extension installed: key "<type>/<folder>" -> dict slug title commit ref files
    if {![info exists settings(installed)]}   { set settings(installed) {} }
    # ask for the Commons to-do list at startup
    if {![info exists settings(check_todos)]} { set settings(check_todos) 1 }
    # include Commons items in "Update app"
    if {![info exists settings(auto_update)]} { set settings(auto_update) 1 }
}

proc ::plugins::decent_commons::_server {} {
    variable settings
    return [string trimright [ifexists settings(server) "https://decentespresso.com"] /]
}

proc ::plugins::decent_commons::_os {} {
    if {[ifexists ::iwish 0]} { return ios }
    if {[ifexists ::android 0] == 1} { return android }
    switch -- $::tcl_platform(os) {
        Darwin { return macos }
        Linux { return linux }
    }
    if {$::tcl_platform(platform) eq "windows"} { return windows }
    return ""
}

proc ::plugins::decent_commons::_account_linked {} {
    return [expr {[ifexists ::settings(decent_login_email)] ne "" && [ifexists ::settings(decent_login_password_encrypted)] ne ""}]
}

proc ::plugins::decent_commons::_urlenc {s} {
    set out ""
    foreach c [split [encoding convertto utf-8 $s] ""] {
        if {[string match {[A-Za-z0-9._~-]} $c]} { append out $c } else { append out [format %%%02X [scan $c %c]] }
    }
    return $out
}
# a path inside a repo, each part encoded, slashes kept
proc ::plugins::decent_commons::_urlpath {p} {
    return [join [lmap s [split $p /] {_urlenc $s}] /]
}

# HTTP request -> dict code body. form: list of key value pairs (POSTed url-encoded).
# auth 1 sends the linked Decent account as HTTP Basic, as shot_upload does.
proc ::plugins::decent_commons::_http {method url {form {}} {auth 0}} {
    set headers {}
    if {$auth} {
        set email [ifexists ::settings(decent_login_email)]
        set pw    [ifexists ::settings(decent_login_password_encrypted)]
        lappend headers "Authorization: Basic [binary encode base64 $email:$pw]"
    }
    set body ""
    foreach {k v} $form { lappend body "[_urlenc $k]=[_urlenc $v]" }
    set body [join $body &]
    if {![catch {package require TclCurl}]} {
        set resp ""
        set code 0
        set hdl [curl::init]
        if {[catch {
            $hdl configure -url $url -bodyvar resp -useragent "de1app-decent-commons" \
                -connecttimeout 15 -timeout 40 -failonerror 0 -followlocation 1
            if {$method eq "POST"} {
                $hdl configure -post 1 -postfields $body
                lappend headers "Content-Type: application/x-www-form-urlencoded"
            }
            if {[llength $headers]} { $hdl configure -httpheader $headers }
            if {[string match -nocase "https:*" $url]} {
                set _ca "[homedir]/allcerts.pem"
                if {[file exists $_ca]} { $hdl configure -sslverifypeer 1 -cainfo $_ca }
            }
            $hdl perform
            set code [$hdl getinfo responsecode]
        } err]} {
            catch { $hdl cleanup }
            error $err
        }
        catch { $hdl cleanup }
        return [dict create code $code body $resp]
    }
    # no libcurl (plain desktop tclsh): ::http, with the app's own https registration
    package require http
    set hl {}
    foreach h $headers { regexp {^([^:]+):\s*(.*)$} $h -> hk hv; lappend hl $hk $hv }
    set args [list -timeout 40000 -headers $hl]
    if {$method eq "POST"} { lappend args -query $body -type application/x-www-form-urlencoded }
    set tok [::http::geturl $url {*}$args]
    set code [::http::ncode $tok]
    set rb [::http::data $tok]
    ::http::cleanup $tok
    return [dict create code $code body $rb]
}

# GET a JSON document -> dict (tcllib json), or an error
proc ::plugins::decent_commons::_get_json {url {auth 0}} {
    package require json
    set r [_http GET $url {} $auth]
    set code [dict get $r code]
    set body [dict get $r body]
    if {$code == 401} { error [translate "Please link your Decent Espresso account first."] }
    if {$code != 200} {
        set msg "HTTP $code"
        catch { set msg [dict get [::json::json2dict $body] error] }
        error $msg
    }
    return [::json::json2dict [encoding convertfrom utf-8 $body]]
}

# ---------- what's installed ----------

proc ::plugins::decent_commons::_key {type folder} { return "$type/$folder" }

proc ::plugins::decent_commons::_dest {type folder} {
    switch -- $type {
        skin      { return "[homedir]/skins/$folder" }
        extension { return "[homedir]/[plugin_directory]/$folder" }
        profile   { return "[data_directory]/profiles/$folder" }
    }
    error "can't install a $type"
}

# Is this folder part of the app itself (in the app's manifest)? Those are updated
# by the app's own updater, never by this extension.
proc ::plugins::decent_commons::_bundled {type folder} {
    variable _manifest_folders
    if {![info exists _manifest_folders]} {
        set _manifest_folders [dict create]
        catch {
            foreach {fn size mtime sha} [string trim [read_file "[homedir]/manifest.txt"]] {
                set parts [split $fn /]
                if {[llength $parts] >= 2 && [lindex $parts 0] in {skins plugins profiles}} {
                    dict set _manifest_folders "[lindex $parts 0]/[lindex $parts 1]" 1
                }
            }
        }
    }
    set top [dict get {skin skins extension plugins profile profiles} $type]
    return [dict exists $_manifest_folders "$top/$folder"]
}

# installed / update / bundled / present / absent, for an install entry
proc ::plugins::decent_commons::status_of {inst} {
    variable settings
    set type [dict get $inst type]
    set folder [dict get $inst folder]
    set key [_key $type $folder]
    if {[dict exists $settings(installed) $key]} {
        if {![file exists [_dest $type $folder]]} { return absent }
        return [expr {[dict get $settings(installed) $key commit] eq [dict get $inst commit] ? "installed" : "update"}]
    }
    if {[catch { set dest [_dest $type $folder] }]} { return absent }
    if {![file exists $dest]} { return absent }
    if {[_bundled $type $folder]} { return bundled }
    # there, not from the Commons and not in the app any more (a skin that left the
    # app): this extension can take it over and keep it up to date
    return present
}

# ---------- installing ----------

# Install (or update) one entry: a dict from the API's "install" with files.
# Returns "" on success, or the reason it failed. Nothing is changed on failure.
proc ::plugins::decent_commons::install {inst {title ""} {slug ""}} {
    variable settings
    set type [dict get $inst type]
    set folder [dict get $inst folder]
    if {$type ni {skin extension profile}} { return [translate "This can't be installed by the de1app."] }
    if {![dict exists $inst files] || ![llength [dict get $inst files]]} { return [translate "The Decent Commons entry lists no files."] }
    set base [dict get $inst base_url]
    if {![string match "https://raw.githubusercontent.com/*" $base]} { return "unexpected download address $base" }
    set dest [_dest $type $folder]
    set key [_key $type $folder]
    package require sha256
    msg -INFO "decent_commons: installing $type '$folder' at [dict get $inst commit]"

    if {$type eq "profile"} {
        set f [lindex [dict get $inst files] 0]
        set tmp "$dest.dc_new"
        catch { file delete -force $tmp }
        file mkdir [file dirname $dest]
        decent_http_get_to_file "$base[_urlpath [dict get $f p]]" $tmp
        if {[calc_sha $tmp] ne [dict get $f s]} {
            catch { file delete -force $tmp }
            return [format [translate "Download of %s failed or didn't match."] [dict get $f p]]
        }
        file rename -force $tmp $dest
        dict set settings(installed) $key [dict create slug $slug title $title commit [dict get $inst commit] ref [dict get $inst ref] files [list [dict get $f p]]]
        save_plugin_settings decent_commons
        return ""
    }

    # a folder: build the new copy beside it, then swap it in
    set tmp "$dest.dc_new"
    set old "$dest.dc_old"
    catch { file delete -force $tmp }
    catch { file delete -force $old }
    file mkdir $tmp
    set newfiles {}
    set n 0
    set total [llength [dict get $inst files]]
    foreach f [dict get $inst files] {
        set p [dict get $f p]
        # never outside the folder
        if {[string match "/*" $p] || [regexp {(^|/)\.\.(/|$)} $p]} { file delete -force $tmp; return "bad file name $p" }
        lappend newfiles $p
        set to "$tmp/$p"
        file mkdir [file dirname $to]
        # a file we already have, unchanged: copy it instead of downloading it
        if {[file exists "$dest/$p"] && [calc_sha "$dest/$p"] eq [dict get $f s]} {
            file copy -force "$dest/$p" $to
        } else {
            decent_http_get_to_file "$base[_urlpath $p]" $to
            if {[calc_sha $to] ne [dict get $f s]} {
                file delete -force $tmp
                return [format [translate "Download of %s failed or didn't match."] $p]
            }
        }
        incr n
        catch { set ::plugins::decent_commons::browse_status [format [translate "Installing: %s of %s files"] $n $total]; update }
    }
    # keep what isn't the package's: settings, user data. Files the previous version
    # installed and this one dropped are left behind.
    if {[file exists $dest]} {
        set prev {}
        if {[dict exists $settings(installed) $key]} { set prev [dict get $settings(installed) $key files] }
        foreach p [_walk $dest] {
            if {$p in $newfiles || $p in $prev} continue
            file mkdir [file dirname "$tmp/$p"]
            catch { file copy -force "$dest/$p" "$tmp/$p" }
        }
        file rename $dest $old
    }
    if {[catch { file rename $tmp $dest } e]} {
        # put the old one back
        if {[file exists $old]} { catch { file rename $old $dest } }
        return $e
    }
    catch { file delete -force $old }
    dict set settings(installed) $key [dict create slug $slug title $title commit [dict get $inst commit] ref [dict get $inst ref] files $newfiles]
    save_plugin_settings decent_commons
    catch { unset ::plugins::decent_commons::_manifest_folders }
    return ""
}

# every file under dir, relative to it
proc ::plugins::decent_commons::_walk {dir {rel ""}} {
    set out {}
    foreach p [glob -nocomplain -tails -directory [file join $dir $rel] * .*] {
        if {$p in {. ..}} continue
        set r [expr {$rel eq "" ? $p : "$rel/$p"}]
        if {[file isdirectory [file join $dir $r]]} { lappend out {*}[_walk $dir $r] } else { lappend out $r }
    }
    return $out
}

# after an install: refresh the lists that show it
proc ::plugins::decent_commons::_after_install {type} {
    switch -- $type {
        skin { catch { refresh_skin_directories }; catch { fill_skin_listbox } }
        extension { catch { fill_extensions_listbox } }
        profile { catch { fill_profiles_listbox } }
    }
}

# ---------- updates (called by the app updater's hooks) ----------

# Installed items with a newer reviewed commit: list of dicts {key title inst slug}
proc ::plugins::decent_commons::check_updates {} {
    variable settings
    _init_settings
    set folders {}
    dict for {key v} $settings(installed) { lappend folders [lindex [split $key /] 1] }
    if {![llength $folders]} { return {} }
    set j [_get_json "[_server]/api/commons/installs?app=de1app&os=[_os]&files=1&folders=[_urlenc [join $folders ,]]"]
    set out {}
    foreach it [dict get $j items] {
        set inst [dict get $it install]
        set key [_key [dict get $inst type] [dict get $inst folder]]
        if {![dict exists $settings(installed) $key]} continue
        if {[dict get $settings(installed) $key commit] eq [dict get $inst commit]} continue
        lappend out [dict create key $key title [_title $it] slug [dict get $it slug] inst $inst]
    }
    return $out
}

# Install every update. Returns {updated failed} counts; failures are logged.
proc ::plugins::decent_commons::apply_updates {{updates ""}} {
    if {$updates eq ""} { set updates [check_updates] }
    set ok 0; set bad 0
    foreach u $updates {
        set e [install [dict get $u inst] [dict get $u title] [dict get $u slug]]
        if {$e eq ""} { incr ok } else { incr bad; msg -ERROR "decent_commons: update of [dict get $u key] failed: $e" }
    }
    return [list $ok $bad]
}

# The app updater's hook (see ::app_update_hooks in updater.tcl): "check" returns how
# many Commons items have updates, "apply" installs them and returns how many.
proc ::plugins::decent_commons::app_update_hook {phase} {
    variable settings
    if {![ifexists settings(auto_update) 1]} { return 0 }
    switch -- $phase {
        check { return [llength [check_updates]] }
        apply { return [lindex [apply_updates] 0] }
    }
    return 0
}

# ---------- startup: put back what's missing, take over what left the app ----------

proc ::plugins::decent_commons::startup {} {
    if {[catch { restore_and_adopt } e]} { msg -ERROR "decent_commons: restore_and_adopt: $e" }
    check_todos
}

# Skins and extensions that moved out of the app to Decent Commons (December 2026):
# - the chosen skin is missing (a fresh install with restored settings): utils.tcl
#   started on Insight and left ::skin_missing; reinstall it and switch back to it
# - an extension that's turned on is missing: reinstall it
# - once a day: a skin or extension still on the tablet that the app no longer
#   updates (not in its manifest) and that's in the Commons is taken over, so it
#   gets updates from now on. Its unchanged files are copied, not downloaded.
proc ::plugins::decent_commons::restore_and_adopt {} {
    variable settings
    set want_skin [ifexists ::skin_missing]
    set missing_ext {}
    foreach p $::settings(enabled_plugins) {
        if {![file exists "[homedir]/[plugin_directory]/$p/plugin.tcl"]} { lappend missing_ext $p }
    }
    # without the app's manifest there's no telling a built-in folder from one that left the app
    set daily [expr {[clock seconds] - [ifexists settings(last_adopt) 0] > 86400 && [file exists "[homedir]/manifest.txt"]}]
    if {$want_skin eq "" && ![llength $missing_ext] && !$daily} return
    set j [_get_json "[_server]/api/commons/installs?app=de1app&os=[_os]&files=1"]
    set restored {}
    set skin_back 0
    foreach it [dict get $j items] {
        set inst [dict get $it install]
        set type [dict get $inst type]
        set folder [dict get $inst folder]
        if {($type eq "skin" && $folder eq $want_skin) || ($type eq "extension" && $folder in $missing_ext)} {
            set why restore
        } elseif {$daily && $type in {skin extension} && [status_of $inst] eq "present"} {
            set why adopt
        } else {
            continue
        }
        set e [install $inst [_title $it] [dict get $it slug]]
        if {$e ne ""} { msg -ERROR "decent_commons: $why $type '$folder' failed: $e"; continue }
        msg -NOTICE "decent_commons: [dict get {restore reinstalled adopt "took over"} $why] $type '$folder'"
        if {$why eq "restore"} {
            lappend restored [_title $it]
            if {$type eq "skin"} { set skin_back 1 }
        }
    }
    if {$daily} {
        set settings(last_adopt) [clock seconds]
        save_plugin_settings decent_commons
    }
    if {$skin_back} {
        set ::settings(skin) $want_skin
        unset -nocomplain ::skin_missing
        catch { save_settings }
        catch { refresh_skin_directories }
    }
    if {[llength $restored]} {
        catch { info_page "[translate {Reinstalled from Decent Commons}]: [join $restored {, }]\n\n[translate {Restart the app to use them.}]" [translate "Ok"] }
    }
}

# ---------- the member's to-do list ----------

proc ::plugins::decent_commons::check_todos {} {
    variable settings
    variable todos
    if {![ifexists settings(check_todos) 1] || ![_account_linked]} return
    if {[catch { set j [_get_json "[_server]/support/api/commons_todos?app=de1app&os=[_os]" 1] } e]} {
        msg -NOTICE "decent_commons: to-do list not read: $e"
        return
    }
    set todos {}
    foreach t [dict get $j todos] {
        if {[dict get $t installable] eq "true" || [dict get $t installable] == 1} {
            set insts [_todo_installs $t]
            # an app (an APK, a DMG...) opens its download; the rest install here
            set missing 0
            foreach inst $insts {
                if {[dict get $inst type] eq "app" || [status_of $inst] ni {installed bundled}} { set missing 1 }
            }
            if {!$missing} {
                # all already here: just tell the list
                catch { _http POST "[_server]/support/api/commons_todos" [list action done id [dict get $t id] app de1app device [_device]] 1 }
                continue
            }
            lappend todos $t
        }
    }
    if {[llength $todos]} { show_todos }
}

# a to-do's install entries: all of them (a set of skins has one per skin), or the one
proc ::plugins::decent_commons::_todo_installs {t} {
    if {[dict exists $t installs] && [llength [dict get $t installs]]} { return [dict get $t installs] }
    return [list [dict get $t install]]
}

# what to call one install entry: its own title in a set, else the item's
proc ::plugins::decent_commons::_title {it} {
    set inst [dict get $it install]
    if {[dict exists $inst title] && [dict get $inst title] ne ""} { return [dict get $inst title] }
    return [dict get $it title]
}

proc ::plugins::decent_commons::_device {} {
    set d [ifexists ::settings(machine_name)]
    if {$d eq ""} { set d "de1app on [_os]" }
    return $d
}

proc ::plugins::decent_commons::show_todos {} {
    variable todos
    variable todo_text
    set lines {}
    foreach t $todos {
        set insts [_todo_installs $t]
        set type [dict get [lindex $insts 0] type]
        set what [dict get {skin "skin" extension "extension" profile "profile" app "app"} $type]
        if {[llength $insts] > 1} {
            set what [format [translate [dict get {skin "%s skins" extension "%s extensions" profile "%s profiles" app "%s apps"} $type]] [llength $insts]]
        } else {
            set what [translate $what]
        }
        lappend lines "• [dict get $t title] ($what)"
    }
    set todo_text [join $lines \n]
    catch { dui page open_dialog decent_commons_todos }
}

# Install everything on the dialog's list, report each to the website
proc ::plugins::decent_commons::install_todos {} {
    variable todos
    variable todo_text
    variable new_skin
    set new_skin ""
    set done {}; set failed {}; set skins {}
    foreach t $todos {
        set e ""
        foreach inst [_todo_installs $t] {
            if {[dict get $inst type] eq "app"} {
                catch { web_browser [dict get $inst url] }
                continue
            }
            if {[status_of $inst] in {installed bundled}} continue
            set ttl [expr {[dict exists $inst title] && [dict get $inst title] ne "" ? [dict get $inst title] : [dict get $t title]}]
            set e1 [install $inst $ttl [dict get $t slug]]
            if {$e1 eq ""} {
                _after_install [dict get $inst type]
                if {[dict get $inst type] eq "skin"} { lappend skins [dict get $inst folder] }
            } else {
                lappend e "$ttl: $e1"
            }
        }
        set e [join $e "; "]
        if {$e eq ""} {
            lappend done [dict get $t title]
            catch { _http POST "[_server]/support/api/commons_todos" [list action done id [dict get $t id] app de1app device [_device]] 1 }
        } else {
            lappend failed "[dict get $t title]: $e"
        }
    }
    set todos {}
    set msg ""
    if {[llength $done]} { append msg "[translate {Installed}]: [join $done {, }]" }
    if {[llength $skins] == 1 && [lindex $skins 0] ne [ifexists ::settings(skin)]} {
        set new_skin [lindex $skins 0]
        append msg "\n[format [translate {Press "Use it now" to switch to %s. The app restarts.}] $new_skin]"
    } elseif {[llength $skins]} {
        append msg "\n[translate {Choose the new skin in Settings > App > Skin.}]"
    }
    if {[llength $failed]} { append msg "\n[translate {Not installed}]: [join $failed {; }]" }
    set todo_text $msg
}

# switch to the skin a to-do just installed, and restart, as the Skin page does
proc ::plugins::decent_commons::use_new_skin {} {
    variable new_skin
    if {$new_skin eq "" || ![file exists "[homedir]/skins/$new_skin/skin.tcl"]} return
    msg -NOTICE "decent_commons: switching to the skin $new_skin"
    set ::settings(skin) $new_skin
    set new_skin ""
    save_settings
    catch { dui page close_dialog }
    .can itemconfigure $::message_label -text [translate "Please quit and restart this app to apply your changes."]
    .can itemconfigure $::message_button_label -text [translate "Wait"]
    set_next_page off message; page_show message
    after 200 app_exit
}

proc ::plugins::decent_commons::remove_todos {} {
    variable todos
    foreach t $todos {
        catch { _http POST "[_server]/support/api/commons_todos" [list action remove id [dict get $t id]] 1 }
    }
    set todos {}
}

# ---------- startup ----------

proc ::plugins::decent_commons::main {} {
    _init_settings
    catch { plugins gui decent_commons [create_ui] }
    # buttons on the app's own pages (Settings > App > Skin and Extensions, and Presets)
    catch { add_page_buttons }
    # the app updater asks us too (updater.tcl)
    if {"::plugins::decent_commons::app_update_hook" ni [ifexists ::app_update_hooks]} {
        lappend ::app_update_hooks ::plugins::decent_commons::app_update_hook
    }
    # once the app has settled and the network is likely up: put back what's missing,
    # then the to-do list
    after 20000 ::plugins::decent_commons::startup
    msg -INFO "decent_commons plugin loaded (server=[_server] os=[_os])"
}

proc ::plugins::decent_commons::add_page_buttons {} {
    # Settings > App > Skin and Extensions: "Find more ..." at the bottom right, beside Ok
    foreach {page kind label} {tabletstyles skin "Find more skins..." extensions extension "Find more extensions..."} {
        add_de1_text $page 2330 1310 -text [translate $label] -font Helv_10_bold -fill "#4e85f4" -anchor "e"
        add_de1_button $page [list ::plugins::decent_commons::open_browse $kind $page] 1600 1220 2350 1400
    }
    # Presets: a cloud under the eyeball, to find more profiles; below DYE's button when DYE puts one there
    set y 1085
    if {"DYE" in [ifexists ::settings(enabled_plugins)]} { set y 1255 }
    dui add dbutton settings_1 1140 $y -bwidth 130 -bheight 120 -shape round -radius 30 -fill "#c1c5e4" -tags dc_cloud \
        -symbol cloud-arrow-down -symbol_pos {0.5 0.4} -symbol_fill white -tap_pad {20 20 40 40} \
        -label [translate {MORE}] -label_font_size 12 -label_pos {0.5 0.8} -label_anchor center -label_justify center \
        -label_fill "#8991cc" -label_font_family notosansuibold -label_width 130 \
        -command [list ::plugins::decent_commons::open_browse profile settings_1]
}

# ---------- the browse page ----------

proc ::plugins::decent_commons::open_browse {kind {back ""}} {
    variable browse_kind
    variable browse_back
    set browse_kind $kind
    set browse_back $back
    set ::plugins::decent_commons::browse_heading [translate [dict get {skin "Skins from Decent Commons" extension "Extensions from Decent Commons" profile "Profiles from Decent Commons"} $kind]]
    catch { say [translate {Decent Commons}] $::settings(sound_button_in) }
    dui page load decent_commons_browse
}

proc ::plugins::decent_commons::load_items {} {
    variable browse_kind
    variable browse_items
    variable browse_status
    set browse_status [translate "Loading..."]
    update
    if {[catch { set j [_get_json "[_server]/api/commons/installs?app=de1app&os=[_os]&type=$browse_kind&files=1"] } e]} {
        set browse_items {}
        set browse_status "[translate {Couldn't reach Decent Commons}]: $e"
        return
    }
    # by the name shown: a set of skins lists each skin under its own name
    set browse_items [lmap pair [lsort -dictionary -index 0 [lmap it [dict get $j items] {list [string tolower [_title $it]] $it}]] {lindex $pair 1}]
    set browse_status [format [translate "%s in Decent Commons"] [llength $browse_items]]
}

proc ::plugins::decent_commons::fill_list {} {
    variable browse_items
    variable browse_shown
    variable browse_filter
    set w [dui item get_widget decent_commons_browse items]
    $w delete 0 end
    set browse_shown {}
    set f [string tolower [string trim $browse_filter]]
    foreach it $browse_items {
        set hay [string tolower "[_title $it] [dict get $it title] [dict get $it author] [dict get $it summary]"]
        if {$f ne "" && [string first $f $hay] < 0} continue
        set st [status_of [dict get $it install]]
        set mark [dict get {installed "✓ " update "↑ " bundled "✓ " present "• " absent "   "} $st]
        $w insert end "$mark[_title $it]"
        lappend browse_shown $it
    }
    show_detail -1
}

proc ::plugins::decent_commons::show_detail {i} {
    variable browse_shown
    variable browse_title
    variable browse_detail
    variable browse_action
    variable browse_selected
    variable browse_image
    set browse_selected $i
    catch { .can itemconfigure [dui item get decent_commons_browse picture] -image {} }
    if {$i < 0 || $i >= [llength $browse_shown]} {
        set browse_title ""; set browse_detail [translate "Choose one on the left."]; set browse_action ""
        dui item show_or_hide 0 decent_commons_browse install*
        return
    }
    set it [lindex $browse_shown $i]
    set inst [dict get $it install]
    set st [status_of $inst]
    set browse_title [_title $it]
    set by [dict get $it author]
    set part [expr {[_title $it] ne [dict get $it title] ? "[translate {From}] [dict get $it title]\n" : ""}]
    set browse_detail "$part[expr {$by ne "" ? "[translate {By}] $by\n\n" : ""}][dict get $it summary]\n\n[translate {Version}]: [dict get $inst ref]"
    switch -- $st {
        installed { set browse_action [translate "Installed"]; append browse_detail "\n[translate {Installed and up to date.}]" }
        bundled   { set browse_action [translate "Built in"]; append browse_detail "\n[translate {This comes with the app.}]" }
        update    { set browse_action [translate "Update"] }
        present   { set browse_action [translate "Update"]; append browse_detail "\n[translate {Already on this tablet: install to keep it up to date.}]" }
        default   { set browse_action [translate "Install"] }
    }
    dui item show_or_hide [expr {$st ni {installed bundled}}] decent_commons_browse install*
    # the picture, fetched once into the cache
    catch { _show_picture [dict get $it slug] [dict get $it image_small] }
}

proc ::plugins::decent_commons::_show_picture {slug url} {
    variable browse_image
    if {$url eq ""} return
    set dir "[data_directory]/plugins/decent_commons/cache"
    file mkdir $dir
    set ext [string tolower [file extension [lindex [split $url ?] 0]]]
    if {$ext ni {.jpg .jpeg .png .gif}} return
    set fn "$dir/$slug$ext"
    if {![file exists $fn] || [file size $fn] == 0} { decent_http_get_to_file $url $fn }
    if {![file exists $fn] || [file size $fn] == 0} return
    if {$browse_image ne ""} { catch { image delete $browse_image } }
    set browse_image [image create photo -file $fn]
    # fit 460 wide (in 2560 terms)
    set want [rescale_x_skin 460]
    set w [image width $browse_image]
    if {$w > $want} {
        set k [expr {int(ceil(double($w) / $want))}]
        set small [image create photo]
        $small copy $browse_image -subsample $k $k
        image delete $browse_image
        set browse_image $small
    }
    .can itemconfigure [dui item get decent_commons_browse picture] -image $browse_image
}

proc ::plugins::decent_commons::install_selected {} {
    variable browse_shown
    variable browse_selected
    variable browse_status
    variable busy
    if {$busy || $browse_selected < 0} return
    set it [lindex $browse_shown $browse_selected]
    set inst [dict get $it install]
    set busy 1
    set browse_status [translate "Installing..."]
    update
    set e [install $inst [_title $it] [dict get $it slug]]
    set busy 0
    if {$e ne ""} {
        set browse_status "[translate {Not installed}]: $e"
        return
    }
    _after_install [dict get $inst type]
    switch -- [dict get $inst type] {
        skin      { set browse_status [format [translate "Installed %s. Choose it in the list of skins to use it."] [_title $it]] }
        extension { set browse_status [format [translate "Installed %s. Turn it on in the list of extensions."] [_title $it]] }
        profile   { set browse_status [format [translate "Installed %s. It's in your presets now."] [_title $it]] }
    }
    set i $browse_selected
    fill_list
    catch { [dui item get_widget decent_commons_browse items] selection set $i }
    show_detail $i
}

proc ::plugins::decent_commons::open_web {} {
    variable browse_shown
    variable browse_selected
    if {$browse_selected < 0} { web_browser "[_server]/commons/"; return }
    web_browser [dict get [lindex $browse_shown $browse_selected] web_url]
}

proc ::plugins::decent_commons::create_ui {} {
    _init_settings
    dui page add decent_commons_browse -namespace ::plugins::decent_commons::decent_commons_browse -bg_img settings_message.png -type fpdialog
    dui page add decent_commons_todos -namespace ::plugins::decent_commons::decent_commons_todos -bg_img settings_message.png -type fpdialog
    dui page add decent_commons_settings -namespace ::plugins::decent_commons::decent_commons_settings -bg_img settings_message.png -type fpdialog
    return "decent_commons_settings"
}

namespace eval ::plugins::decent_commons::decent_commons_browse {
    variable widgets
    array set widgets {}

    proc setup {} {
        variable widgets
        set page [namespace tail [namespace current]]
        dui add variable $page 1280 270 -tags page_title -font Helv_20_bold -fill "#444444" -anchor center -justify center \
            -textvariable {$::plugins::decent_commons::browse_heading}
        # search
        dui add entry $page 260 380 -tags filter -textvariable ::plugins::decent_commons::browse_filter -width 26 -font Helv_8 \
            -borderwidth 1 -bg #fbfaff -foreground #4e85f4 -relief flat -highlightthickness 1 -highlightcolor #000000 \
            -label [translate "Search"] -label_pos {260 340} -label_font Helv_7 -label_fill "#7f879a"
        bind $widgets(filter) <KeyRelease> ::plugins::decent_commons::fill_list
        # the list
        dui add listbox $page 260 470 -tags items -canvas_width 1000 -canvas_height 640 -font_size -1 -yscrollbar 1 -selectmode browse \
            -selectbackground #c0c4e1 -selectforeground #000000
        bind $widgets(items) <<ListboxSelect>> [namespace current]::items_select
        # the selected one
        dui add image $page 1480 450 {} -tags picture
        dui add variable $page 1480 800 -tags sel_title -textvariable {$::plugins::decent_commons::browse_title} -font Helv_10_bold -fill "#444444" -anchor nw -width 840
        dui add variable $page 1480 865 -tags sel_detail -textvariable {$::plugins::decent_commons::browse_detail} -font Helv_7 -fill "#5a5d75" -anchor nw -width 840 -justify left
        dui add dbutton $page 1480 1075 -bwidth 400 -bheight 100 -shape round -radius 30 -fill "#4e85f4" -tags install \
            -labelvariable {$::plugins::decent_commons::browse_action} -label_pos {0.5 0.5} -label_font Helv_10_bold -label_fill "#fAfBff" \
            -command ::plugins::decent_commons::install_selected
        dui add dtext $page 2320 1125 -tags web_link -text [translate "More on the web"] -font Helv_8 -fill "#4e85f4" -anchor e
        dui add dbutton $page 1920 1080 2330 1170 -tags web_btn -command ::plugins::decent_commons::open_web
        # status line
        dui add variable $page 260 1135 -tags status -textvariable {$::plugins::decent_commons::browse_status} -font Helv_7 -fill "#7f879a" -anchor nw -width 1150
        # Done
        dui add dbutton $page 980 1210 1580 1410 -tags page_done -label [translate "Done"] -label_pos {0.5 0.5} -label_font Helv_10_bold -label_fill "#fAfBff"
    }

    proc show {page_to_hide page_to_show} {
        ::plugins::decent_commons::load_items
        ::plugins::decent_commons::fill_list
    }

    proc items_select {} {
        set w [dui item get_widget decent_commons_browse items]
        set i [$w curselection]
        ::plugins::decent_commons::show_detail [expr {$i eq "" ? -1 : $i}]
    }

    proc page_done {} {
        dui say [translate {Done}] sound_button_in
        set back [ifexists ::plugins::decent_commons::browse_back]
        if {$back eq "" || $back eq "settings_1"} {
            catch { fill_profiles_listbox }
        }
        if {$back ne ""} { dui page load $back } else { dui page close_dialog }
    }
}

namespace eval ::plugins::decent_commons::decent_commons_todos {
    variable widgets
    array set widgets {}

    proc setup {} {
        set page [namespace tail [namespace current]]
        dui add dtext $page 1280 300 -text [translate "From your Decent Commons to-do list"] -font Helv_20_bold -fill "#444444" -anchor center -justify center -width 2000
        dui add variable $page 300 430 -tags todo_text -textvariable {$::plugins::decent_commons::todo_text} -font Helv_8 -fill "#444444" -anchor nw -width 1960 -justify left
        dui add dbutton $page 380 1250 -bwidth 480 -bheight 118 -shape round -radius 30 -fill "#4e85f4" -tags install_all \
            -label [translate "Install"] -label_pos {0.5 0.5} -label_font Helv_10_bold -label_fill "#fAfBff"
        dui add dbutton $page 380 1250 -bwidth 480 -bheight 118 -shape round -radius 30 -fill "#4e85f4" -tags use_skin \
            -label [translate "Use it now"] -label_pos {0.5 0.5} -label_font Helv_10_bold -label_fill "#fAfBff"
        dui add dbutton $page 980 1210 1580 1410 -tags not_now -label [translate "Not now"] -label_pos {0.5 0.5} -label_font Helv_10_bold -label_fill "#fAfBff"
        dui add dbutton $page 1700 1250 -bwidth 480 -bheight 118 -shape round -radius 30 -fill "#c1c5e4" -tags remove_all \
            -label [translate "Remove from list"] -label_pos {0.5 0.5} -label_font Helv_10_bold -label_fill "#fAfBff"
    }
    proc show {page_to_hide page_to_show} {
        set has [llength $::plugins::decent_commons::todos]
        dui item show_or_hide $has $page_to_show install_all*
        dui item show_or_hide $has $page_to_show remove_all*
        dui item show_or_hide [expr {!$has && $::plugins::decent_commons::new_skin ne ""}] $page_to_show use_skin*
        dui item config $page_to_show not_now-lbl -text [expr {$has ? [translate "Not now"] : [translate "Ok"]}]
    }
    proc install_all {} {
        dui say [translate {Ok}] sound_button_in
        set ::plugins::decent_commons::todo_text [translate "Installing..."]
        update
        ::plugins::decent_commons::install_todos
        show {} decent_commons_todos
    }
    proc use_skin {} {
        dui say [translate {Ok}] sound_button_in
        ::plugins::decent_commons::use_new_skin
    }
    proc not_now {} {
        dui say [translate {Ok}] sound_button_in
        set ::plugins::decent_commons::todos {}
        set ::plugins::decent_commons::new_skin ""
        dui page close_dialog
    }
    proc remove_all {} {
        dui say [translate {Ok}] sound_button_in
        ::plugins::decent_commons::remove_todos
        dui page close_dialog
    }
}

namespace eval ::plugins::decent_commons::decent_commons_settings {
    variable widgets
    array set widgets {}

    proc setup {} {
        set page [namespace tail [namespace current]]
        dui add dtext $page 1280 300 -text [translate "Decent Commons"] -font Helv_20_bold -fill "#444444" -anchor center -justify center
        dui add dtext $page 280 430 -width 2000 -font Helv_8 -fill "#444444" -anchor nw -justify left \
            -text [translate "Find skins, extensions and profiles made by the Decent community, and install them. To find more, use \"Find more\" on the Skin and Extensions pages, or the cloud on the Presets page. Press \"To-do\" on anything at decentespresso.com/commons and this tablet offers to install it the next time it starts."]
        dui add dcheckbox $page 280 720 -tags check_todos -textvariable ::plugins::decent_commons::settings(check_todos) -fill "#444444" \
            -label [translate "Offer what's on my Decent Commons to-do list when the app starts"] -label_font Helv_8 -label_fill #4e85f4 -command [namespace current]::save
        dui add dcheckbox $page 280 840 -tags auto_update -textvariable ::plugins::decent_commons::settings(auto_update) -fill "#444444" \
            -label [translate "Update what I installed from Decent Commons when the app updates"] -label_font Helv_8 -label_fill #4e85f4 -command [namespace current]::save
        foreach {k lab x} {skin "Skins" 280 extension "Extensions" 980 profile "Profiles" 1680} {
            dui add dbutton $page $x 990 -bwidth 560 -bheight 118 -shape round -radius 30 -fill "#4e85f4" -tags browse_$k \
                -label [translate $lab] -label_pos {0.5 0.5} -label_font Helv_10_bold -label_fill "#fAfBff" \
                -command [list ::plugins::decent_commons::open_browse $k]
        }
        dui add dbutton $page 980 1210 1580 1410 -tags page_done -label [translate "Done"] -label_pos {0.5 0.5} -label_font Helv_10_bold -label_fill "#fAfBff"
    }
    proc save {} { save_plugin_settings decent_commons }
    proc page_done {} {
        dui say [translate {Done}] sound_button_in
        save_plugin_settings decent_commons
        dui page close_dialog
    }
}

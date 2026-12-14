// Camera pod shared with ../nook-bird-feeder (pod, faceplate, sled, bayonet dock cut).
// Copied from nook_feeder.scad; keep in sync. Set cam_tilt in the including file.
clr = 0.3;
eps = 0.01;
cam_tilt = atan2(23, 56);   // bird feeder tilt; the faceplate standoffs depend on it
pod_od     = 56;    // wide enough for the Pi plus a USB plug beside it
pod_wall   = 2;
pod_id     = pod_od - 2*pod_wall;
pod_len    = 91;    // barrel length behind the front ring (Pi + camera + ribbon loop)
pod_ring_od = pod_od + 12;   // front ring diameter
pod_ring_t  = 5;
cup_id     = pod_od + 1;
cup_wall   = 4;
cup_depth  = pod_len + 1;
lug_w      = 8;     // bayonet lug width (circumferential, mm)
lug_w_key  = 14;    // one wider lug, so the pod only locks with the camera upright
lug_h      = 1.8;   // radial height
lug_t      = 3;     // axial thickness
lug_pos    = 6;     // lug distance behind pod flange
lug_turn   = 30;    // clockwise twist (seen from the front) to lock
cable_passthrough = true;  // tube from dock to back wall for a power cable
cable_id   = 14;    // passes a USB-C plug overmold (~12.5 x 6.5 mm, up to ~13.5 wide)
cable_od   = 19;

/* ---------- Raspberry Pi Camera Module 3 ---------- */
// From the Camera Module 3 product brief (Raspberry Pi Ltd).
//                          standard        wide
//   focal length           4.74 mm         2.75 mm
//   aperture               f/1.8           f/2.2
//   FOV H x V (diag)       66 x 41 (75)    102 x 67 (120)
//   focus range            10 cm - inf     5 cm - inf
// A bird on the perch is only ~6 cm from the lens, so only the Wide can focus
// on it. With the standard lens, the near-focus limit (10 cm) is far behind the
// bird and its 41 deg vertical view only covers a slice of it.
cam_variant = "wide";            // "wide" (recommended) or "standard"
cam_wide    = cam_variant == "wide";
cam_focal   = cam_wide ? 2.75 : 4.74;
cam_hfov    = cam_wide ? 102 : 66;
cam_vfov    = cam_wide ? 67 : 41;
cam_min_focus = cam_wide ? 50 : 100;   // mm
// Mechanical numbers measured from Raspberry Pi's official STEP models
// (RP-008154-DS-1, Camera_module_3_{std,wide}_model_simple.stp).
cam_lens_h  = cam_wide ? 8.07 : 6.91;  // PCB front face -> lens front
cam_sq_h    = 4.9;      // square AF/holder block (10.8-10.9 sq) height above the PCB
cam_barrel_h = cam_lens_h - cam_sq_h;  // round lens body above the square block
cam_barrel_d = 8.5;
cam_housing = 11.4;     // clearance for the square block
cam_pcb     = [25, 23.862, 0.75];
cam_back    = 2.6;      // FPC connector on the back, along the bottom edge
cam_top     = 14.4;     // lens centre below the PCB top edge (9.46 above the connector edge)
// M2 (ø2.2) holes relative to the lens centre, +y = image up (ribbon exits the bottom).
// 21 x 12.5 pattern; the lower pair is level with the lens.
cam_holes   = [[-10.5, 12.4], [10.5, 12.4], [-10.5, -0.1], [10.5, -0.1]];
cam_fov_margin = 4;     // extra half-angle on the faceplate aperture (deg)

// Aim: the camera tilts down toward a bird standing on the perch.

/* ---------- Faceplate ---------- */
face_t     = 2.5;
cam_standoff_d = 4.5;
// lens front just behind the outer face, even at the top edge of the tilted barrel
lens_setback = 0.5 + (cam_barrel_d/2 + 0.6) * sin(cam_tilt);
face_screw_rr = (pod_id/2 + (pod_ring_od - 6)/2) / 2;   // radius of the 3 faceplate screws

/* ---------- Pi Zero 2 W + sled (pod coords: +Y = down, -Z = into the feeder) ---------- */
pi_size    = [30, 65, 1.0];   // width, length, PCB thickness
pi_holes   = [[-11.5, 3.5], [11.5, 3.5], [-11.5, 61.5], [11.5, 61.5]];   // M2.5, from the CSI-connector end
pi_top_h   = 3.4;     // tallest top-side parts (mini HDMI)
pi_sd      = 2.5;     // microSD card overhang at the back end
pi_front_z = -21;     // CSI-connector end of the Pi (leaves room for the ribbon loop)
sled_y     = 12;      // underside of the sled plate (below the pod axis)
sled_t     = 1.6;
// widest flat sled that fits the round bore at the sled plane, leaving 0.5 mm each side
sled_w     = 2*floor(sqrt(pow(pod_id/2, 2) - pow(sled_y, 2)) - 0.5);
sled_standoff = 3;
sled_front_z = pi_front_z - 1.5;
sled_len   = pod_len - pod_wall + sled_front_z - 0.5;  // back end stops at the pod back wall
rail_x     = sled_w/2 - 2.5;    // inner edge of the sled rails (sled edges ride 2.5 mm into them)
pi_x       = -7;      // Pi shifted away from its port edge (+X) to make room for the power plug
// Power: micro-USB PWR port, 11 mm behind the CSI end on the +X edge. Room is left beside the
// Pi for a 90-degree USB-C (female) to micro-USB adapter, with the USB-C cable's plug running
// back along the Pi's +X edge to the cable hole in the pod back.
usb_port_z = pi_front_z - 11;   // PWR port centre (pod coords)
usb_env    = [14, 7, 13];       // plug/adapter envelope beside the Pi edge: X reach, Y thickness, Z width
pi_y_bot   = sled_y - sled_t - sled_standoff;   // Pi PCB underside
show_electronics = true;   // ghost camera + Pi in assembly views

/* ---------- Ventilation + heatsink ---------- */
// Vents only on the bottom, so rain can't fall or run into them: a wide fan of axial slots
// under the sled, from just below the sled rails on one side round to the other. Air comes in
// through the lowest slots and warm air leaves through the higher ones at the sides, rising
// past the Pi through the sled's holes. The slots run along the axis, so they print without
// bridges (the pod prints ring-down). Angles are round the pod axis in world terms, docked and
// locked: 0 = +X, 90 = up. A dock vents only where it has matching slots (vent_channels()); in
// a closed dock they just open into the cup.
vent_w    = 2.4;                                    // slot width in the pod
vent_segs = [[-22, -35], [-39, -52], [-56, -69], [-73, -86]];   // pod z ranges: behind the bayonet to the back wall
vent_low  = [for (i = [0:11]) -40.5 - 9*i];         // 12 slots, -40.5 .. -139.5 (clear of the sled rails)
// Heatsink on the Pi's RP3A0 SiP (board centre): room is kept for a finned heatsink up to this size.
hs_size   = [20, 20, 14];                           // X, along the Pi, height above the SiP
pi_sip_h  = 1.2;
hs_z      = pi_front_z - pi_size[1]/2;              // centre, pod coords
hs_top_y  = pi_y_bot - pi_size[2] - pi_sip_h - hs_size[2];
hs_clear  = pod_id/2 - norm([abs(pi_x) + hs_size[0]/2, hs_top_y]);
echo(str("Pod: heatsink room ", hs_size[0], " x ", hs_size[1], " x ", hs_size[2], " mm, ", round(10*hs_clear)/10, " mm from the bore"));
assert(hs_clear > 1, "heatsink envelope hits the pod bore");
function lug_width(i) = i == 0 ? lug_w_key : lug_w;

// bayonet cut oriented along -Y from origin (front face)
module bayonet_cut_y() {
    // build in +Z then rotate so axis -> +Y (mirror above flips to -Y)
    rotate([-90,0,0]) {
        for (i=[0:2]) rotate([0,0,i*120]) {
            ang = lug_width(i) * 1.2 / (cup_id/2) * 180 / PI;
            // axial entry
            translate([0,0,-1]) rotate([0,0,90 - ang/2]) rotate_extrude(angle=ang)
                translate([cup_id/2 - 1, 0]) square([lug_h + 1 + clr, lug_pos + lug_t + 2.5]);
            // circumferential lock
            translate([0,0,lug_pos - 0.4]) rotate([0,0,90 - ang/2 - lug_turn]) rotate_extrude(angle=ang + lug_turn)
                translate([cup_id/2 - 1, 0]) square([lug_h + 1 + clr, lug_t + 0.8]);
        }
    }
}

/* ================= Camera pod ================= */
// Pod coordinates: axis along +Z, front ring face at z = pod_ring_t, barrel to -Z.
// Local +Y is world DOWN once docked (see pod_in_place). Modelled in the locked position.
module pod() {
    difference() {
        union() {
            difference() {
                union() {
                    translate([0,0,-pod_len]) cylinder(d=pod_od, h=pod_len);
                    cylinder(d=pod_ring_od, h=pod_ring_t);              // front ring (sits proud of dock)
                    // bayonet lugs, shown locked (twisted lug_turn from the entry slots)
                    for (i=[0:2]) rotate([0,0,i*120 - lug_turn]) {
                        ang = lug_width(i) / (pod_od/2) * 180 / PI;
                        translate([0,0,-(lug_pos + lug_t)]) rotate([0,0,90 - ang/2])
                            rotate_extrude(angle=ang) translate([pod_od/2 - 0.5, 0]) square([lug_h + 0.5, lug_t]);
                    }
                }
                // cavity
                translate([0,0,-pod_len + pod_wall]) cylinder(d=pod_id, h=pod_len + pod_ring_t);
            }
            // sled rails (run the full barrel so the sled slides in from the front)
            intersection() {
                translate([0,0,-pod_len]) cylinder(d=pod_id + 1, h=pod_len);
                for (s=[-1,1]) translate([s > 0 ? rail_x : -pod_od/2, sled_y - sled_t - 1.2, -pod_len])
                    cube([pod_od/2 - rail_x, sled_t + 2.4 + 0.4, pod_len]);
            }
        }
        // sled slots
        for (s=[-1,1]) translate([s > 0 ? rail_x : -pod_od/2, sled_y - sled_t - 0.2, -pod_len + pod_wall])
            intersection() {
                cube([pod_od/2 - rail_x, sled_t + 0.4, pod_len]);
                translate([s > 0 ? -rail_x : pod_od/2, 0, 0]) cylinder(r=pod_id/2 + 0.8, h=pod_len);
            }
        // faceplate recess, with an alignment notch at the top (-Y)
        translate([0,0,pod_ring_t - face_t]) {
            cylinder(d=pod_ring_od - 6 + clr, h=face_t + 1);
            translate([-2.4, -(pod_ring_od - 6)/2 - 1.8, 0]) cube([4.8, 3, face_t + 1]);
        }
        // faceplate screw holes (M2 self-tapping)
        for (a=[30:120:270]) rotate([0,0,a]) translate([face_screw_rr, 0, -6]) cylinder(d=1.7, h=20, $fn=16);
        // cable hole in pod back (power leads from the Pi's 5V/GND pins)
        if (cable_passthrough) translate([0,0,-pod_len - 1]) cylinder(d=cable_id, h=pod_wall + 2);
        // twist grip notches
        for (a=[0:30:330]) rotate([0,0,a + 15]) translate([pod_ring_od/2 + 0.6, 0, -1]) cylinder(d=3, h=pod_ring_t + 2, $fn=16);
        pod_vent_cut();
    }
}

// Vent slots through the barrel wall (pod coords: world angle a sits at local rotation -a).
module pod_vent_cut() for (a = vent_low, g = vent_segs)
    rotate([0,0,-a]) translate([pod_od/2 - pod_wall - 1, -vent_w/2, g[1]]) cube([pod_wall + 2 + lug_h, vent_w, g[0] - g[1]]);

// Matching vents through a dock wall (dock coords: front face at origin, bore along -Y): radial
// channels through the bottom of the dock, all facing down. Narrower than the pod slots, to keep
// out wasps and most insects; still print bridge-free with the dock tube standing on end.
module vent_channels(w=1.8) {
    ri = cup_id/2 - 0.5;
    for (g = vent_segs) translate([0, g[0], 0]) rotate([90,0,0]) linear_extrude(g[0] - g[1])
        for (a = vent_low) rotate(a) translate([ri, -w/2]) square([cup_wall + 2, w]);
}

// Sled for the Pi Zero 2 W, modelled flat (print orientation): plate on z=0,
// standoffs up, CSI-connector end of the Pi at y=0 over the front of the sled.
module sled() {
    off = pi_front_z - sled_front_z;   // Pi overhang past the sled front (negative = behind)
    difference() {
        union() {
            translate([-sled_w/2, 0, 0]) cube([sled_w, sled_len, sled_t]);
            for (h = pi_holes) translate([h[0] - pi_x, h[1] - off, 0]) cylinder(d=5, h=sled_t + sled_standoff, $fn=24);
            // pull tab at the front, below the camera ribbon loop
            translate([-6, -0.01, 0]) cube([12, 2, sled_t + 2.5]);
        }
        for (h = pi_holes) translate([h[0] - pi_x, h[1] - off, -1]) cylinder(d=2.2, h=sled_t + sled_standoff + 2, $fn=16);   // M2.5 self-tap
        translate([0, 6, -1]) cylinder(d=6, h=sled_t + 2);   // finger hole to pull the sled out
        // lighten / airflow
        for (y=[16:12:sled_len - 14]) translate([-6, y, -1]) cube([12, 7, sled_t + 2]);
    }
}

// camera frame: origin at lens front centre, +Z = optical axis, +Y = image up.
// Children are placed in faceplate coordinates (z=0 inner face, z=face_t outer face).
module cam_frame() {
    translate([0, 0, face_t - lens_setback]) rotate([0,0,180]) rotate([cam_tilt,0,0]) children();
}

module cam_aperture() {
    a0 = cam_barrel_d/2 + 0.4;
    L  = 12;
    hull() {
        translate([-a0, -a0, -0.01]) cube([2*a0, 2*a0, 0.01]);
        translate([-(a0 + L*tan(cam_hfov/2 + cam_fov_margin)), -(a0 + L*tan(cam_vfov/2 + cam_fov_margin)), L])
            cube([2*(a0 + L*tan(cam_hfov/2 + cam_fov_margin)), 2*(a0 + L*tan(cam_vfov/2 + cam_fov_margin)), 0.01]);
    }
}

module faceplate() {
    fd = pod_ring_od - 6;
    difference() {
        union() {
            cylinder(d=fd, h=face_t);
            translate([-2, -fd/2 - 1.2, 0]) cube([4, 2.5, face_t]);   // alignment key (top)
            // Camera Module 3 standoffs, tilted with the camera
            intersection() {
                cam_frame() for (p = cam_holes) translate([p[0], p[1], -cam_lens_h]) cylinder(d=cam_standoff_d, h=cam_lens_h + 2, $fn=24);
                translate([0,0,-30]) cylinder(d=fd, h=30 + face_t - 0.3);
            }
        }
        cam_frame() {
            cam_aperture();
            translate([0,0,-cam_barrel_h - 0.5]) cylinder(d=cam_barrel_d + 1.2, h=cam_barrel_h + 1, $fn=48);
            translate([-cam_housing/2, -cam_housing/2, -cam_lens_h - 0.01]) cube([cam_housing, cam_housing, cam_lens_h - cam_barrel_h + 0.3]);
            // PCB + back-side parts must never touch the standoff faces except at the holes
            translate([-cam_pcb[0]/2 - 0.5, -(cam_pcb[1] - cam_top) - 0.5, -cam_lens_h - cam_pcb[2] - cam_back - 5])
                cube([cam_pcb[0] + 1, cam_pcb[1] + 1, cam_pcb[2] + cam_back + 5]);
            for (p = cam_holes) translate([p[0], p[1], -cam_lens_h - 1]) cylinder(d=1.7, h=6, $fn=16);   // M2 pilot
        }
        // screw holes to pod ring (countersunk)
        for (a=[30:120:270]) rotate([0,0,a]) translate([face_screw_rr, 0, -1]) {
            cylinder(d=2.3, h=face_t + 2, $fn=16);
            translate([0,0,1 + face_t - 1.2]) cylinder(d1=2.3, d2=4.3, h=1.2 + eps, $fn=16);
        }
        // decorative indicator slits (like the original's LED/mic marks)
        for (s=[-1,1]) translate([s*17, 0, face_t - 0.6]) hull() {
            translate([-2.5,0,0]) cylinder(d=1.6, h=1, $fn=12);
            translate([2.5,0,0]) cylinder(d=1.6, h=1, $fn=12);
        }
    }
}

/* ---------- reference geometry (not printed) ---------- */
module camera_module3() {   // camera frame, from the official STEP model
    yb = -(cam_pcb[1] - cam_top);   // bottom (connector) edge
    translate([-cam_pcb[0]/2, yb, -cam_lens_h - cam_pcb[2]]) cube(cam_pcb);
    translate([-5.45, -5.45, -cam_lens_h]) cube([10.9, 10.9, cam_sq_h - 0.03]);        // AF / holder block
    translate([0,0,-cam_barrel_h - 0.1]) cylinder(d=cam_barrel_d, h=cam_barrel_h + 0.1);  // lens body
    translate([-5.4, -5.4, -cam_lens_h]) cube([11.15, 18.1, 2.06]);                    // front-side flex/stiffener
    translate([-11.46, yb + 0.37, -cam_lens_h - cam_pcb[2] - cam_back]) cube([22.92, 6.54, cam_back]);   // FPC connector
}

module usb_plug_env() {   // pod coords: adapter at the PWR port + USB-C plug running back to the pod back
    x0 = pi_x + pi_size[0]/2 + 0.5;
    yc = pi_y_bot - pi_size[2] - 1.3;   // port centre height
    translate([x0, yc - usb_env[1]/2, -pod_len + pod_wall + 2]) cube([usb_env[0], usb_env[1], usb_port_z + usb_env[2]/2 + pod_len - pod_wall - 2]);
}

module pi_zero2w() {   // pod coords
  translate([pi_x, 0, 0]) {
    translate([-pi_size[0]/2, pi_y_bot - pi_size[2], pi_front_z - pi_size[1]]) cube([pi_size[0], pi_size[2], pi_size[1]]);
    // top-side parts (SiP, CSI, ports), worst-case envelope
    translate([-pi_size[0]/2 + 1, pi_y_bot - pi_size[2] - pi_top_h, pi_front_z - pi_size[1] + 1]) cube([pi_size[0] - 1, pi_top_h, pi_size[1] - 2]);
    translate([pi_size[0]/2 - 4, pi_y_bot - pi_size[2] - pi_top_h, pi_front_z - pi_size[1] + 6]) cube([5, pi_top_h, 52]);   // port overhang
    translate([-6, pi_y_bot - pi_size[2] - 1.4, pi_front_z - pi_size[1] - pi_sd]) cube([11, 1.4, pi_sd + 1]);   // microSD
  }
}

module pi_heatsink() {   // pod coords: room kept on the SiP for a finned heatsink
    translate([pi_x - hs_size[0]/2, hs_top_y, hs_z - hs_size[1]/2]) cube([hs_size[0], hs_size[2], hs_size[1]]);
}

module sled_in_pod() {
    // sled print frame -> pod frame (plate underside at +sled_y, standoffs toward -Y)
    multmatrix([[-1,0,0,0],[0,0,-1,sled_y],[0,-1,0,sled_front_z],[0,0,0,1]]) sled();
}

cup_od = cup_id + 2*cup_wall;

// Dock cup with bayonet: front face at origin, bore along -Y. Union with your body, then subtract dock_cut().
module dock_body() { rotate([90,0,0]) cylinder(d=cup_od, h=cup_depth + 2); }
module dock_cut() {
    translate([0, 1, 0]) rotate([90,0,0]) cylinder(d=cup_id, h=cup_depth + 1);
    mirror([0,1,0]) bayonet_cut_y();
    translate([0, -cup_depth + 1, 0]) rotate([90,0,0]) cylinder(d=cable_id, h=40);
}
// Pod with its front ring at the dock face (origin), pointing +Y.
module pod_docked(ex=0, electronics=true, parts=true) {
    translate([0, ex, 0]) rotate([-90,0,0]) {
        if (parts) color("#3a3d42") { pod(); translate([0,0,pod_ring_t - face_t + 0.01]) faceplate(); sled_in_pod(); }
        if (electronics) color("#2e8b57", 0.8) { translate([0,0,pod_ring_t - face_t]) cam_frame() camera_module3(); pi_zero2w(); usb_plug_env(); }
        if (electronics) color("#b8bcc4", 0.8) pi_heatsink();
    }
}

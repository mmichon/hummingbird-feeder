// "Periscope" hanging hummingbird feeder
//
// The camera pod's dock is the body: a tube that hangs level from a fin eyelet on top,
// with a short visor over the faceplate. Under it, a slim keel-shaped nectar trough runs
// the full length of the tube and pokes out in front, where its single flower port sits
// in front of the lens, ringed by an arched perch. The trough slides out forward on
// rails in two side cheeks for cleaning.
// Balance: the trough reaches back past the tube so the nectar's centre sits nearly
// under the eyelet, and the feeder hangs within a few degrees of level from full to
// empty (run balance.py).
//
// Coordinates: X = width, Y = forward, Z = up. Origin = pod axis at the dock face.
//
// Parts: frame (dock + visor + cheeks + eyelet, prints back-down with no supports),
//        trough, lid, pod / faceplate / sled (shared with ../nook-bird-feeder).

include <camera_pod.scad>

part = "assembly";
$fn = 72;

/* ---------- Aim ---------- */
lens_y    = pod_ring_t;
subj_d    = 66;                                   // lens to bird's head
tgt       = [lens_y + subj_d*cos(cam_tilt), -subj_d*sin(cam_tilt)];
port_top  = tgt[1] - 14;                          // head ~14 mm above the port
port_y    = tgt[0] - 6;                           // head just beyond the port
port_d    = 4.5;
flower_h  = 5;                                    // flower height above the lid (to the port top)
flower_r  = 8.8;                                  // petal tip radius
boss_d    = 8;  boss_h = 1.8;                     // the flower presses onto a boss on the lid
// Three ports: one in front of the lens, two set back to the sides (an arc round the perch's centre)

/* ---------- Keel trough: a stadium in plan, flange chamfer rides on the cheek rails ---------- */
dock_back = -(cup_depth + 2);
kw        = 24;                        // half width
ky1       = port_y + 22;               // front
ky0       = dock_back - 24;            // back: past the tube, to keep the nectar under the eyelet
kr        = kw - 1;                    // corner radius
lid_t     = 2.5;
lip_h     = 3;  lip_t = 2;
rim_z     = port_top - flower_h - lid_t;
tr_h      = 24;                        // ~19 mm of nectar under the port top
tr_bot    = rim_z - tr_h;
fl        = 4;                         // flange overhang (45 deg)
fl_z      = rim_z - 6;                 // top of the flange chamfer
wall      = 2.4;
perch_c   = ky1 - kw - fl;             // centre of the front end, where the perch arc is centred
perch_r   = kw - 4;
perch_a   = 70;                        // the perch arc runs +-perch_a from straight ahead
ports     = [[0, port_y, 0], [-15, port_y - 11, 18], [15, port_y - 11, -18]];   // x, y, petal rotation

/* ---------- Frame ---------- */
cheek_x   = kw + fl + 0.5;             // inner face of the cheeks
cheek_t   = 4;
rail_z    = fl_z - fl - 4;             // underside of the rails
cheek_y1  = 2;                         // front of the cheeks at the rail; they lean back to y = -2 at the top to clear the pod ring
eyelet_y  = -32;                       // over the CoM at half full (balance.py)
eyelet_h  = 16;                        // eyelet centre above the tube
eyelet_bore = 7;
tube_top  = cup_od/2;

module rbox(w, y0, y1, r, z0, h, g=0) {
    translate([0,0,z0]) linear_extrude(h) offset(r=r + g) offset(delta=-r)
        translate([-w, y0]) square([2*w, y1 - y0]);
}

module trough_outer(g=0) {
    hull() {   // body, with a soft bevel round the bottom edge
        rbox(kw - 3.5, ky0 + 3.5, ky1 - 3.5, kr - 3.5, tr_bot - g, 0.01, g);
        rbox(kw - 2.2, ky0 + 2.2, ky1 - 2.2, kr - 2.2, tr_bot + 1.2 - g, 0.01, g);
        rbox(kw, ky0, ky1, kr, fl_z - fl, 0.01, g);
    }
    hull() { rbox(kw, ky0, ky1, kr, fl_z - fl, 0.01, g); rbox(kw + fl, ky0 - fl, ky1 + fl, kr + fl, fl_z, 0.01, g); }
    hull() {   // lip, with its top outer edge bevelled
        rbox(kw + fl, ky0 - fl, ky1 + fl, kr + fl, fl_z, rim_z + lip_h - 1 - fl_z + g, g);
        rbox(kw + fl - 1, ky0 - fl + 1, ky1 + fl - 1, kr + fl - 1, fl_z, rim_z + lip_h - fl_z + g, g);
    }
}

module trough_cavity() hull() {
    rbox(kw - 2 - wall, ky0 + 2 + wall, ky1 - 2 - wall, kr - 2 - wall, tr_bot + wall, 0.01);
    rbox(kw + fl - lip_t - 3, ky0 - fl + lip_t + 3, ky1 + fl - lip_t - 3, kr + fl - lip_t - 3, rim_z + eps, 0.01);
}

// Stops, all on the trough so the frame needn't be reprinted. Nothing holds the trough down but
// gravity, so a lug under each side of the flange, just behind the rail's back end, drops in when
// the trough is pushed home: a forward pull meets its square face and can't lift it. To take the
// trough out, lift its back end by lug_h and pull; the lug then rides along the rail top. A second
// pair just ahead of the rails' front ends stops it being pushed in too far.
// Each lug is the flange chamfer pushed down by lug_h, so its underside is still 45 deg (no supports).
lug_h   = 1.2;                         // how far the trough's back must be lifted to release it
lug_c   = 0.3;                         // gap to the rail ends when seated (play = 2 * lug_c)
rail_y1 = cheek_y1 - 4;                // rail front end
rail_y0 = dock_back + 10;              // rail back end at its inner edge; it runs back 45 deg in plan
module lug_section(h) polygon([[kw, fl_z - fl], [kw + fl, fl_z], [kw + fl, fl_z - h], [kw, fl_z - fl - h]]);
module lug_slice(y0, y1, h) translate([0, y1, 0]) rotate([90,0,0]) linear_extrude(y1 - y0) lug_section(h);
module trough_stops() for (s=[0,1]) mirror([s, 0, 0]) {
    // back lugs: a 45 deg face (in plan) matching the rail's chamfered back end, ramped behind
    k = rail_y0 - lug_c + kw + 0.6;    // face: x + y = k
    intersection() {
        hull() {
            lug_slice(k - kw - fl - 1.5, k - kw, lug_h);
            lug_slice(ky0 + kr + 0.5, ky0 + kr + 0.51, 0.01);
        }
        translate([0, 0, fl_z - 20]) linear_extrude(30)
            polygon([[kw - 1, k - kw + 1], [kw + fl + 1, k - kw - fl - 1], [kw + fl + 1, ky0], [kw - 1, ky0]]);
    }
    // front lugs
    hull() {
        lug_slice(rail_y1 + lug_c, rail_y1 + lug_c + 4, lug_h);
        lug_slice(rail_y1 + lug_c + 7, rail_y1 + lug_c + 7.01, 0.01);
    }
}

module trough() {
    difference() {
        union() { trough_outer(); trough_stops(); }
        trough_cavity();
        rbox(kw + fl - lip_t, ky0 - fl + lip_t, ky1 + fl - lip_t, kr + fl - lip_t, rim_z, 20);
        // finger notch at the back of the lip, to lift the lid
        translate([0, ky0 - fl, rim_z + lip_h]) rotate([0,90,0]) cylinder(d=6, h=14, center=true, $fn=24);
    }
}

// A flower port, printed on its own so it can be a different colour from the lid. It prints
// flat-bottomed (no supports) and presses onto a ribbed boss on the lid; pull it off to clean.
// Two layers of five overlapping, heart-tipped petals with soft edges and a raised midrib,
// round a trumpet throat with a rolled lip that funnels into the ø4.5 port.
module petal_2d(L, w) difference() {
    hull() { translate([1.5, 0]) circle(r=1.4, $fn=20); translate([L - w/2, 0]) circle(r=w/2, $fn=40); }
    translate([L + 0.4, 0]) circle(r=w*0.18, $fn=20);                    // notch: a heart-shaped tip
}
module petal(L, w, t) {
    hull() {   // soft top edge
        linear_extrude(t - 0.6) petal_2d(L, w);
        linear_extrude(t) offset(r=-0.6, $fn=16) petal_2d(L, w);
    }
    hull() {   // midrib
        translate([2.5, 0, t - 0.1]) sphere(r=0.4, $fn=12);
        translate([L - w*0.45, 0, t - 0.1]) sphere(r=0.4, $fn=12);
    }
}
module flower() difference() {
    union() {
        intersection() {
            union() {
                for (a=[0:72:359]) rotate([0, 0, a + 90]) petal(flower_r, 7, 1.5);
                for (a=[0:72:359]) rotate([0, 0, a + 126]) translate([0, 0, 0.01]) petal(flower_r - 2.4, 5, 2.5);
            }
            translate([-20, -20, 0]) cube([40, 40, 10]);
        }
        rotate_extrude($fn=48) polygon([   // trumpet throat with a rolled lip
            [port_d/2, 0], [4.9, 0], [4.8, boss_h + 0.6], [3.7, 3.7], [3.6, flower_h - 0.8], [3.95, flower_h - 0.3],
            [3.75, flower_h], [3.2, flower_h], [port_d/2, flower_h - 1]]);
    }
    translate([0, 0, -1]) cylinder(d=port_d, h=flower_h + 2, $fn=24);
    translate([0, 0, -eps]) cylinder(d=boss_d + 0.3, h=boss_h + 0.1, $fn=40);   // socket for the boss
}

// The boss each flower presses onto: four crush ribs give a tight fit without exact tolerances.
module boss() {
    cylinder(d=boss_d, h=boss_h - 0.5, $fn=40);
    translate([0, 0, boss_h - 0.5]) cylinder(d1=boss_d, d2=boss_d - 1, h=0.5, $fn=40);
    for (a=[45:90:359]) rotate([0, 0, a]) translate([boss_d/2, 0, 0]) {
        cylinder(r=0.35, h=boss_h - 0.9, $fn=12);
        translate([0, 0, boss_h - 0.9]) cylinder(r1=0.35, r2=0, h=0.5, $fn=12);
    }
}

module lid() {
    difference() {
        union() {
            hull() {   // plate, with its top edge bevelled
                rbox(kw + fl - lip_t - 0.4, ky0 - fl + lip_t + 0.4, ky1 + fl - lip_t - 0.4, kr + fl - lip_t - 0.4, rim_z, lid_t - 0.8);
                rbox(kw + fl - lip_t - 1.2, ky0 - fl + lip_t + 1.2, ky1 + fl - lip_t - 1.2, kr + fl - lip_t - 1.2, rim_z, lid_t);
            }
            for (p=ports) translate([p[0], p[1], rim_z + lid_t - eps]) boss();
            // arched perch round the front of the ports
            translate([0, perch_c, rim_z + lid_t - eps]) rotate([0,0,90 - perch_a]) rotate_extrude(angle=2*perch_a)
                translate([perch_r - 1.75, 0]) { square([3.5, 8 - 1.75]); translate([1.75, 8 - 1.75]) circle(d=3.5, $fn=24); }
            for (a=[-perch_a, perch_a]) translate([0, perch_c, rim_z + lid_t - eps]) rotate([0,0,90 + a])
                translate([perch_r, 0, 0]) { cylinder(d=3.5, h=8 - 1.75, $fn=24); translate([0,0,8 - 1.75]) sphere(d=3.5, $fn=24); }
        }
        for (p=ports) translate([p[0], p[1], rim_z - 1]) cylinder(d=port_d, h=20, $fn=24);
    }
}
module flowers_placed() for (p=ports) translate([p[0], p[1], rim_z + lid_t]) rotate([0, 0, p[2]]) flower();

// Fin eyelet with rounded edges: its sides slope at 45 deg or less, so it prints without support
// with the frame on its back. Its ends dive into the tube, so it blends into the top of it.
module eyelet() hull() {
    // (the front end stops short of the dock face, where the pod's ring sits)
    for (y=[eyelet_y - eyelet_h - 15, min(eyelet_y + eyelet_h + 15, -5)]) translate([0, y, tube_top - 3]) sphere(d=6, $fn=24);
    translate([0, eyelet_y, tube_top + eyelet_h]) rotate([0,90,0]) {
        cylinder(r=8, h=3, center=true);
        cylinder(r=6.5, h=6, center=true);
    }
}

// Visor: a rounded hood over the top of the pod's front ring, keeps rain off the faceplate.
// It clears the ring (r = pod_ring_od/2) by 1.5 mm and leaves the sides free to grip it.
hood_ri = pod_ring_od/2 + 1.5;
hood_t  = 4;
hood_y1 = 16;
hood_a  = 10;                          // the hood ends this far above horizontal
module hood_section(i=0) {             // in (r, y)
    offset(r=1.5 - i) offset(delta=-1.5) translate([hood_ri, -10]) square([hood_t, hood_y1 + 10]);
    offset(r=1.5 - i) offset(delta=-1.5) translate([cup_od/2 - 1, -10]) square([hood_ri - cup_od/2 + 2, 10]);
}
module hood() rotate([-90,0,0]) {      // local z -> +Y, local -y -> +Z
    rotate([0,0,180 + hood_a]) rotate_extrude(angle=180 - 2*hood_a) hood_section();
    for (a=[180 + hood_a, 360 - hood_a]) for (piece=[0,1]) hull() {   // rounded ends
        rotate([0,0,a]) rotate([90,0,0]) linear_extrude(0.01) intersection() { hood_section(); piece_mask(piece); }
        rotate([0,0,a + (a > 270 ? 3 : -3)]) rotate([90,0,0]) linear_extrude(0.01)
            intersection() { offset(r=-1.4) hood_section(); piece_mask(piece); }
    }
}
module piece_mask(piece) {
    if (piece == 0) translate([hood_ri - 0.01, -20]) square([20, 50]);
    else translate([0, -20]) square([hood_ri + 1, 20 + eps]);
}

// Rounds the tube's front edge and chamfers its back edge (the back is on the bed: 45 deg).
module tube_edges() rotate([-90,0,0]) rotate_extrude() {
    translate([cup_od/2 - 2, -2]) difference() { square([3, 3]); circle(r=2); }
    translate([0, -dock_back]) polygon([[cup_od/2 - 3, 0.1], [cup_od/2 + 0.5, 0.1], [cup_od/2 + 0.5, -3.5]]);
}

// A cheek with its outer edges rounded (r 1.5), as slices of an inset profile.
module cheek() hull() for (l=[[0, 0], [cheek_t - 1.5, 0], [cheek_t - 0.6, 0.3], [cheek_t - 0.2, 0.75], [cheek_t - 0.01, 1.5]])
    translate([l[0], 0, 0]) rotate([90,0,90]) linear_extrude(0.01) offset(delta=-l[1]) cheek_profile();
module cheek_profile() {   // in (Y, Z): tapers from the tube down to the rail
    offset(r=9) offset(delta=-9)
        polygon([[dock_back, 0], [dock_back + 8, rail_z], [cheek_y1, rail_z], [-2, 0]]);
}

// The swept volume of the seated trough's flange band sliding out to the front: the rail seat.
module trough_slot() hull() for (y=[0, 300]) translate([0, y, 0]) intersection() {
    trough_outer(0.4); translate([-200, -300, fl_z - fl - 0.5]) cube([400, 600, fl + 0.5 + 0.4]);
}

module frame() {
    difference() {
        union() {
            dock_body();
            hood();
            eyelet();
            // cheeks, each with a rail under the trough flange
            for (s=[-1,1]) {
                mirror([s > 0 ? 0 : 1, 0, 0]) translate([cheek_x, 0, 0]) cheek();
                intersection() {
                    // the back end is chamfered 45 deg into the cheek, so it prints without support (frame on its back)
                    hull() {
                        translate([s > 0 ? kw + 0.6 : -cheek_x - eps, dock_back + 10, rail_z]) cube([cheek_x - kw - 0.6 + eps, cheek_y1 - dock_back - 14, fl_z - rail_z]);
                        translate([s > 0 ? cheek_x - 0.01 : -cheek_x - eps, dock_back + 10 - (cheek_x - kw - 0.6), rail_z]) cube([0.01 + eps, 1, fl_z - rail_z]);
                    }
                    translate([s > 0 ? 0 : -cheek_x - cheek_t, 0, 0]) rotate([90,0,90]) linear_extrude(cheek_x + cheek_t) cheek_profile();
                }
            }
        }
        dock_cut();
        vent_channels();       // the pod's vents, all on the bottom, into the gap over the lid
        tube_edges();
        trough_slot();
        // a rounded window through each cheek, below the tube, with a bevelled outer edge
        for (s=[-1,1]) mirror([s > 0 ? 0 : 1, 0, 0]) hull() for (l=[[cheek_x - 1, 0], [cheek_x + cheek_t - 1.2, 0], [cheek_x + cheek_t + 0.5, 1.7]])
            translate([l[0], 0, 0]) rotate([0,90,0]) linear_extrude(0.01)
                hull() for (y=[dock_back + 26, -14]) translate([-(rail_z + 20), y]) circle(d=16 + 2*l[1]);
        translate([-5, eyelet_y, tube_top + eyelet_h]) rotate([0,90,0]) cylinder(d=eyelet_bore, h=10, $fn=32);
    }
}

module assembly(ex=0) {
    color("#e9e6df") frame();
    pod_docked(ex*1.2);
    color("#cfe8ff", 0.55) translate([0, ex*1.5, -ex*0.3]) trough();
    color("#5f9e4a") translate([0, ex*1.5, ex*0.3]) lid();
    color("#e0243a") translate([0, ex*1.5, ex*0.6 + 0.02]) flowers_placed();
}

if (part == "assembly") assembly();
if (part == "exploded") assembly(45);
if (part == "frame")    translate([0, 0, -dock_back]) rotate([90,0,0]) frame();   // back face on the bed, no supports
if (part == "trough")   translate([0, 0, -tr_bot]) trough();
if (part == "lid")      translate([0, 0, -rim_z]) lid();
if (part == "flower")   flower();                                                // print three
if (part == "flowers")  for (i=[0:2]) translate([(i - 1)*2*(flower_r + 2), 0, 0]) flower();
if (part == "pod")      rotate([180,0,0]) translate([0,0,-pod_ring_t]) pod();
if (part == "faceplate") translate([0,0,face_t]) rotate([180,0,0]) faceplate();
if (part == "sled")     sled();

/* ---------- Balance check (balance.py): each body in its assembled place ---------- */
fill = 1;    // nectar depth, as a fraction of the full depth
module nectar() intersection() {
    trough_cavity();
    translate([-300, -300, tr_bot + wall]) cube([600, 600, fill*(rim_z - 3 - tr_bot - wall)]);
}
if (part == "m_frame")  frame();
if (part == "m_trough") trough();
if (part == "m_lid")    lid();
if (part == "m_flowers") flowers_placed();
if (part == "m_pod")    pod_docked(electronics=false);
if (part == "m_elec")   pod_docked(parts=false);
if (part == "m_nectar") nectar();
echo("BALANCE", bodies=[["frame", "printed"], ["trough", "printed"], ["lid", "printed"], ["flowers", "printed"], ["pod", "printed"],
                        ["elec", "elec"], ["nectar", "nectar"]], eyelet=[eyelet_y, tube_top + eyelet_h]);

echo(str("Periscope: bird at ", subj_d, " mm, tilt ", round(cam_tilt*10)/10, ", lid-to-pod clearance ",
         round((-pod_ring_od/2) - (rim_z + lid_t + flower_h)), " mm, trough ", round(ky1 - ky0 + 2*fl), " mm long"));

// Fit checks: flowers apart, inside the lid edge, clear of the perch.
lid_edge = kw + fl - lip_t - 1.2;   // top of the lid's bevel, from (0, perch_c) on the front arc
echo(str("Flowers: gap between ", round(10*(norm([ports[1][0] - ports[0][0], ports[1][1] - ports[0][1]]) - 2*flower_r))/10,
         " mm, margin to lid edge ", round(10*(lid_edge - norm([ports[1][0], ports[1][1] - perch_c]) - flower_r))/10,
         " mm, to perch (front / arc end) ", round(10*(perch_r - 1.75 - (port_y - perch_c) - flower_r))/10, " / ",
         round(10*(norm([perch_r*sin(perch_a) - ports[2][0], perch_c + perch_r*cos(perch_a) - ports[2][1]]) - 1.75 - flower_r))/10, " mm"));

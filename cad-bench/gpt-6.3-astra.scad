/* HAFSKIP  |  round shield charging cradle  |  millimetres
   Print exactly as drawn: sole on Z=0, screen toward -Y. No supports.
   The lower arc grows out of a tangent-sided skirt; both iron bands,
   studs and boss grow on sloping shoulders. Each hook is solid down to
   the sole. The wire exits forward through open air, not a roofed tunnel.
   PLA, 0.4 nozzle, 0.20 layers, 3 perimeters, 5 top/bottom, 15% gyroid.
   ESTIMATE (defaults, ordinary desktop printer): 9-13 hours, 170 g PLA.

   Fit: measure the case, not the bare handset. Two parallel cheeks touch
   the flat case back; their square seats bear on the bottom edge. Drop
   the phone in along the cheeks. Front hooks are stops, not clamps:
   1.0 total free play normal to the screen allows for extrusion swell,
   layer ridges and case variation. Sides are open; the pads end inboard
   of rounded corners. Assumes a flat case back over the contact strips.
   Thread a straight bottom plug up between the hooks before docking.
   The shield's outer face looks across the desk; the inner band and
   rivet heads frame the phone on the user's side.
*/

// Handset and connector
phone_w = 76;            // overall case width
phone_t = 11.5;          // overall case thickness; drives both hooks
phone_h = 160;           // reference length for balance / contact check
lean = 15;               // degrees aft of vertical
fit = 1.0;               // total normal clearance at hook
corner_inset = 8;        // keep contact pads away from case corners
hook_wall = 4;           // hook thickness normal to glass
hook_h = 9;              // retention above seat, along screen
plug_w = 14;             // plug shell width envelope
plug_len = 25;           // rigid length including strain relief
wire_r = 2;              // cord outside radius
bend = 13;               // reserved cable centreline turn radius
finger_gap = 7;          // space either side of plug in open slot
seat_z = 46;             // back/bottom intersection above desk

// Shield blank and sole
shield_d = 146;          // diameter across the plank blank
blank = 7;               // plank thickness before scoring
toe = 6;                 // sole thickness
foot_w = 116;            // overall sole width
foot_r = 10;             // plan corner radius
fore = 43;               // sole reach forward of seat origin
heel = 20;               // sole extension behind shield blank
bottom_gap = 5;          // nominal disc bottom to sole, on flared skirt
skirt_angle = 36;        // target flare from vertical; snap to circle facets
back_gap = 4;            // minimum horizontal gap behind extended phone plane
pad_drop = 21;           // end of back pads below shield crown
foot_flare = 6;          // additional toe under each hook

// Forged details, all relief depths measured out from the blank
edge_land = 1.2;         // exposed wood outside the iron, avoids coincident faces
band_w = 11;             // radial width at root
band_z = 2.6;            // proud height on both sides
rivet_n = 16;            // evenly spaced fasteners around each band
stud_r = 2.35;           // radius at shoulder
stud_z = 1.1;            // rise above hardware
flange_r = 30;           // boss mounting plate radius
flange_z = 2;            // mounting plate projection
bolt_n = 8;              // fasteners around boss
bolt_circle = 25;        // bolt circle radius
cap_r = 21;              // boss radius at plate
cap_z = 14;              // additional boss projection
bevel = 1.10;            // radial run per unit relief depth
board_pitch = 17;        // plank seam spacing
score_w = 1.4;           // vertical seam width
score_d = 1.0;           // seam recess depth
score_margin = 2;        // land between seam ends and hardware

// Construction and manufacturing bounds
$fn = 96;                // full circle resolution
lap = 0.5;               // hidden union overlap, not a printed detail
min_wall = 2.4;          // minimum structural section
min_detail = 0.8;        // minimum visible detail
bed = 220;               // square build plate
right = 90;              // quarter turn, degrees
turn = 4*right;
s = sin(lean); c = cos(lean);
R = shield_d/2;
cz = toe + bottom_gap + R;
top = cz + R;
pad_z = top - pad_drop;
slot = plug_w + 2*finger_gap;
pad_out = phone_w/2 - corner_inset;
pad_w = pad_out - slot/2;
throat = phone_t + fit;
function plane(z) = (z-seat_z)*tan(lean);
// Even the tips of the inner studs sit behind the extended contact plane.
front = plane(top) + back_gap + band_z + stud_z;
rear = front + blank;
tail = rear + heel;
root = toe-lap;
tangent = floor(skirt_angle*$fn/turn)*turn/$fn;
skirt_run = tan(tangent);
spread = R*cos(tangent) - (cz-R*sin(tangent)-root)*skirt_run;
rim = R-edge_land;
field = rim-band_w-score_margin;
keep = flange_r+score_margin;

assert(lean>0 && lean<right/2 && skirt_run<=1 && bevel>=1);
assert(min(blank-2*score_d,hook_wall,pad_w,toe)>=min_wall);
assert(slot>=plug_w && seat_z-toe >= plug_len*c+bend+wire_r);
assert(pad_z>seat_z && pad_z<seat_z+phone_h*c);
assert(pad_out < min(spread,sqrt(R*R-pow(pad_z-cz,2))));
assert(spread>0 && spread+lap<foot_w/2 && pad_out<foot_w/2-foot_r);
assert(fore>(throat+hook_wall)*c+foot_flare && heel>flange_z+cap_z);
assert(max(shield_d,foot_w,fore+tail)<=bed);
assert(min(score_w,score_d,2*(stud_r-bevel*stud_z),cap_r-cap_z*bevel)>=min_detail);
assert(band_w/2-band_z*bevel>=stud_r && bolt_circle+stud_r<=flange_r-flange_z*bevel);
assert(bolt_circle-stud_r>=cap_r && field>keep);
assert(plane(seat_z+phone_h*c/2)-phone_t*c/2 < tail);

// Extrude a desk-frame Y,Z profile along +X.
module across(x,w,p) {
    translate([x,0,0]) rotate([right,0,right]) linear_extrude(w) polygon(p);
}
module sole() {
    linear_extrude(toe) hull()
        for(x=[-1,1],y=[-fore+foot_r,tail-foot_r])
            translate([x*(foot_w/2-foot_r),y]) circle(r=foot_r);
}
// Local (u,v): u forward, normal to screen; v up along screen.
function seat(u,v) = [-u*c+v*s, seat_z+u*s+v*c];
module cheek() {
    outer = throat+hook_wall;
    across(slot/2,pad_w,[
        [-outer*c-foot_flare,root], [front+lap,root],
        [front+lap,pad_z], [plane(pad_z),pad_z],
        seat(0,0), seat(throat,0), seat(throat,hook_h),
        seat(outer,hook_h), seat(outer,0)]);
}
// Replace just the unsupported underside of the circle by two tangents.
module boards() {
    sweep = 2*(right+tangent);
    n = round($fn*sweep/turn);
    outline = concat([[spread,root]],
        [for(i=[0:n]) let(a=-tangent+sweep*i/n) [R*cos(a),cz+R*sin(a)]],
        [[-spread,root]]);
    translate([0,rear,0]) rotate([right,0,0]) linear_extrude(blank) polygon(outline);
}
// Recessed plank lines stop short of the ironwork; ramp out at both ends.
module seam(x,lo,hi) {
    ramp = score_d*bevel;
    if(hi-lo>2*ramp+min_detail)
        across(x-score_w/2,score_w,[[rear+lap,cz+lo],[rear,cz+lo],
            [rear-score_d,cz+lo+ramp],[rear-score_d,cz+hi-ramp],
            [rear,cz+hi],[rear+lap,cz+hi]]);
}
module shield() {
    difference() {
        boards();
        for(i=[-floor(field/board_pitch):floor(field/board_pitch)]) {
            x = i*board_pitch;
            limit = sqrt(field*field-x*x);
            if(abs(x)<keep) {
                stop = sqrt(keep*keep-x*x);
                seam(x,-limit,-stop); seam(x,stop,limit);
            } else seam(x,-limit,limit);
        }
    }
}
// Local XY is shield face, +Z points out of it. Every radial profile
// narrows toward the viewer, including the INSIDE edge of the band.
module raised(r,h) {
    translate([0,0,-lap]) cylinder(h=lap+h,r1=r+lap*bevel,r2=r-h*bevel);
}
module fasteners(n,r,z) {
    for(i=[0:n-1]) rotate([0,0,turn*i/n]) translate([r,0,z]) raised(stud_r,stud_z);
}
module binding() {
    inner = rim-band_w;
    run = band_z*bevel;
    rotate_extrude() polygon([[inner,-lap],[rim,-lap],[rim,0],
        [rim-run,band_z],[inner+run,band_z],[inner,0]]);
    fasteners(rivet_n,rim-band_w/2,band_z);
}
module umbo() {
    raised(flange_r,flange_z);
    fasteners(bolt_n,bolt_circle,flange_z);
    translate([0,0,flange_z]) raised(cap_r,cap_z);
}
union() {
    sole();
    cheek(); mirror([1,0,0]) cheek();
    shield();
    translate([0,front,cz]) rotate([right,0,0]) binding();
    translate([0,rear,cz]) rotate([-right,0,0]) { binding(); umbo(); }
}

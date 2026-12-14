#!/usr/bin/env python3
"""Centre-of-mass and hang-tilt check for a hanging feeder.

Usage: balance.py <file.scad>

The .scad file must define:
  part = "m_<body>" for each body, drawn in its assembled place, and
  echo("BALANCE", bodies=[["name", "printed"|"elec"|"nectar"], ...], eyelet=[y, z]).
Each body is exported to STL and its volume and centroid computed (signed tetrahedra).
Masses: printed parts in PETG (1.27 g/cm3) as a 1.26 mm solid shell over the surface plus 15 % infill, electronics a fixed 30 g
(Pi Zero 2 W, Camera Module 3, USB adapter and cable inside the pod, screws), nectar 1.07 g/mL.
Nectar is checked full, at half depth and empty. The feeder hangs from the eyelet, so it pitches until the CoM is under it:
tilt = atan((com_y - eyelet_y) / (eyelet_z - com_z)), positive = nose down.
"""
import math, os, re, subprocess, sys, tempfile

OPENSCAD = "/opt/homebrew/bin/openscad"
PETG = 1.27       # g/cm3
SHELL = 1.26       # mm of solid shell under every surface (3 x 0.42 mm walls; top/bottom skins about the same)
INFILL = 0.15      # sparse infill fraction
ELEC_MASS = 30.0
NECTAR_DENSITY = 1.07


def stl_props(path):
    """Volume (mm3) and centroid of a closed ASCII or binary STL."""
    data = open(path, "rb").read()
    tris = []
    if data[:5] == b"solid" and b"facet" in data[:400]:
        v = [tuple(map(float, m)) for m in re.findall(rb"vertex\s+(\S+)\s+(\S+)\s+(\S+)", data)]
        tris = [v[i:i + 3] for i in range(0, len(v), 3)]
    else:
        import struct
        n = struct.unpack("<I", data[80:84])[0]
        for i in range(n):
            f = struct.unpack("<12f", data[84 + 50 * i: 84 + 50 * i + 48])
            tris.append((f[3:6], f[6:9], f[9:12]))
    V = cx = cy = cz = A = ax = ay = az = 0.0
    for a, b, c in tris:
        u = [b[i] - a[i] for i in range(3)]; w = [c[i] - a[i] for i in range(3)]
        t = 0.5 * math.sqrt((u[1]*w[2] - u[2]*w[1])**2 + (u[2]*w[0] - u[0]*w[2])**2 + (u[0]*w[1] - u[1]*w[0])**2)
        A += t; ax += t * (a[0] + b[0] + c[0]) / 3; ay += t * (a[1] + b[1] + c[1]) / 3; az += t * (a[2] + b[2] + c[2]) / 3
        d = (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0])
             + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0
        V += d
        cx += d * (a[0] + b[0] + c[0]) / 4
        cy += d * (a[1] + b[1] + c[1]) / 4
        cz += d * (a[2] + b[2] + c[2]) / 4
    return V, (cx / V, cy / V, cz / V), A, (ax / A, ay / A, az / A)


def main(scad):
    tmp = tempfile.mkdtemp()
    log = subprocess.run([OPENSCAD, "-o", os.path.join(tmp, "echo.csg"), scad], capture_output=True, text=True).stderr
    m = re.search(r'ECHO: "BALANCE", bodies = (\[.*?\]\]), eyelet = \[([-\d.e]+), ([-\d.e]+)\]', log)
    if not m:
        sys.exit("no BALANCE echo in " + scad + "\n" + log[-2000:])
    bodies = re.findall(r'\["(\w+)", "(\w+)"\]', m.group(1))
    ey, ez = float(m.group(2)), float(m.group(3))

    def export(job):
        name, fill = job
        p = os.path.join(tmp, f"{name}_{fill}.stl")
        subprocess.run(["timeout", "900", OPENSCAD, "-o", p, "-D", f'part="m_{name}"', "-D", f"fill={fill}", scad],
                       capture_output=True, text=True)
        return p

    # nectar bodies are exported full and at half depth (fill = fraction of the depth)
    jobs = [(n, 1) for n, k in bodies] + [(n, 0.5) for n, k in bodies if k == "nectar"]
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(8) as ex:
        paths = dict(zip(jobs, ex.map(export, jobs)))

    def mass_of(name, kind, fill):
        V, c, A, ca = stl_props(paths[(name, fill)])
        if kind == "elec":
            return ELEC_MASS, c
        if kind == "nectar":
            return V / 1000 * NECTAR_DENSITY, c
        shell = min(V, A * SHELL)             # solid perimeters / skins (at the surface centroid)
        core = (V - shell) * INFILL           # sparse infill (at the volume centroid, near enough)
        return (shell + core) / 1000 * PETG, tuple((shell * ca[i] + core * c[i]) / (shell + core) for i in range(3))

    for name, kind in bodies:
        m_, c = mass_of(name, kind, 1)
        print(f"  {name:10s} {kind:8s} {m_:7.1f} g   at y {c[1]:7.1f}  z {c[2]:7.1f}  (x {c[0]:5.1f})")
    print(f"  eyelet at y {ey:.1f}, z {ez:.1f}")
    for label, fill in (("full", 1), ("half", 0.5), ("empty", 0)):
        rows = [mass_of(n, k, fill if k == "nectar" else 1) for n, k in bodies if fill or k != "nectar"]
        M = sum(r[0] for r in rows)
        y = sum(r[0] * r[1][1] for r in rows) / M
        z = sum(r[0] * r[1][2] for r in rows) / M
        tilt = math.degrees(math.atan2(y - ey, ez - z))
        print(f"  {label:5s}: {M:6.0f} g, CoM y {y:6.1f} z {z:6.1f}, hangs {abs(tilt):.1f} deg "
              f"{'nose down' if tilt > 0 else 'nose up'}")


if __name__ == "__main__":
    main(sys.argv[1])

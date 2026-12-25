// A moon drawn point by point: a sphere with its own seas and craters, lit from
// one side, so its phase can be any angle.
function makeMoon(canvas) {
  const size = canvas.width;
  const context = canvas.getContext("2d");
  const image = context.createImageData(size, size);
  const MAP = 512; // the surface, unrolled

  let seed = 7;
  const random = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  const surface = new Float32Array(MAP * (MAP / 2)).fill(.86);
  const stamp = (count, smallest, largest, paint) => {
    for (let i = 0; i < count; i++) {
      const cx = random() * MAP, cy = random() * MAP / 2, radius = smallest + random() ** 3 * (largest - smallest);
      for (let y = Math.max(0, Math.floor(cy - radius * 1.3)); y < Math.min(MAP / 2, cy + radius * 1.3); y++) {
        for (let x = Math.floor(cx - radius * 1.3); x < cx + radius * 1.3; x++) {
          const distance = Math.hypot(x - cx, y - cy) / radius;
          if (distance < 1.3) surface[y * MAP + ((x + MAP) % MAP)] += paint(distance);
        }
      }
    }
  };
  stamp(34, 18, 70, (d) => -.09 * Math.max(0, 1 - d * d)); // seas
  stamp(300, 2, 17, (d) => (d < .8 ? -.05 * (1 - d * d) : d < 1.15 ? .06 : 0)); // craters
  for (let i = 0; i < surface.length; i++) surface[i] += (random() - .5) * .06;

  // Where each point of the disc is on the sphere, worked out once.
  const points = [];
  const half = size / 2;
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      const nx = (x + .5 - half) / half, ny = (y + .5 - half) / half, square = nx * nx + ny * ny;
      if (square >= 1) continue;
      const nz = Math.sqrt(1 - square);
      points.push({
        at: (y * size + x) * 4, nx, nz,
        u: (Math.atan2(nx, nz) / (2 * Math.PI) + 1) * MAP,
        row: Math.floor((Math.asin(ny) / Math.PI + .5) * (MAP / 2 - 1)) * MAP,
        edge: Math.min(1, (1 - Math.sqrt(square)) * half),
      });
    }
  }

  /** phase: 0 is new, 1 is full. spin: turns of the surface. */
  return function draw(phase, spin) {
    const angle = (1 - phase) * Math.PI * .92; // where the light comes from
    const lightX = -Math.sin(angle), lightZ = Math.cos(angle);
    const data = image.data;
    for (const point of points) {
      const value = surface[point.row + (Math.floor(point.u + spin * MAP) % MAP)];
      const lit = Math.max(0, Math.min(1, (point.nx * lightX + point.nz * lightZ) * 3.2));
      const shade = value * (.45 + .55 * point.nz ** .5);
      data[point.at] = 26 + lit * (shade * 255 - 8);
      data[point.at + 1] = 20 + lit * (shade * 245 - 8);
      data[point.at + 2] = 52 + lit * (shade * 232 - 30);
      data[point.at + 3] = point.edge * 255;
    }
    context.putImageData(image, 0, 0);
  };
}

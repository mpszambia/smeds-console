import type { StyleSpecification } from 'maplibre-gl';

/**
 * Where the console's maps come from. One setting, so the source can change without touching the maps:
 *
 *  - Default: OpenStreetMap's standard raster tiles (light internal use is within their tile policy;
 *    the attribution below is required).
 *  - Own server (planned): set VITE_MAP_STYLE_URL at build time to a MapLibre style JSON whose source is
 *    a self-hosted Zambia PMTiles file (refreshed from the Protomaps daily build), e.g. /maps/style.json.
 */
const OSM_RASTER: StyleSpecification = {
  version: 8,
  sources: {
    osm: {
      type: 'raster',
      tiles: ['https://tile.openstreetmap.org/{z}/{x}/{y}.png'],
      tileSize: 256,
      maxzoom: 19,
      attribution: '© <a href="https://www.openstreetmap.org/copyright" target="_blank" rel="noopener">OpenStreetMap</a> contributors',
    },
  },
  layers: [{ id: 'osm', type: 'raster', source: 'osm' }],
};

export const MAP_STYLE: string | StyleSpecification = import.meta.env.VITE_MAP_STYLE_URL || OSM_RASTER;

/** Zambia, for maps with nothing to centre on. */
export const ZAMBIA_BOUNDS: [[number, number], [number, number]] = [[21.9, -18.1], [33.8, -8.2]];

import maplibregl, { type GeoJSONSource, type Map as MapLibreMap } from 'maplibre-gl';
import 'maplibre-gl/dist/maplibre-gl.css';
import { useEffect, useRef } from 'react';
import { MAP_STYLE, ZAMBIA_BOUNDS } from '@/lib/mapStyle';

export interface MapPin {
  id: number;
  lat: number;
  lng: number;
  /** Tooltip / label text. */
  title: string;
  /** Pin colour; defaults to SMEDS red. */
  colour?: string;
  /** Drawn hollow: the position is an estimate (e.g. the district's centre), not recorded. */
  approximate?: boolean;
}

interface Props {
  pins: MapPin[];
  /**
   * Position picking: while set, clicking the map moves a draggable marker there and reports it.
   * `picked` is the marker's current position (null: no marker yet).
   */
  picking?: { picked: { lat: number; lng: number } | null; onPick: (lat: number, lng: number) => void };
  /** Called when a pin is clicked. */
  onPinClick?: (id: number) => void;
  /** Zoom used when there is exactly one pin. */
  singleZoom?: number;
  label: string;
}

/**
 * A map inside the console (MapLibre GL). Pins are drawn as a GeoJSON circle layer, so thousands stay fast.
 * With no pins it shows Zambia; with one it centres on it; with several it fits them all.
 */
export default function MapView({ pins, onPinClick, singleZoom = 13, label, picking }: Props) {
  const box = useRef<HTMLDivElement>(null);
  const map = useRef<MapLibreMap | null>(null);
  const click = useRef(onPinClick);
  click.current = onPinClick;
  const pick = useRef(picking);
  pick.current = picking;
  const marker = useRef<maplibregl.Marker | null>(null);

  useEffect(() => {
    if (!box.current) return;
    const m = new maplibregl.Map({ container: box.current, style: MAP_STYLE, bounds: ZAMBIA_BOUNDS, fitBoundsOptions: { padding: 20 }, attributionControl: { compact: true } });
    m.addControl(new maplibregl.NavigationControl({ showCompass: false }), 'top-right');
    m.on('load', () => {
      m.addSource('pins', { type: 'geojson', data: { type: 'FeatureCollection', features: [] } });
      m.addLayer({
        id: 'pins', type: 'circle', source: 'pins',
        paint: {
          'circle-radius': 6,
          'circle-color': ['case', ['get', 'approximate'], '#ffffff', ['get', 'colour']],
          'circle-stroke-width': ['case', ['get', 'approximate'], 2, 1.5],
          'circle-stroke-color': ['case', ['get', 'approximate'], ['get', 'colour'], '#ffffff'],
        },
      });
      const popup = new maplibregl.Popup({ closeButton: false, closeOnClick: false, offset: 10 });
      m.on('mouseenter', 'pins', (e) => {
        m.getCanvas().style.cursor = 'pointer';
        const f = e.features?.[0];
        if (f && f.geometry.type === 'Point') popup.setLngLat(f.geometry.coordinates as [number, number]).setText(String(f.properties?.title ?? '')).addTo(m);
      });
      m.on('mouseleave', 'pins', () => { m.getCanvas().style.cursor = ''; popup.remove(); });
      m.on('click', (e) => {
        if (pick.current) pick.current.onPick(e.lngLat.lat, e.lngLat.lng);
      });
      m.on('click', 'pins', (e) => {
        if (pick.current) return;
        const id = e.features?.[0]?.properties?.id;
        if (id != null) click.current?.(Number(id));
      });
      m.fire('pins-ready');
    });
    map.current = m;
    return () => { m.remove(); map.current = null; };
  }, []);

  useEffect(() => {
    const m = map.current;
    if (!m) return;
    const apply = () => {
      const source = m.getSource('pins') as GeoJSONSource | undefined;
      if (!source) return;
      source.setData({
        type: 'FeatureCollection',
        features: pins.map((p) => ({
          type: 'Feature', geometry: { type: 'Point', coordinates: [p.lng, p.lat] },
          properties: { id: p.id, title: p.approximate ? `${p.title} (approximate)` : p.title, colour: p.colour ?? '#D40924', approximate: !!p.approximate },
        })),
      });
      if (pins.length === 1) m.jumpTo({ center: [pins[0].lng, pins[0].lat], zoom: singleZoom });
      else if (pins.length > 1) {
        const b = new maplibregl.LngLatBounds();
        pins.forEach((p) => b.extend([p.lng, p.lat]));
        m.fitBounds(b, { padding: 40, maxZoom: 12, duration: 0 });
      } else if (pick.current?.picked) m.jumpTo({ center: [pick.current.picked.lng, pick.current.picked.lat], zoom: Math.max(m.getZoom(), singleZoom) });
      else m.fitBounds(ZAMBIA_BOUNDS, { padding: 20, duration: 0 });
    };
    if (m.getSource('pins')) apply();
    else m.once('pins-ready', apply);
  }, [pins, singleZoom]);

  // Position picking: one draggable marker at the picked point; crosshair cursor while picking.
  useEffect(() => {
    const m = map.current;
    if (!m) return;
    m.getCanvas().style.cursor = picking ? 'crosshair' : '';
    const at = picking?.picked;
    if (!picking || !at) {
      marker.current?.remove();
      marker.current = null;
      return;
    }
    if (!marker.current) {
      marker.current = new maplibregl.Marker({ color: '#1F5F8B', draggable: true }).setLngLat([at.lng, at.lat]).addTo(m);
      marker.current.on('dragend', () => {
        const p = marker.current?.getLngLat();
        if (p) pick.current?.onPick(p.lat, p.lng);
      });
    } else marker.current.setLngLat([at.lng, at.lat]);
  }, [picking, picking?.picked?.lat, picking?.picked?.lng]);

  // The map measures its box when created; re-measure when the box changes size.
  useEffect(() => {
    const el = box.current;
    if (!el) return;
    const ro = new ResizeObserver(() => map.current?.resize());
    ro.observe(el);
    return () => ro.disconnect();
  }, []);

  return <div ref={box} role="region" aria-label={label} style={{ width: '100%', height: '100%' }} />;
}

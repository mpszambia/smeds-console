import { Text } from '@mantine/core';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { useNavigate } from 'react-router-dom';
import { BarList, ChartPanel } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { LazyMap } from '@/components/LazyMap';
import { FigureTile } from '@/components/FigureTile';
import { Page, PageHeader } from '@/components/Page';
import { formatDate } from '@/lib/format';
import { typeLabel, usePins, useSummary, type LocationRow } from './api';
import { AppViews, LocationLink, useBase } from './shared';

const col = createColumnHelper<LocationRow>();
const n = (v: number | undefined) => (v === undefined ? '…' : v.toLocaleString('en-GB'));

/** Locations › Dashboard. Figures and bars open the list behind them. */
export function DashboardPage() {
  const base = useBase();
  const s = useSummary();
  const d = s.data;
  const navigate = useNavigate();
  const pins = usePins();
  const mapPins = useMemo(() => (pins.data ?? []).map((p) => ({
    id: p.id, lat: p.lat, lng: p.lng, approximate: p.approximate,
    title: `${p.name}${p.organization ? ` · ${p.organization}` : ''}`, colour: p.active ? '#D40924' : '#9FB3BD',
  })), [pins.data]);
  const notPlaced = d ? d.locations - d.mapped - d.approximate : 0;

  const columns = useMemo(() => [
    col.accessor('name', { header: 'Location', meta: { width: '28%' }, cell: (c) => <LocationLink id={c.row.original.id} name={c.getValue()} /> }),
    col.accessor((r) => typeLabel(r.type), { id: 'type', header: 'Type', meta: { width: '16%' } }),
    col.accessor((r) => r.organization ?? '–', { id: 'org', header: 'Organisation', meta: { width: '26%' } }),
    col.accessor((r) => r.district ?? r.town ?? '–', { id: 'district', header: 'District', meta: { width: '16%' } }),
    col.accessor('created', { header: 'Added', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);

  return (
    <Page>
      <PageHeader title="Locations" description="Offices, outlets, stores and depots of every organisation" beside={<AppViews />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(170px, 1fr))', gap: 12 }}>
        <FigureTile label="Locations" value={n(d?.locations)} note={d ? `${n(d.active)} active` : undefined} to={`${base}/list`} />
        <FigureTile label="With retail sales" value={n(d?.withSales)} note="have recorded at least one sale" />
        <FigureTile label="Position recorded" value={n(d?.mapped)} note={d && d.locations ? `${Math.round((d.mapped / d.locations) * 100)}% can be shown on the map` : undefined} />
        <FigureTile label="Districts covered" value={d ? n(d.byDistrict.filter((x) => x.key !== 'Not recorded').length) : '…'} />
      </div>

      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Locations by type">
          <BarList bars={d?.byType.map((t) => ({ label: typeLabel(t.key), count: t.count, to: `${base}/list?type=${t.key}` }))} max={8} />
        </ChartPanel>
        <ChartPanel title="Locations by district">
          <BarList bars={d?.byDistrict.map((t) => ({ label: t.key, count: t.count, to: t.key === 'Not recorded' ? undefined : `${base}/list?district=${encodeURIComponent(t.key)}` }))} max={8} otherNoun="districts" />
        </ChartPanel>
        <ChartPanel title="Busiest outlets (retail sales)">
          <BarList bars={d?.busiest.map((b) => ({ label: b.name, count: b.sales, to: `${base}/${b.id}/sales` }))} max={8} empty="No retail sales recorded." />
        </ChartPanel>
        <ChartPanel title="Map">
          <div style={{ position: 'relative', height: 200, borderRadius: 6, overflow: 'hidden', border: '1px solid #E3E7EA' }}>
            <LazyMap pins={mapPins} onPinClick={(id) => navigate(`${base}/${id}`)} label="Map of locations" />
            {d && (
              <div style={{ position: 'absolute', left: 8, bottom: 8, background: 'rgba(255,255,255,0.94)', border: '1px solid #DDE2E5',
                            borderRadius: 6, padding: '3px 8px', fontSize: 11.5, color: '#5B6770' }}>
                ● {d.mapped.toLocaleString('en-GB')} recorded · ○ {d.approximate.toLocaleString('en-GB')} approximate (district)
                {notPlaced > 0 ? ` · ${notPlaced.toLocaleString('en-GB')} not placed` : ''}
              </div>
            )}
          </div>
        </ChartPanel>
      </div>

      <DataTable label="Recently added" data={d?.recent ?? []} columns={columns} getRowId={(r) => String(r.id)} isActive={(r) => r.active}
                 loading={s.isLoading} footer="10 most recently added locations" />
    </Page>
  );
}

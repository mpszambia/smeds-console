import { Anchor, SegmentedControl, Text, TextInput } from '@mantine/core';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo, useState } from 'react';
import { Link, Route, Routes, useNavigate, useParams } from 'react-router-dom';
import { BarList, ChartPanel, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { LazyMap } from '@/components/LazyMap';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { formatDate, humanize } from '@/lib/format';
import {
  ActiveChip, AppLink, AppViews, fmtCount, fmtNumber, pager, query, subText, useBase, useGet, useLinks, useListState,
  type Count, type MonthCount, type Page as Paged,
} from '../common';

/** Assets (farmers' production assets by type). Addresses: (none) dashboard · list · <id> asset type and its views. */
export function AssetsApp() {
  return (
    <Routes>
      <Route index element={<Dashboard />} />
      <Route path="list" element={<List />} />
      <Route path=":id/*" element={<Record />} />
    </Routes>
  );
}

interface TypeRow {
  id: number; code?: string; name: string; description?: string; uom?: string; assets: number; farmers: number; units: number;
  yields: number; lastAdded?: string; active: boolean; created?: string;
}
interface Pin { id: number; title: string; type?: string; lat: number; lng: number }
interface Summary {
  types: number; assets: number; farmers: number; yields: number; mapped: number; byType: Count[]; byDistrict: Count[];
  addedByMonth: MonthCount[]; pins: Pin[];
}

const DESCRIPTION = "Beneficiaries' production assets — fields, livestock and equipment — by type";
const unit = (u?: string) => (!u || /^unknown$/i.test(u) ? '' : /^units?$/i.test(u) ? 'units' : humanize(u).toLowerCase().replace('weight kg', 'kg'));
const col = createColumnHelper<TypeRow>();

function Dashboard() {
  const base = useBase();
  const s = useGet<Summary>('/assets/summary');
  const d = s.data;
  const pins = useMemo(() => (d?.pins ?? []).map((p) => ({ id: p.id, lat: p.lat, lng: p.lng, title: `${p.type ?? 'Asset'}: ${p.title}` })), [d]);
  return (
    <Page>
      <PageHeader title="Assets" description={DESCRIPTION} beside={<AppViews name="Assets" />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Asset types" value={fmtCount(d?.types)} to={`${base}/list`} />
        <FigureTile label="Assets registered" value={fmtCount(d?.assets)} />
        <FigureTile label="Beneficiaries with assets" value={fmtCount(d?.farmers)} />
        <FigureTile label="Yields recorded" value={fmtCount(d?.yields)} />
        <FigureTile label="On the map" value={fmtCount(d?.mapped)} note="assets with a position" />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Assets by type">
          <BarList bars={d?.byType.map((t) => ({ label: t.label, count: t.count, to: t.key ? `${base}/${t.key}` : undefined }))} max={8} otherNoun="types" />
        </ChartPanel>
        <ChartPanel title="Assets by beneficiary's district">
          <BarList bars={d?.byDistrict.map((t) => ({ label: t.label, count: t.count }))} max={8} otherNoun="districts" />
        </ChartPanel>
        <ChartPanel title="Assets registered by month">
          <MonthBars months={12} empty="No assets registered in the last 12 months." points={d?.addedByMonth.map((m) => ({ month: m.month, value: m.count }))} />
        </ChartPanel>
      </div>
      <ChartPanel title={`Map${d ? ` · ${fmtCount(Math.min(d.mapped, 3000))} most recent assets with a position` : ''}`}>
        <div style={{ height: 320, borderRadius: 6, overflow: 'hidden', border: '1px solid #E3E7EA' }}>
          <LazyMap pins={pins} label="Map of beneficiaries' assets" />
        </div>
      </ChartPanel>
    </Page>
  );
}

function List() {
  const { values, search, page, selected, typed, setTyped, update } = useListState(['status']);
  const status = values.status || 'all';
  const navigate = useNavigate();
  const base = useBase();
  const list = useGet<Paged<TypeRow>>(`/assets?${query({ search, status: status === 'all' ? undefined : status, offset: page * 100, limit: 100 })}`);
  const columns = useMemo(() => [
    col.accessor('name', {
      header: 'Asset type', meta: { width: '34%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b>{c.getValue()}</b>{c.row.original.description && c.row.original.description !== c.getValue()
        ? <div title={c.row.original.description} style={subText}>{c.row.original.description}</div> : null}</div>,
    }),
    col.accessor('assets', { header: 'Assets', meta: { width: '11%', align: 'right' }, cell: (c) => fmtCount(c.getValue()) }),
    col.accessor('farmers', { header: 'Beneficiaries', meta: { width: '11%', align: 'right' }, cell: (c) => fmtCount(c.getValue()) }),
    col.accessor((r) => `${fmtNumber(r.units)} ${unit(r.uom)}`.trim(), { id: 'units', header: 'Units', meta: { width: '15%', align: 'right', mono: true, nowrap: true } }),
    col.accessor('yields', { header: 'Yields', meta: { width: '10%', align: 'right' }, cell: (c) => fmtCount(c.getValue()) }),
    col.accessor('lastAdded', { header: 'Last added', meta: { width: '13%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  const total = list.data?.total ?? 0;
  const pg = pager(total, page, 100, (p) => update({ page: p ? String(p) : null }));
  return (
    <Page>
      <PageHeader title="Assets" description={DESCRIPTION} beside={<AppViews name="Assets" />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Asset type" leftSection={<IconSearch size={15} />} w={220}
                   aria-label="Search asset types" rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
      </FilterBar>
      <DataTable label="Asset types" isActive={(r) => r.active} data={list.data?.rows ?? []} columns={columns} getRowId={(r) => String(r.id)}
                 loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined} onRowClick={(r) => navigate(`${base}/${r.id}`)}
                 emptyMessage="No asset types match." footer={list.isError ? `Could not load: ${(list.error as Error).message}` : pg.footer} footerRight={pg.footerRight} />
    </Page>
  );
}

interface TypeRecord { type: TypeRow; mapped: number }

function Record() {
  const base = useBase();
  const id = Number(useParams().id);
  const r = useGet<TypeRecord>(Number.isFinite(id) ? `/assets/${id}` : undefined);
  const t = r.data?.type;
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/list`} backLabel="Assets" title={t?.name ?? 'Loading…'} status={t && <ActiveChip active={t.active} />}
        facts={t && <>{t.code ? `${t.code} · ` : ''}measured in {unit(t.uom) || 'units'} · since {formatDate(t.created)}</>}
        figures={<>
          <Figure label="Assets" value={t ? fmtCount(t.assets) : '…'} />
          <Figure label="Beneficiaries" value={t ? fmtCount(t.farmers) : '…'} />
          <Figure label="Units" value={t ? `${fmtNumber(t.units)} ${unit(t.uom)}`.trim() : '…'} mono />
          <Figure label="Yields" value={t ? fmtCount(t.yields) : '…'} />
          <Figure label="On the map" value={r.data ? fmtCount(r.data.mapped) : '…'} />
        </>} />
      <RecordTabs base={`${base}/${id}`} tabs={[{ path: '', label: 'Assets' }, { path: 'map', label: 'Map' }, { path: 'yields', label: 'Yields' }, { path: 'details', label: 'Details' }]} />
      <Routes>
        <Route index element={<Assets id={id} uom={t?.uom} />} />
        <Route path="map" element={<AssetMap id={id} />} />
        <Route path="yields" element={<Yields id={id} />} />
        <Route path="details" element={t ? <DetailList items={[
          ['Asset type', t.name], ['Code', t.code || '–', true], ['Description', t.description || '–'], ['Unit', unit(t.uom) || '–'],
          ['Assets', fmtCount(t.assets)], ['Beneficiaries', fmtCount(t.farmers)], ['Units', fmtNumber(t.units), true], ['Yields recorded', fmtCount(t.yields)],
          ['Last asset added', formatDate(t.lastAdded)], ['Added', formatDate(t.created)], ['Status', t.active ? 'Active' : 'Inactive'],
        ]} /> : null} />
      </Routes>
    </Page>
  );
}

interface Asset { id: number; reference?: string; farmerId?: number; farmer?: string; district?: string; locationId?: number; location?: string; units?: number; mapped: boolean; active: boolean; added?: string }
const assetCol = createColumnHelper<Asset>();

function Assets({ id, uom }: { id: number; uom?: string }) {
  const [typed, setTyped] = useState('');
  const [page, setPage] = useState(0);
  const q = useGet<Paged<Asset>>(`/assets/${id}/assets?${query({ search: typed, offset: page * 100, limit: 100 })}`);
  const links = useLinks();
  const columns = useMemo(() => [
    assetCol.accessor((a) => a.reference || `Asset ${a.id}`, { id: 'ref', header: 'Asset', meta: { width: '18%' }, cell: (c) => <b>{c.getValue()}</b> }),
    assetCol.accessor((a) => a.farmer || '–', { id: 'farmer', header: 'Beneficiary', meta: { width: '24%' }, cell: (c) => <AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink> }),
    assetCol.accessor((a) => a.district ?? '–', { id: 'district', header: 'District', meta: { width: '15%' } }),
    assetCol.accessor((a) => a.location ?? '–', { id: 'loc', header: 'Location', meta: { width: '17%' }, cell: (c) => <AppLink base={links.locations} id={c.row.original.locationId}>{c.getValue()}</AppLink> }),
    assetCol.accessor((a) => `${fmtNumber(a.units)} ${unit(uom)}`.trim(), { id: 'units', header: 'Units', meta: { width: '10%', align: 'right', mono: true, nowrap: true } }),
    assetCol.accessor('mapped', { header: 'Mapped', meta: { width: '7%' }, cell: (c) => (c.getValue() ? 'Yes' : '–') }),
    assetCol.accessor('added', { header: 'Added', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [links.farmers, links.locations, uom]);
  const pg = pager(q.data?.total ?? 0, page, 100, setPage);
  return (
    <>
      <FilterBar>
        <TextInput value={typed} onChange={(e) => { setTyped(e.currentTarget.value); setPage(0); }} placeholder="Reference, beneficiary or NRC"
                   leftSection={<IconSearch size={15} />} w={260} aria-label="Search assets" />
      </FilterBar>
      <DataTable label="Assets" isActive={(r) => r.active} data={q.data?.rows ?? []} columns={columns} getRowId={(a) => String(a.id)} loading={q.isLoading}
                 footer={pg.footer} footerRight={pg.footerRight} emptyMessage="No assets of this type." />
    </>
  );
}

function AssetMap({ id }: { id: number }) {
  const q = useGet<Pin[]>(`/assets/${id}/map`);
  const pins = useMemo(() => (q.data ?? []).map((p) => ({ id: p.id, lat: p.lat, lng: p.lng, title: p.title || `Asset ${p.id}` })), [q.data]);
  return (
    <div style={{ flex: 1, minHeight: 360, borderRadius: 6, overflow: 'hidden', border: '1px solid #E3E7EA' }}>
      {q.data && q.data.length === 0
        ? <Text c="dimmed" p="md">No asset of this type has a position recorded.</Text>
        : <LazyMap pins={pins} label="Map of this asset type" />}
    </div>
  );
}

interface Yield { id: number; assetId?: number; reference?: string; farmerId?: number; farmer?: string; commodity?: string; units?: number; uom?: string; date?: string }
const yieldCol = createColumnHelper<Yield>();

function Yields({ id }: { id: number }) {
  const q = useGet<Yield[]>(`/assets/${id}/yields`);
  const links = useLinks();
  const columns = useMemo(() => [
    yieldCol.accessor('date', { header: 'Date', meta: { width: '13%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    yieldCol.accessor((y) => y.reference || (y.assetId ? `Asset ${y.assetId}` : '–'), { id: 'asset', header: 'Asset', meta: { width: '18%' } }),
    yieldCol.accessor((y) => y.farmer || '–', { id: 'farmer', header: 'Beneficiary', meta: { width: '27%' }, cell: (c) => <AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink> }),
    yieldCol.accessor((y) => y.commodity ?? '–', { id: 'commodity', header: 'Commodity', meta: { width: '22%' } }),
    yieldCol.accessor((y) => `${fmtNumber(y.units)} ${unit(y.uom)}`.trim(), { id: 'units', header: 'Yield', meta: { width: '16%', align: 'right', mono: true, nowrap: true } }),
  ], [links.farmers]);
  return <DataTable label="Yields" data={q.data ?? []} columns={columns} getRowId={(y) => String(y.id)} loading={q.isLoading}
                    footer={`${q.data?.length ?? 0} yields${(q.data?.length ?? 0) >= 1000 ? ' (latest 1,000)' : ''}`} emptyMessage="No yields recorded for assets of this type." />;
}

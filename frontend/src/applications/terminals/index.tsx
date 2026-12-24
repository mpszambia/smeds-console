import { Anchor, Button, Group, Paper, Select, SegmentedControl, Stack, Text, TextInput } from '@mantine/core';
import { IconX, IconSearch } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link, Route, Routes, useNavigate, useParams } from 'react-router-dom';
import { BarList, ChartPanel, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { LazyMap } from '@/components/LazyMap';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatDateTime, formatDateTimeSeconds, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import {
  ActiveChip, AppLink, AppViews, fmtCount, fmtNumber, pager, query, subText, useBase, useGet, useLinks, useListState, usePaged,
  type Count, type MonthCount, type Page as Paged,
} from '../common';
import { RegisterTerminalButton, SettingsEditor, TerminalActions } from './TerminalWrites';

/** Terminals (POS devices). Addresses: (none) dashboard · list · <id> terminal and its views. */
export function TerminalsApp() {
  return (
    <Routes>
      <Route index element={<Dashboard />} />
      <Route path="list" element={<List />} />
      <Route path=":id/*" element={<Record />} />
    </Routes>
  );
}

interface TerminalRow {
  id: number; code?: string; imei?: string; simNumber?: string; carrier?: string; appVersion?: string; ownerId?: number; owner?: string;
  locationId?: number; location?: string; locationOrganizationId?: number; locationOrganization?: string; lastSynchronized?: string;
  synchronize: boolean; latitude?: number; longitude?: number; sales: number; valueSold: number; lastSale?: string; purchases: number;
  valueBought: number; active: boolean; created?: string;
}
interface Summary {
  terminals: number; active: number; syncedWeek: number; syncedMonth: number; stale: number; never: number; mapped: number;
  byVersion: Count[]; byOrganization: Count[]; salesByMonth: MonthCount[]; pins: TerminalRow[];
}

const DESCRIPTION = 'POS devices at outlets, buying centres and depots: where they are, when they last synchronised, what they record';
const name = (t: TerminalRow) => t.code || t.imei || `Terminal ${t.id}`;

/** How recently a terminal synchronised, as a chip. */
function SyncChip({ at }: { at?: string }) {
  if (!at) return <StatusChip label="Never synchronised" tone="neutral" />;
  const days = (Date.now() - new Date(at).getTime()) / 86_400_000;
  if (days <= 7) return <StatusChip label="Synced this week" tone="good" />;
  if (days <= 30) return <StatusChip label="Synced this month" tone="neutral" />;
  return <StatusChip label="Not synced for 30+ days" tone="neutral" />;
}

const col = createColumnHelper<TerminalRow>();

function Dashboard() {
  const base = useBase();
  const navigate = useNavigate();
  const s = useGet<Summary>('/terminals/summary');
  const d = s.data;
  const pins = useMemo(() => (d?.pins ?? []).map((t) => ({ id: t.id, lat: t.latitude!, lng: t.longitude!, title: `${name(t)} · ${t.location ?? 'not deployed'}` })), [d]);
  return (
    <Page>
      <PageHeader title="Terminals" description={DESCRIPTION} beside={<AppViews name="Terminals" />} actions={<RegisterTerminalButton />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Terminals" value={fmtCount(d?.terminals)} note={d ? `${fmtCount(d.active)} active` : undefined} to={`${base}/list`} />
        <FigureTile label="Synced this week" value={fmtCount(d?.syncedWeek)} to={`${base}/list?sync=week`} />
        <FigureTile label="Synced this month" value={fmtCount(d?.syncedMonth)} to={`${base}/list?sync=month`} />
        <FigureTile label="Silent 30+ days" value={fmtCount(d?.stale)} to={`${base}/list?sync=stale`} />
        <FigureTile label="Never synced" value={fmtCount(d?.never)} to={`${base}/list?sync=never`} />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Terminals by organisation">
          <BarList bars={d?.byOrganization.map((t) => ({ label: t.label, count: t.count, to: t.key ? `${base}/list?owner=${t.key}` : undefined }))} max={8} otherNoun="organisations" />
        </ChartPanel>
        <ChartPanel title="Terminals by app version">
          <BarList bars={d?.byVersion.map((t) => ({ label: t.label, count: t.count, to: t.key ? `${base}/list?version=${encodeURIComponent(t.key)}` : undefined }))} max={8} otherNoun="versions" />
        </ChartPanel>
        <ChartPanel title="Sales recorded on terminals by month">
          <MonthBars months={12} empty="No sales on terminals in the last 12 months." points={d?.salesByMonth.map((m) => ({ month: m.month, value: m.count }))} />
        </ChartPanel>
      </div>
      <ChartPanel title={`Map${d ? ` · ${fmtCount(d.mapped)} terminals with a position` : ''}`}>
        <div style={{ height: 300, borderRadius: 6, overflow: 'hidden', border: '1px solid #E3E7EA' }}>
          <LazyMap pins={pins} onPinClick={(id) => navigate(`${base}/${id}`)} label="Map of terminals" />
        </div>
      </ChartPanel>
    </Page>
  );
}

const SYNC = [
  { value: 'week', label: 'Synced this week' }, { value: 'month', label: 'Synced this month' },
  { value: 'stale', label: 'Silent 30+ days' }, { value: 'never', label: 'Never synced' },
];

function List() {
  const { values, search, page, selected, typed, setTyped, update } = useListState(['owner', 'version', 'sync', 'status']);
  const status = values.status || 'all';
  const list = useGet<Paged<TerminalRow>>(`/terminals?${query({ search, owner: values.owner, version: values.version, sync: values.sync,
    status: status === 'all' ? undefined : status, offset: page * 100, limit: 100 })}`);
  const options = useGet<{ owners: { key: string; name: string }[]; versions: { key: string; name: string }[] }>('/terminals/options');
  const columns = useMemo(() => [
    col.accessor((t) => name(t), {
      id: 'name', header: 'Terminal · SIM', meta: { width: '22%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b>{c.getValue()}</b><div style={subText}>{c.row.original.simNumber || '–'}</div></div>,
    }),
    col.accessor((t) => t.location ?? '–', {
      id: 'loc', header: 'Deployed at', meta: { width: '30%' },
      cell: (c) => <div style={{ minWidth: 0 }}>{c.getValue()}<div style={subText}>{c.row.original.locationOrganization ?? c.row.original.owner ?? ''}</div></div>,
    }),
    col.accessor((t) => t.appVersion ?? '–', { id: 'version', header: 'App', meta: { width: '9%', mono: true } }),
    col.accessor('lastSynchronized', { header: 'Last sync', meta: { width: '16%', nowrap: true }, cell: (c) => formatDateTimeSeconds(c.getValue()) }),
    col.accessor('sales', { header: 'Sales', meta: { width: '9%', align: 'right' }, cell: (c) => fmtCount(c.getValue()) }),
    col.accessor('purchases', { header: 'Purchases', meta: { width: '11%', align: 'right' }, cell: (c) => fmtCount(c.getValue()) }),
  ], []);
  const narrow = useMemo(() => columns.filter((c) => !['version', 'purchases'].includes(c.id ?? '')), [columns]);
  const pg = pager(list.data?.total ?? 0, page, 100, (p) => update({ page: p ? String(p) : null }));
  return (
    <Page>
      <PageHeader title="Terminals" description={DESCRIPTION} beside={<AppViews name="Terminals" />} actions={<RegisterTerminalButton />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Code, IMEI, SIM or outlet" leftSection={<IconSearch size={15} />} w={210}
                   aria-label="Search terminals" rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any organisation" value={values.owner || null} clearable searchable w={200} aria-label="Organisation"
                data={(options.data?.owners ?? []).map((o) => ({ value: o.key, label: o.name }))} onChange={(v) => update({ owner: v, page: null })} />
        <Select placeholder="Any app version" value={values.version || null} clearable w={150} aria-label="App version"
                data={(options.data?.versions ?? []).map((o) => ({ value: o.key, label: o.name }))} onChange={(v) => update({ version: v, page: null })} />
        <Select placeholder="Any sync" value={values.sync || null} clearable w={170} aria-label="Synchronisation" data={SYNC} onChange={(v) => update({ sync: v, page: null })} />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="Terminals" isActive={(r) => r.active} data={list.data?.rows ?? []} columns={selected !== undefined ? narrow : columns} getRowId={(r) => String(r.id)}
                   loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined} onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage="No terminals match." footer={list.isError ? `Could not load: ${(list.error as Error).message}` : pg.footer} footerRight={pg.footerRight} />
        {selected !== undefined && <QuickView id={selected} onClose={() => update({ selected: null })} />}
      </div>
    </Page>
  );
}

interface TerminalRecord { terminal: TerminalRow; simSerial?: string; bluetoothAddress?: string; refreshRate?: number; downloadInterval?: number; farmers: number }

function QuickView({ id, onClose }: { id: number; onClose: () => void }) {
  const base = useBase();
  const r = useGet<TerminalRecord>(`/terminals/${id}`);
  const t = r.data?.terminal;
  return (
    <Paper withBorder p="md" w={300} style={{ flex: '0 0 300px', overflowY: 'auto' }} aria-label="Quick view">
      {r.isError && <Text c="red">{(r.error as Error).message}</Text>}
      {t && (
        <Stack gap="sm">
          <Group justify="space-between" align="flex-start" wrap="nowrap">
            <div><Text fw={700} fz={16}>{name(t)}</Text><Text fz={12} c="dimmed">{t.location ?? 'Not deployed'}</Text></div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <Group gap={6}><ActiveChip active={t.active} /><SyncChip at={t.lastSynchronized} /></Group>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            <Figure label="Sales" value={fmtCount(t.sales)} />
            <Figure label="Purchases" value={fmtCount(t.purchases)} />
          </div>
          <Text fz={13}><Text span c="dimmed">Last sync </Text>{formatDateTimeSeconds(t.lastSynchronized)}</Text>
          <Text fz={13}><Text span c="dimmed">App </Text>{t.appVersion ?? '–'} · <Text span c="dimmed">SIM </Text>{t.simNumber ?? '–'}</Text>
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}

function Record() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const r = useGet<TerminalRecord>(Number.isFinite(id) ? `/terminals/${id}` : undefined);
  const d = r.data;
  const t = d?.terminal;
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  const pins = t?.latitude !== undefined && t?.latitude !== null && t?.longitude !== undefined && t?.longitude !== null
    ? [{ id: t.id, lat: t.latitude, lng: t.longitude, title: name(t) }] : [];
  return (
    <Page>
      <RecordHeader backTo={`${base}/list`} backLabel="Terminals" title={t ? name(t) : 'Loading…'}
        status={t && <Group gap={6}><ActiveChip active={t.active} /><SyncChip at={t.lastSynchronized} /></Group>}
        facts={t && <>Deployed at <AppLink base={links.locations} id={t.locationId}>{t.location ?? '–'}</AppLink> ·{' '}
          <AppLink base={links.organizations} id={t.locationOrganizationId ?? t.ownerId}>{t.locationOrganization ?? t.owner ?? '–'}</AppLink></>}
        figures={<>
          <Figure label="Last sync" value={t ? formatDateTimeSeconds(t.lastSynchronized) : '…'} />
          <Figure label="Sales" value={t ? fmtCount(t.sales) : '…'} />
          <Figure label="Sold" value={t ? formatMoneyShort(t.valueSold) : '…'} mono />
          <Figure label="Produce bought" value={t ? formatMoneyShort(t.valueBought) : '…'} mono />
          <Figure label="Beneficiaries served" value={d ? fmtCount(d.farmers) : '…'} />
        </>}
        actions={t && <TerminalActions id={t.id} active={t.active} organizationId={t.locationOrganizationId} locationId={t.locationId} />} />
      <RecordTabs base={`${base}/${id}`} tabs={[{ path: '', label: 'Dashboard' }, { path: 'details', label: 'Details' }, { path: 'sales', label: 'Sales' }, { path: 'purchases', label: 'Produce bought' }, { path: 'settings', label: 'Settings' }]} />
      <Routes>
        <Route index element={<Commerce id={id} base={`${base}/${id}`} />} />
        <Route path="details" element={t && d ? (
          <div style={{ display: 'grid', gridTemplateColumns: 'minmax(0, 1fr) minmax(0, 1fr)', gap: 12, flex: 1, minHeight: 0 }}>
            <DetailList single items={[
              ['Terminal code', t.code || '–', true], ['IMEI', t.imei || '–', true], ['SIM number', t.simNumber || '–', true],
              ['SIM serial', d.simSerial || '–', true], ['Network', t.carrier || '–'], ['App version', t.appVersion || '–', true],
              ['Bluetooth address', d.bluetoothAddress || '–', true], ['Synchronisation', t.synchronize ? 'On' : 'Off'],
              ['Last synchronised', formatDateTimeSeconds(t.lastSynchronized)], ['Refresh rate', d.refreshRate ? `${d.refreshRate}` : '–'],
              ['Download interval', d.downloadInterval ? `${d.downloadInterval}` : '–'], ['Registered', formatDate(t.created)],
              ['Status', t.active ? 'Active' : 'Inactive'],
            ]} />
            <div style={{ minHeight: 260, borderRadius: 6, overflow: 'hidden', border: '1px solid #E3E7EA' }}>
              {pins.length ? <LazyMap pins={pins} label="Terminal position" /> : <Text c="dimmed" p="md">No position recorded for this terminal.</Text>}
            </div>
          </div>
        ) : null} />
        <Route path="sales" element={<Sales id={id} />} />
        <Route path="purchases" element={<Purchases id={id} />} />
        <Route path="settings" element={<SettingsEditor id={id} />} />
      </Routes>
    </Page>
  );
}

interface Sale { id: number; time?: string; receipt?: string; farmerId?: number; farmer?: string; locationId?: number; location?: string; total: number; saleType?: string; status?: string }
const saleCol = createColumnHelper<Sale>();

function Sales({ id }: { id: number }) {
  const { q, footer, footerRight } = usePaged<Sale>(`/terminals/${id}/sales`);
  const links = useLinks();
  const columns = useMemo(() => [
    saleCol.accessor('time', { header: 'Date', meta: { width: '13%', nowrap: true }, cell: (c) => <span title={formatDateTime(c.getValue())}>{formatDate(c.getValue())}</span> }),
    saleCol.accessor((s) => s.receipt || String(s.id), { id: 'receipt', header: 'Receipt', meta: { width: '14%', mono: true, nowrap: true } }),
    saleCol.accessor((s) => s.farmer || '–', { id: 'farmer', header: 'Beneficiary', meta: { width: '24%' }, cell: (c) => <AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink> }),
    saleCol.accessor((s) => s.location ?? '–', { id: 'loc', header: 'Outlet', meta: { width: '20%' } }),
    saleCol.accessor('total', { header: 'Total (K)', meta: { width: '13%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    saleCol.accessor((s) => humanize(s.status), { id: 'status', header: 'Status', meta: { width: '14%' } }),
  ], [links.farmers]);
  return <DataTable label="Sales on this terminal" data={q.data?.rows ?? []} columns={columns} getRowId={(s) => String(s.id)} loading={q.isLoading}
                    footer={footer} footerRight={footerRight} emptyMessage="No sales recorded on this terminal." />;
}

interface Purchase { id: number; time?: string; number?: string; farmerId?: number; farmer?: string; commodity?: string; quantity: number; uom?: string; value: number; status?: string }
const purchaseCol = createColumnHelper<Purchase>();

function Purchases({ id }: { id: number }) {
  const { q, footer, footerRight } = usePaged<Purchase>(`/terminals/${id}/purchases`);
  const links = useLinks();
  const columns = useMemo(() => [
    purchaseCol.accessor('time', { header: 'Date', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    purchaseCol.accessor((p) => p.number ?? '–', { id: 'number', header: 'Number', meta: { width: '15%', mono: true, nowrap: true } }),
    purchaseCol.accessor((p) => p.farmer || '–', { id: 'farmer', header: 'Beneficiary', meta: { width: '22%' }, cell: (c) => <AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink> }),
    purchaseCol.accessor((p) => p.commodity ?? '–', { id: 'commodity', header: 'Commodity', meta: { width: '16%' } }),
    purchaseCol.accessor((p) => `${fmtNumber(p.quantity)} ${p.uom ? humanize(p.uom).toLowerCase().replace('weight kg', 'kg') : ''}`.trim(), { id: 'qty', header: 'Quantity', meta: { width: '11%', align: 'right', mono: true, nowrap: true } }),
    purchaseCol.accessor('value', { header: 'Value (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    purchaseCol.accessor((p) => humanize(p.status), { id: 'status', header: 'Status', meta: { width: '13%' } }),
  ], [links.farmers]);
  return <DataTable label="Produce bought on this terminal" data={q.data?.rows ?? []} columns={columns} getRowId={(p) => String(p.id)} loading={q.isLoading}
                    footer={footer} footerRight={footerRight} emptyMessage="No produce bought on this terminal." />;
}



// ---------- commerce dashboard (Dec 2026) ----------

interface Amount { key?: string; label?: string; count: number; value: number; quantity?: number; uom?: string }
interface CommerceData {
  sales: number; sold: number; beneficiaries: number; averageSale: number; soldThisMonth: number; soldToday: number; lastSale?: string;
  purchases: number; bought: number; suppliers: number; lastPurchase?: string; creditsCollected: number; creditCollected: number;
  salesByKind: Amount[]; salesByScheme: Amount[]; topProducts: Amount[]; salesByMonth: Amount[];
  purchasesByCommodity: Amount[]; purchasesByMonth: Amount[];
}

/** " · 12 months to Dec 2018" when the latest activity is before this month, so old trading still shows. */
function monthsTo(last?: string) {
  if (!last) return '';
  const now = new Date();
  const y = Number(last.slice(0, 4)), m = Number(last.slice(5, 7));
  if (y === now.getFullYear() && m === now.getMonth() + 1) return '';
  return ` · 12 months to ${new Date(y, m - 1, 1).toLocaleDateString('en-GB', { month: 'short', year: 'numeric' })}`;
}

/** What the terminal has sold and bought: the commerce done at this point of sale. */
function Commerce({ id, base }: { id: number; base: string }) {
  const q = useGet<CommerceData>(`/terminals/${id}/dashboard`);
  const d = q.data;
  const grid = (min: number) => ({ flex: '0 0 auto', display: 'grid', gridTemplateColumns: `repeat(auto-fit, minmax(${min}px, 1fr))`, gap: 12 }) as const;
  if (q.isError) return <Text c="dimmed">Could not load the dashboard: {(q.error as Error).message}</Text>;
  return (
    <Stack gap={12} style={{ flex: '1 1 auto', minHeight: 0, overflowY: 'auto' }}>
      <div style={grid(150)}>
        <FigureTile label="Sold" value={d ? formatMoneyShort(d.sold) : '…'} note={d ? `${fmtCount(d.sales)} sales` : undefined} to={`${base}/sales`} mono />
        <FigureTile label="This month" value={d ? formatMoneyShort(d.soldThisMonth) : '…'} note={d ? `today ${formatMoneyShort(d.soldToday)}` : undefined} mono />
        <FigureTile label="Average sale" value={d ? formatMoneyShort(d.averageSale) : '…'} note={d ? `last ${formatDate(d.lastSale)}` : undefined} mono />
        <FigureTile label="Beneficiaries served" value={fmtCount(d?.beneficiaries)} note="bought at least once" />
        <FigureTile label="Produce bought" value={d ? formatMoneyShort(d.bought) : '…'} note={d ? `${fmtCount(d.purchases)} purchases · ${fmtCount(d.suppliers)} suppliers` : undefined} to={`${base}/purchases`} mono />
        <FigureTile label="Card credit collected" value={d ? formatMoneyShort(d.creditCollected) : '…'} note={d ? `${fmtCount(d.creditsCollected)} credits onto cards` : undefined} mono />
      </div>
      <div style={grid(280)}>
        <ChartPanel title={`Sales by month (value)${monthsTo(d?.lastSale)}`}>
          <MonthBars months={12} end={d?.lastSale} format={formatMoneyShort} empty="No dated sales in the last 12 months."
                     points={d?.salesByMonth.map((m) => ({ month: m.key ?? '', value: m.value }))} />
        </ChartPanel>
        <ChartPanel title="Produce bought by commodity (value)">
          <BarList bars={d?.purchasesByCommodity.map((k) => ({ label: `${k.label ?? 'Commodity'} · ${fmtNumber(k.quantity)}${k.uom ? ` ${k.uom.toLowerCase()}` : ''}`, count: k.value }))}
                   max={8} format={formatMoneyShort} empty={q.isLoading ? 'Loading…' : 'No produce bought.'} />
        </ChartPanel>
        <ChartPanel title="Top products sold (value)">
          <BarList bars={d?.topProducts.map((k) => ({ label: `${k.label ?? 'Product'} · ${fmtNumber(k.quantity)}`, count: k.value }))}
                   max={10} format={formatMoneyShort} empty={q.isLoading ? 'Loading…' : 'No items recorded on the sales.'} />
        </ChartPanel>
        <ChartPanel title="Sales by scheme (value)">
          <BarList bars={d?.salesByScheme.map((k) => ({ label: `${k.label ?? 'No scheme'} · ${fmtCount(k.count)}`, count: k.value }))}
                   max={8} format={formatMoneyShort} empty={q.isLoading ? 'Loading…' : 'No sales recorded.'} />
        </ChartPanel>
        <ChartPanel title={`Produce bought by month (value)${monthsTo(d?.lastPurchase)}`}>
          <MonthBars months={12} end={d?.lastPurchase} format={formatMoneyShort} empty="No produce bought in the last 12 months."
                     points={d?.purchasesByMonth.map((m) => ({ month: m.key ?? '', value: m.value }))} />
        </ChartPanel>
      </div>
    </Stack>
  );
}

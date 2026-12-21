import { Anchor, Select, SegmentedControl, Text, TextInput } from '@mantine/core';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link, Route, Routes, useNavigate, useParams } from 'react-router-dom';
import { BarList, ChartPanel, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatDateTime } from '@/lib/format';
import {
  ActiveChip, AppLink, AppViews, fmtCount, pager, query, subText, useBase, useGet, useLinks, useListState,
  type Count, type MonthCount, type Page as Paged,
} from '../common';

/** Mobiles (farmers' mobile numbers and SMS). Addresses: (none) dashboard · list · <id> number and its views. */
export function MobilesApp() {
  return (
    <Routes>
      <Route index element={<Dashboard />} />
      <Route path="list" element={<List />} />
      <Route path=":id/*" element={<Record />} />
    </Routes>
  );
}

interface NumberRow { id: number; number?: string; network: string; farmerId?: number; farmer?: string; nrc?: string; district?: string; primary: boolean; active: boolean; added?: string }
interface Summary {
  numbers: number; farmersWithNumber: number; farmers: number; primary: number; sms: number; smsDelivered: number;
  byNetwork: Count[]; addedByMonth: MonthCount[]; smsByMonth: MonthCount[]; duplicated: Count[];
}

const DESCRIPTION = "Beneficiaries' mobile numbers, their networks and the SMS messages sent to them";
const pct = (a: number, b: number) => (b ? `${Math.round((a / b) * 100)}%` : '–');
const col = createColumnHelper<NumberRow>();

function Dashboard() {
  const base = useBase();
  const s = useGet<Summary>('/mobiles/summary');
  const d = s.data;
  return (
    <Page>
      <PageHeader title="Mobiles" description={DESCRIPTION} beside={<AppViews name="Mobiles" />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Mobile numbers" value={fmtCount(d?.numbers)} note={d ? `${fmtCount(d.primary)} primary` : undefined} to={`${base}/list`} />
        <FigureTile label="Beneficiaries reachable" value={fmtCount(d?.farmersWithNumber)} note={d ? `${pct(d.farmersWithNumber, d.farmers)} of ${fmtCount(d.farmers)} beneficiaries` : undefined} />
        <FigureTile label="SMS sent" value={fmtCount(d?.sms)} />
        <FigureTile label="SMS delivered" value={fmtCount(d?.smsDelivered)} note={d ? `${pct(d.smsDelivered, d.sms)} of those sent` : undefined} />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Numbers by network">
          <BarList bars={d?.byNetwork.map((t) => ({ label: t.label, count: t.count, to: t.key ? `${base}/list?network=${t.key}` : undefined }))} max={6} />
        </ChartPanel>
        <ChartPanel title="SMS sent by month">
          <MonthBars months={12} empty="No SMS sent in the last 12 months." points={d?.smsByMonth.map((m) => ({ month: m.month, value: m.count }))} />
        </ChartPanel>
        <ChartPanel title="Numbers added by month">
          <MonthBars months={12} empty="No numbers added in the last 12 months." points={d?.addedByMonth.map((m) => ({ month: m.month, value: m.count }))} />
        </ChartPanel>
        <ChartPanel title="Numbers shared by several beneficiaries">
          <BarList bars={d?.duplicated.map((t) => ({ label: t.label, count: t.count, to: `${base}/list?q=${encodeURIComponent(t.label)}` }))} max={8}
                   empty="Every number belongs to one beneficiary." />
        </ChartPanel>
      </div>
    </Page>
  );
}

const NETWORKS = ['Airtel', 'MTN', 'Zamtel', 'Other'];

function List() {
  const { values, search, page, typed, setTyped, update } = useListState(['network', 'primary', 'status']);
  const status = values.status || 'all';
  const navigate = useNavigate();
  const base = useBase();
  const links = useLinks();
  const list = useGet<Paged<NumberRow>>(`/mobiles?${query({ search, network: values.network, primary: values.primary,
    status: status === 'all' ? undefined : status, offset: page * 100, limit: 100 })}`);
  const columns = useMemo(() => [
    col.accessor((r) => r.number ?? '–', { id: 'number', header: 'Number', meta: { width: '17%', mono: true, nowrap: true }, cell: (c) => <b>{c.getValue()}</b> }),
    col.accessor('network', { header: 'Network', meta: { width: '11%' } }),
    col.accessor((r) => r.farmer || '–', {
      id: 'farmer', header: 'Beneficiary · NRC', meta: { width: '32%' },
      cell: (c) => <div style={{ minWidth: 0 }} onClick={(e) => e.stopPropagation()}><AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink>
        <div style={subText}>{c.row.original.nrc || ''}</div></div>,
    }),
    col.accessor((r) => r.district ?? '–', { id: 'district', header: 'District', meta: { width: '16%' } }),
    col.accessor('primary', { header: 'Primary', meta: { width: '9%' }, cell: (c) => (c.getValue() ? 'Yes' : '–') }),
    col.accessor('added', { header: 'Added', meta: { width: '13%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [links.farmers]);
  const pg = pager(list.data?.total ?? 0, page, 100, (p) => update({ page: p ? String(p) : null }));
  return (
    <Page>
      <PageHeader title="Mobiles" description={DESCRIPTION} beside={<AppViews name="Mobiles" />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Number, beneficiary or NRC" leftSection={<IconSearch size={15} />} w={220}
                   aria-label="Search numbers" rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any network" value={values.network || null} clearable w={150} aria-label="Network" data={NETWORKS}
                onChange={(v) => update({ network: v, page: null })} />
        <Select placeholder="Primary or not" value={values.primary || null} clearable w={160} aria-label="Primary number"
                data={[{ value: 'yes', label: 'Primary numbers' }, { value: 'no', label: 'Other numbers' }]} onChange={(v) => update({ primary: v, page: null })} />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
      </FilterBar>
      <DataTable label="Mobile numbers" isActive={(r) => r.active} data={list.data?.rows ?? []} columns={columns} getRowId={(r) => String(r.id)}
                 loading={list.isLoading} onRowClick={(r) => navigate(`${base}/${r.id}`)}
                 emptyMessage="No numbers match." footer={list.isError ? `Could not load: ${(list.error as Error).message}` : pg.footer} footerRight={pg.footerRight} />
    </Page>
  );
}

interface NumberRecord { number: NumberRow; farmerNumbers: NumberRow[]; sameNumber: NumberRow[] }

function Record() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const r = useGet<NumberRecord>(Number.isFinite(id) ? `/mobiles/${id}` : undefined);
  const d = r.data;
  const n = d?.number;
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  const others = [...(d?.farmerNumbers ?? []).map((x) => ({ ...x, why: 'Another number of this beneficiary' })),
                  ...(d?.sameNumber ?? []).map((x) => ({ ...x, why: 'Same number, another beneficiary' }))];
  return (
    <Page>
      <RecordHeader backTo={`${base}/list`} backLabel="Mobiles" title={n?.number ?? 'Loading…'}
        status={n && <><ActiveChip active={n.active} />{n.primary && <StatusChip label="Primary" tone="neutral" />}{(d?.sameNumber.length ?? 0) > 0 && <StatusChip label="Shared number" tone="neutral" />}</>}
        facts={n && <>{n.network} · <AppLink base={links.farmers} id={n.farmerId}>{n.farmer || 'No beneficiary'}</AppLink>{n.district ? ` · ${n.district}` : ''}</>}
        figures={<>
          <Figure label="Network" value={n?.network ?? '…'} />
          <Figure label="Beneficiary's numbers" value={d ? String(d.farmerNumbers.length + 1) : '…'} />
          <Figure label="Other beneficiaries on it" value={d ? String(d.sameNumber.length) : '…'} />
          <Figure label="Added" value={n ? formatDate(n.added) : '…'} />
        </>} />
      <RecordTabs base={`${base}/${id}`} tabs={[{ path: '', label: 'Messages' }, { path: 'related', label: 'Related numbers' }, { path: 'details', label: 'Details' }]} />
      <Routes>
        <Route index element={<Messages id={id} />} />
        <Route path="related" element={<Related rows={others} />} />
        <Route path="details" element={n ? <DetailList items={[
          ['Number', n.number ?? '–', true], ['Network', n.network], ['Beneficiary', n.farmer || '–'], ['NRC', n.nrc || '–', true],
          ['District', n.district ?? '–'], ['Primary number', n.primary ? 'Yes' : 'No'], ['Added', formatDate(n.added)], ['Status', n.active ? 'Active' : 'Inactive'],
        ]} /> : null} />
      </Routes>
    </Page>
  );
}

interface Message { id: number; destination?: string; body?: string; source?: string; delivered: boolean; requested?: string; deliveredAt?: string; attempts: number }
const msgCol = createColumnHelper<Message>();

function Messages({ id }: { id: number }) {
  const q = useGet<Message[]>(`/mobiles/${id}/messages`);
  const columns = useMemo(() => [
    msgCol.accessor('requested', { header: 'Sent', meta: { width: '15%', nowrap: true }, cell: (c) => formatDateTime(c.getValue()) }),
    msgCol.accessor((m) => m.body ?? '', { id: 'body', header: 'Message', meta: { width: '55%' } }),
    msgCol.accessor((m) => m.source ?? '–', { id: 'source', header: 'From', meta: { width: '12%' } }),
    msgCol.accessor('delivered', { header: 'Delivered', meta: { width: '16%' }, cell: (c) => (c.getValue() ? formatDate(c.row.original.deliveredAt) || 'Yes' : `No (${c.row.original.attempts} tries)`) }),
  ], []);
  return <DataTable label="SMS messages" data={q.data ?? []} columns={columns} getRowId={(m) => String(m.id)} loading={q.isLoading}
                    footer={`${q.data?.length ?? 0} messages${(q.data?.length ?? 0) >= 500 ? ' (latest 500)' : ''} · to this beneficiary or this number`}
                    emptyMessage="No SMS messages sent to this beneficiary or number." />;
}

type Related = NumberRow & { why: string };
const relCol = createColumnHelper<Related>();

function Related({ rows }: { rows: Related[] }) {
  const base = useBase();
  const links = useLinks();
  const columns = useMemo(() => [
    relCol.accessor((r) => r.number ?? '–', { id: 'number', header: 'Number', meta: { width: '18%', mono: true }, cell: (c) => <AppLink base={base} id={c.row.original.id} strong>{c.getValue()}</AppLink> }),
    relCol.accessor('why', { header: 'Relation', meta: { width: '26%' } }),
    relCol.accessor((r) => r.farmer || '–', { id: 'farmer', header: 'Beneficiary', meta: { width: '28%' }, cell: (c) => <AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink> }),
    relCol.accessor('primary', { header: 'Primary', meta: { width: '10%' }, cell: (c) => (c.getValue() ? 'Yes' : '–') }),
    relCol.accessor('added', { header: 'Added', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [base, links.farmers]);
  return <DataTable label="Related numbers" isActive={(r) => r.active} data={rows} columns={columns} getRowId={(r) => `${r.why}-${r.id}`}
                    footer={`${rows.length} related numbers`} emptyMessage="This beneficiary has no other number, and no other beneficiary uses this one." />;
}

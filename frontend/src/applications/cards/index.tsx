import { Select, SegmentedControl, Text, TextInput } from '@mantine/core';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Route, Routes, useNavigate } from 'react-router-dom';
import { BarList, ChartPanel } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { formatDate } from '@/lib/format';
import {
  AppLink, AppViews, fmtCount, pager, query, subText, useBase, useGet, useLinks, useListState,
  type Count, type Page as Paged,
} from '../common';

/**
 * Cards (read-only): farmer cards issued at the POS, physical or held online. Addresses: (none) dashboard · list.
 * A card's details are on its farmer's record (Farmers › Cards), where each row opens.
 */
export function CardsApp() {
  return (
    <Routes>
      <Route index element={<Dashboard />} />
      <Route path="list" element={<List />} />
    </Routes>
  );
}

interface CardRow {
  id: number; number?: string; storage?: string; issued: boolean; active: boolean; farmerId: number; holder?: string; nrc?: string;
  district?: string; created?: string;
}
interface Summary {
  cards: number; online: number; physical: number; issued: number; active: number; holders: number;
  byStorage: Count[]; byDistrict: Count[]; byYear: Count[];
}

const DESCRIPTION = 'Beneficiary cards issued at the POS: physical cards and cards held online';
const STORAGE: Record<string, string> = { ONLINE: 'Online', CARD: 'Physical card' };
const storageLabel = (s?: string) => (s ? STORAGE[s.toUpperCase()] ?? s : '–');
const col = createColumnHelper<CardRow>();

function Dashboard() {
  const base = useBase();
  const s = useGet<Summary>('/cards/summary');
  const d = s.data;
  return (
    <Page>
      <PageHeader title="Cards" description={DESCRIPTION} beside={<AppViews name="Cards" />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Cards" value={fmtCount(d?.cards)} note={d ? `${fmtCount(d.holders)} beneficiaries` : undefined} to={`${base}/list`} />
        <FigureTile label="Online" value={fmtCount(d?.online)} to={`${base}/list?storage=ONLINE`} />
        <FigureTile label="Physical cards" value={fmtCount(d?.physical)} to={`${base}/list?storage=CARD`} />
        <FigureTile label="Issued" value={fmtCount(d?.issued)} to={`${base}/list?status=issued`} />
        <FigureTile label="Active" value={fmtCount(d?.active)} to={`${base}/list?status=active`} />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Cards by storage">
          <BarList bars={d?.byStorage.map((t) => ({ label: storageLabel(t.label), count: t.count, to: `${base}/list?storage=${t.key}` }))} max={4} />
        </ChartPanel>
        <ChartPanel title="Cards by district">
          <BarList bars={d?.byDistrict.map((t) => ({ label: t.label, count: t.count }))} max={8} otherNoun="districts" empty="No districts recorded on cards." />
        </ChartPanel>
        <ChartPanel title="Cards registered by year">
          <BarList bars={d?.byYear.map((t) => ({ label: t.label, count: t.count }))} max={8} otherNoun="years" />
        </ChartPanel>
      </div>
    </Page>
  );
}

function List() {
  const { values, search, page, typed, setTyped, update } = useListState(['storage', 'status']);
  const status = values.status || 'all';
  const navigate = useNavigate();
  const links = useLinks();
  const list = useGet<Paged<CardRow>>(`/cards?${query({ search, storage: values.storage, status: status === 'all' ? undefined : status,
    offset: page * 100, limit: 100 })}`);
  const columns = useMemo(() => [
    col.accessor((r) => r.number ?? '–', { id: 'number', header: 'Card number', meta: { width: '18%', mono: true, nowrap: true }, cell: (c) => <b>{c.getValue()}</b> }),
    col.accessor((r) => storageLabel(r.storage), { id: 'storage', header: 'Storage', meta: { width: '12%' } }),
    col.accessor((r) => r.holder || '–', {
      id: 'holder', header: 'Holder · NRC', meta: { width: '30%' },
      cell: (c) => <div style={{ minWidth: 0 }} onClick={(e) => e.stopPropagation()}><AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink>
        <div style={subText}>{c.row.original.nrc || ''}</div></div>,
    }),
    col.accessor((r) => r.district ?? '–', { id: 'district', header: 'District', meta: { width: '15%' } }),
    col.accessor('issued', { header: 'Issued', meta: { width: '9%' }, cell: (c) => (c.getValue() ? 'Yes' : '–') }),
    col.accessor('created', { header: 'Registered', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [links.farmers]);
  const pg = pager(list.data?.total ?? 0, page, 100, (p) => update({ page: p ? String(p) : null }));
  return (
    <Page>
      <PageHeader title="Cards" description={DESCRIPTION} beside={<AppViews name="Cards" />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Card number, holder or NRC" leftSection={<IconSearch size={15} />} w={240}
                   aria-label="Search cards" rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any storage" value={values.storage || null} clearable w={160} aria-label="Storage"
                data={[{ value: 'ONLINE', label: 'Online' }, { value: 'CARD', label: 'Physical card' }]} onChange={(v) => update({ storage: v, page: null })} />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' },
                            { label: 'Issued', value: 'issued' }, { label: 'Not issued', value: 'not-issued' }]} />
      </FilterBar>
      <DataTable label="Cards" isActive={(r) => r.active} data={list.data?.rows ?? []} columns={columns} getRowId={(r) => String(r.id)}
                 loading={list.isLoading} onRowClick={(r) => links.farmers && navigate(`${links.farmers}/${r.farmerId}/cards`)}
                 emptyMessage="No cards match." footer={list.isError ? `Could not load: ${(list.error as Error).message}` : pg.footer} footerRight={pg.footerRight} />
    </Page>
  );
}

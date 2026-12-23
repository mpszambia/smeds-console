import { Anchor, Select, Text, TextInput } from '@mantine/core';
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
import { formatDate, formatDateTime, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { useSchemeScope } from '@/shell/schemeScope';
import { AppLink, AppViews, fmtCount, fmtNumber, pager, query, subText, useBase, useGet, useLinks, useListState, type Page as Paged } from '../common';

/** Transactions (Input Supply): retail sales at outlets. Addresses: (none) dashboard · list · <id> sale and its line items. */
export function TransactionsApp() {
  return (
    <Routes>
      <Route index element={<Dashboard />} />
      <Route path="list" element={<List />} />
      <Route path=":id/*" element={<Record />} />
    </Routes>
  );
}

const SALE_TYPE: Record<string, string> = { CASH: 'Cash', E_MONEY: 'Card (e-money)', SCHEME: 'Scheme', CREDIT: 'Credit', CONTRACT: 'Contract', UNKNOWN: 'Unknown' };
const saleType = (k?: string) => (k ? SALE_TYPE[k] ?? humanize(k) : '–');
const DESCRIPTION = 'Sales at SME Retailer outlets — cash, card, scheme and credit — with what was sold';

interface Row {
  id: number; time?: string; receipt?: string; saleType?: string; eMoneyType?: string; status?: string; total: number; locationId?: number;
  location?: string; organizationId?: number; organization?: string; farmerId?: number; farmer?: string; schemeId?: number; scheme?: string;
  terminal?: string; paymentVoucherId?: number; items: number;
}
interface Stage { key?: string; count: number; value: number }
interface Summary {
  transactions: number; value: number; farmers: number; outlets: number; valueThisYear: number; lastSale?: string; byType: Stage[];
  byStatus: Stage[]; byOutletOrganization: Stage[]; byMonth: { month: string; value: number }[]; options: { saleType: string[]; status: string[] };
}

/** In Scheme Operations, the current scheme's sales only (Dec 2026). */
function useSchemeFilter() {
  const scope = useSchemeScope();
  return scope.scoped ? scope.schemeId : undefined;
}

function Dashboard() {
  const base = useBase();
  const scheme = useSchemeFilter();
  const s = useGet<Summary>(`/transactions/summary${scheme ? `?scheme=${scheme}` : ''}`);
  const d = s.data;
  return (
    <Page>
      <PageHeader title="Transactions" description={DESCRIPTION} beside={<AppViews name="Transactions" />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Sales" value={fmtCount(d?.transactions)} note={d ? `last ${formatDate(d.lastSale)}` : undefined} to={`${base}/list`} />
        <FigureTile label="Value" value={d ? formatMoneyShort(d.value) : '…'} mono />
        <FigureTile label="This year" value={d ? formatMoneyShort(d.valueThisYear) : '…'} mono />
        <FigureTile label="Beneficiaries" value={fmtCount(d?.farmers)} note="bought at least once" />
        <FigureTile label="Outlets" value={fmtCount(d?.outlets)} note="with sales" />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Sales by kind (value)">
          <BarList bars={d?.byType.map((t) => ({ label: `${saleType(t.key)} · ${fmtCount(t.count)}`, count: t.value, to: `${base}/list?saleType=${t.key}` }))}
                   max={6} format={formatMoneyShort} empty="No sales recorded." />
        </ChartPanel>
        <ChartPanel title="Sales by retailer (value)">
          <BarList bars={d?.byOutletOrganization.map((t) => {
            const [id, name] = (t.key ?? '|Unknown outlet').split('|');
            return { label: name, count: t.value, to: id ? `${base}/list?organization=${id}` : undefined };
          })} max={8} otherNoun="retailers" format={formatMoneyShort} empty="No sales recorded." />
        </ChartPanel>
        <ChartPanel title="Sales by status">
          <BarList bars={d?.byStatus.map((t) => ({ label: humanize(t.key), count: t.count, to: `${base}/list?status=${t.key}` }))} max={8} empty="No sales recorded." />
        </ChartPanel>
        <ChartPanel title="Sales by month (value)">
          <MonthBars months={12} format={formatMoneyShort} empty="No dated sales in the last 12 months." points={d?.byMonth.map((m) => ({ month: m.month, value: m.value }))} />
        </ChartPanel>
      </div>
    </Page>
  );
}

const col = createColumnHelper<Row>();

function List() {
  const { values, search, page, typed, setTyped, update } = useListState(['saleType', 'status', 'organization']);
  const navigate = useNavigate();
  const base = useBase();
  const links = useLinks();
  const scheme = useSchemeFilter();
  const summary = useGet<Summary>(`/transactions/summary${scheme ? `?scheme=${scheme}` : ''}`);
  const list = useGet<Paged<Row>>(`/transactions?${query({ search, ...values, scheme: scheme ? String(scheme) : undefined, offset: page * 100, limit: 100 })}`);
  const columns = useMemo(() => [
    col.accessor('time', { header: 'Date', meta: { width: '11%', nowrap: true }, cell: (c) => <span title={formatDateTime(c.getValue())}>{formatDate(c.getValue())}</span> }),
    col.accessor((r) => r.receipt || String(r.id), {
      id: 'receipt', header: 'Receipt · kind', meta: { width: '16%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b style={{ fontVariantNumeric: 'tabular-nums', whiteSpace: 'nowrap' }}>{c.getValue()}</b><div style={subText}>{saleType(c.row.original.saleType)}</div></div>,
    }),
    col.accessor((r) => r.farmer || '–', { id: 'farmer', header: 'Beneficiary', meta: { width: '19%' },
      cell: (c) => <span onClick={(e) => e.stopPropagation()}><AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink></span> }),
    col.accessor((r) => r.location ?? '–', {
      id: 'outlet', header: 'Outlet · retailer', meta: { width: '26%' },
      cell: (c) => <div style={{ minWidth: 0 }}><div style={subText}>{c.getValue()}</div><div style={subText}>{c.row.original.organization ?? ''}</div></div>,
    }),
    col.accessor('items', { header: 'Items', meta: { width: '7%', align: 'right' } }),
    col.accessor('total', { header: 'Total (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    col.accessor((r) => humanize(r.status), { id: 'status', header: 'Status', meta: { width: '10%' } }),
  ], [links.farmers]);
  const pg = pager(list.data?.total ?? 0, page, 100, (p) => update({ page: p ? String(p) : null }));
  const opts = summary.data?.options;
  const orgs = (summary.data?.byOutletOrganization ?? []).filter((t) => t.key).map((t) => { const [id, name] = t.key!.split('|'); return { value: id, label: name }; });
  return (
    <Page>
      <PageHeader title="Transactions" description={DESCRIPTION} beside={<AppViews name="Transactions" />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Receipt, beneficiary or outlet" leftSection={<IconSearch size={15} />} w={220}
                   aria-label="Search sales" rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any kind" value={values.saleType || null} clearable w={160} aria-label="Kind of sale"
                data={(opts?.saleType ?? []).map((k) => ({ value: k, label: saleType(k) }))} onChange={(v) => update({ saleType: v, page: null })} />
        <Select placeholder="Any status" value={values.status || null} clearable w={160} aria-label="Status"
                data={(opts?.status ?? []).map((k) => ({ value: k, label: humanize(k) }))} onChange={(v) => update({ status: v, page: null })} />
        <Select placeholder="Any retailer" value={values.organization || null} clearable searchable w={200} aria-label="Retailer" data={orgs}
                onChange={(v) => update({ organization: v, page: null })} />
      </FilterBar>
      <DataTable label="Sales" data={list.data?.rows ?? []} columns={columns} getRowId={(r) => String(r.id)} loading={list.isLoading}
                 onRowClick={(r) => navigate(`${base}/${r.id}`)} emptyMessage="No sales match."
                 footer={list.isError ? `Could not load: ${(list.error as Error).message}` : pg.footer} footerRight={pg.footerRight} />
    </Page>
  );
}

interface Item { id: number; productType?: string; productId?: number; product?: string; supplier?: string; quantity?: number; price?: number; value?: number; status?: string; contractId?: number; contractNumber?: string }
const itemCol = createColumnHelper<Item>();

function Record() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const r = useGet<{ transaction: Row; items: Item[]; voucherCode?: string }>(Number.isFinite(id) ? `/transactions/${id}` : undefined);
  const t = r.data?.transaction;
  const columns = useMemo(() => [
    itemCol.accessor((i) => i.product ?? `${humanize(i.productType)} ${i.productId ?? ''}`, {
      id: 'product', header: 'Product · supplier', meta: { width: '36%' },
      cell: (c) => <div style={{ minWidth: 0 }}><AppLink base={c.row.original.productType === 'INPUT' ? links.inputs : undefined} id={c.row.original.productId} strong>{c.getValue()}</AppLink>
        <div style={subText}>{c.row.original.supplier ?? humanize(c.row.original.productType)}</div></div>,
    }),
    itemCol.accessor('quantity', { header: 'Quantity', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => fmtNumber(c.getValue()) }),
    itemCol.accessor('price', { header: 'Price (K)', meta: { width: '12%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    itemCol.accessor('value', { header: 'Value (K)', meta: { width: '12%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    itemCol.accessor((i) => i.contractNumber ?? '–', { id: 'contract', header: 'Contract', meta: { width: '15%', mono: true, nowrap: true },
      cell: (c) => <AppLink base={links.contracts} id={c.row.original.contractId}>{c.getValue()}</AppLink> }),
    itemCol.accessor((i) => humanize(i.status), { id: 'status', header: 'Status', meta: { width: '12%' } }),
  ], [links.inputs, links.contracts]);
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/list`} backLabel="Transactions" title={t ? `Sale ${t.receipt || t.id}` : 'Loading…'}
        status={t && <StatusChip label={humanize(t.status)} tone={/COMPLETE|PAID|PROCESSED/.test(t.status ?? '') ? 'good' : 'neutral'} />}
        facts={t && <>{saleType(t.saleType)} · <AppLink base={links.locations} id={t.locationId}>{t.location ?? '–'}</AppLink> ({t.organization ?? '–'}) · {formatDateTime(t.time)}</>}
        figures={<>
          <Figure label="Total" value={t ? formatMoney(t.total) : '…'} mono />
          <Figure label="Items" value={t ? String(t.items) : '…'} />
          <Figure label="Beneficiary" value={t ? t.farmer || '–' : '…'} />
          <Figure label="Payment voucher" value={r.data ? r.data.voucherCode ?? '–' : '…'} mono />
        </>} />
      <RecordTabs base={`${base}/${id}`} tabs={[{ path: '', label: 'Items' }, { path: 'details', label: 'Details' }]} />
      <Routes>
        <Route index element={<DataTable label="Items sold" data={r.data?.items ?? []} columns={columns} getRowId={(i) => String(i.id)} loading={r.isLoading}
                                          footer={`${r.data?.items.length ?? 0} items`} emptyMessage="This sale has no line items." />} />
        <Route path="details" element={t ? <DetailList items={[
          ['Sale', String(t.id), true], ['Receipt', t.receipt || '–', true], ['Kind', saleType(t.saleType)], ['E-money type', humanize(t.eMoneyType)],
          ['Date', formatDateTime(t.time)], ['Outlet', t.location ?? '–'], ['Retailer', t.organization ?? '–'],
          ['Beneficiary', t.farmer ? <AppLink base={links.farmers} id={t.farmerId}>{t.farmer}</AppLink> : '–'],
          ['Scheme', t.scheme ? <AppLink base={links.schemes} id={t.schemeId}>{t.scheme}</AppLink> : '–'], ['Terminal (IMEI)', t.terminal || '–', true],
          ['Total', formatMoney(t.total), true], ['Status', humanize(t.status)], ['Payment voucher', r.data?.voucherCode ?? '–', true],
        ]} /> : null} />
      </Routes>
    </Page>
  );
}

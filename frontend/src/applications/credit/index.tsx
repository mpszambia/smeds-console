import { Anchor, Select, Text, TextInput } from '@mantine/core';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link, Route, Routes, useNavigate, useParams } from 'react-router-dom';
import { BarList, ChartPanel, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { LegacyEmbed } from '@/components/LegacyEmbed';
import { FilterBar, Page, PageHeader, ViewSwitch } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { AppLink, fmtCount, pager, query, subText, useBase, useGet, useLinks, useListState, type Page as Paged } from '../common';

/**
 * Credit (Financial Services). Addresses: (none) dashboard · products[/<id>] · applications · approvals (legacy page,
 * where applications are approved and disbursed).
 */
export function CreditApp() {
  return (
    <Routes>
      <Route index element={<Dashboard />} />
      <Route path="products" element={<Products />} />
      <Route path="products/:id/*" element={<ProductRecord />} />
      <Route path="applications" element={<Applications />} />
      <Route path="approvals" element={<Approvals />} />
    </Routes>
  );
}

const TYPE: Record<string, string> = { SCHEME_LOAN: 'Scheme loan', INVOICE_DISCOUNTING: 'Invoice discounting', ORDER_FINANCING: 'Order financing', UNKNOWN: 'Unknown' };
const STATUS: Record<string, string> = {
  REGISTERED: 'Registered', PENDING_AGROFIN_REGISTRATION: 'Pending Agrofin registration', PENDING_AGROFIN_APPROVAL: 'Pending approval',
  PENDING_DISBURSEMENT: 'Pending disbursement', DISBURSED: 'Disbursed', EXPIRED: 'Expired', UNKNOWN: 'Unknown',
};
const label = (map: Record<string, string>, k?: string) => (k ? map[k] ?? humanize(k) : '–');
const DESCRIPTION = 'Credit products offered by lenders and the applications made against them';

function Views() {
  const base = useBase();
  return <ViewSwitch label="Credit views" views={[{ label: 'Dashboard', to: base }, { label: 'Products', to: `${base}/products` },
    { label: 'Applications', to: `${base}/applications` }, { label: 'Approvals', to: `${base}/approvals` }]} />;
}

interface Stage { key: string; count: number; value: number }
interface Summary {
  products: number; activeProducts: number; lenders: number; applications: number; requested: number; disbursed: number; borrowers: number;
  byStatus: Stage[]; byType: Stage[]; byLender: Stage[]; byMonth: { month: string; value: number }[];
}

function Dashboard() {
  const base = useBase();
  const s = useGet<Summary>('/credit/summary');
  const d = s.data;
  return (
    <Page>
      <PageHeader title="Credit" description={DESCRIPTION} beside={<Views />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Credit products" value={fmtCount(d?.products)} note={d ? `${fmtCount(d.activeProducts)} active · ${fmtCount(d.lenders)} lenders` : undefined} to={`${base}/products`} />
        <FigureTile label="Applications" value={fmtCount(d?.applications)} note={d ? `${fmtCount(d.borrowers)} borrowers` : undefined} to={`${base}/applications`} />
        <FigureTile label="Amount applied for" value={d ? formatMoneyShort(d.requested) : '…'} mono />
        <FigureTile label="Disbursed" value={d ? formatMoneyShort(d.disbursed) : '…'} mono to={`${base}/applications?status=DISBURSED`} />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Applications by status">
          <BarList bars={d?.byStatus.map((t) => ({ label: label(STATUS, t.key), count: t.count, to: `${base}/applications?status=${t.key}` }))} max={8} empty="No applications." />
        </ChartPanel>
        <ChartPanel title="Amount by kind of credit">
          <BarList bars={d?.byType.map((t) => ({ label: label(TYPE, t.key), count: t.value }))} max={5} format={formatMoneyShort} empty="No applications." />
        </ChartPanel>
        <ChartPanel title="Amount by lender">
          <BarList bars={d?.byLender.map((t) => ({ label: t.key, count: t.value }))} max={8} otherNoun="lenders" format={formatMoneyShort} empty="No applications." />
        </ChartPanel>
        <ChartPanel title="Applied for by month">
          <MonthBars months={12} format={formatMoneyShort} empty="No applications in the last 12 months." points={d?.byMonth.map((m) => ({ month: m.month, value: m.value }))} />
        </ChartPanel>
      </div>
    </Page>
  );
}

interface Product {
  id: number; name?: string; shortName?: string; type?: string; providerId?: number; provider?: string; interestRate?: number; duration?: number;
  payments?: number; schemeId?: number; scheme?: string; applications: number; amount: number; active: boolean; created?: string;
}
const pCol = createColumnHelper<Product>();

function Products() {
  const q = useGet<Product[]>('/credit/products');
  const navigate = useNavigate();
  const base = useBase();
  const columns = useMemo(() => [
    pCol.accessor((p) => p.name ?? `Product ${p.id}`, {
      id: 'name', header: 'Product · lender', meta: { width: '34%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b>{c.getValue()}</b><div style={subText}>{c.row.original.provider ?? '–'}</div></div>,
    }),
    pCol.accessor((p) => label(TYPE, p.type), { id: 'type', header: 'Kind', meta: { width: '17%' } }),
    pCol.accessor('interestRate', { header: 'Interest', meta: { width: '10%', align: 'right', mono: true }, cell: (c) => (c.getValue() !== undefined && c.getValue() !== null ? `${c.getValue()}%` : '–') }),
    pCol.accessor('duration', { header: 'Duration', meta: { width: '10%', align: 'right' }, cell: (c) => c.getValue() ?? '–' }),
    pCol.accessor('applications', { header: 'Applications', meta: { width: '12%', align: 'right' }, cell: (c) => fmtCount(c.getValue()) }),
    pCol.accessor('amount', { header: 'Amount (K)', meta: { width: '15%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
  ], []);
  return (
    <Page>
      <PageHeader title="Credit" description={DESCRIPTION} beside={<Views />} />
      <DataTable label="Credit products" isActive={(p) => p.active} data={q.data ?? []} columns={columns} getRowId={(p) => String(p.id)} loading={q.isLoading}
                 onRowClick={(p) => navigate(`${base}/products/${p.id}`)} footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} credit products`}
                 emptyMessage="No credit products." />
    </Page>
  );
}

interface Application {
  id: number; productId?: number; product?: string; productType?: string; lenderId?: number; lender?: string; legalForm?: string; applicantId?: number;
  applicant?: string; schemeId?: number; scheme?: string; status?: string; loanId?: string; amount?: number; applied?: string; active: boolean;
}
const aCol = createColumnHelper<Application>();

function useApplicationColumns() {
  const links = useLinks();
  return useMemo(() => [
    aCol.accessor('applied', { header: 'Applied', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    aCol.accessor((a) => a.applicant || '–', {
      id: 'applicant', header: 'Applicant', meta: { width: '22%' },
      cell: (c) => <AppLink base={c.row.original.legalForm === 'PERSON' ? links.farmers : links.organizations} id={c.row.original.applicantId}>{c.getValue()}</AppLink>,
    }),
    aCol.accessor((a) => a.product ?? '–', {
      id: 'product', header: 'Product · lender', meta: { width: '28%' },
      cell: (c) => <div style={{ minWidth: 0 }}><div style={subText}>{c.getValue()}</div><div style={subText}>{c.row.original.lender ?? ''}</div></div>,
    }),
    aCol.accessor((a) => a.loanId ?? '–', { id: 'loan', header: 'Loan', meta: { width: '11%', mono: true, nowrap: true } }),
    aCol.accessor('amount', { header: 'Amount (K)', meta: { width: '12%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    aCol.accessor((a) => label(STATUS, a.status), { id: 'status', header: 'Status', meta: { width: '16%' } }),
  ], [links.farmers, links.organizations]);
}

function Applications() {
  const { values, search, page, typed, setTyped, update } = useListState(['status', 'product']);
  const list = useGet<Paged<Application>>(`/credit/applications?${query({ search, ...values, offset: page * 100, limit: 100 })}`);
  const products = useGet<Product[]>('/credit/products');
  const columns = useApplicationColumns();
  const pg = pager(list.data?.total ?? 0, page, 100, (p) => update({ page: p ? String(p) : null }));
  return (
    <Page>
      <PageHeader title="Credit" description={DESCRIPTION} beside={<Views />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Applicant, product, loan or scheme" leftSection={<IconSearch size={15} />} w={240}
                   aria-label="Search applications" rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any status" value={values.status || null} clearable w={200} aria-label="Status"
                data={Object.entries(STATUS).filter(([k]) => k !== 'UNKNOWN').map(([value, l]) => ({ value, label: l }))} onChange={(v) => update({ status: v, page: null })} />
        <Select placeholder="Any product" value={values.product || null} clearable searchable w={220} aria-label="Credit product"
                data={(products.data ?? []).map((p) => ({ value: String(p.id), label: p.name ?? `Product ${p.id}` }))} onChange={(v) => update({ product: v, page: null })} />
      </FilterBar>
      <DataTable label="Credit applications" isActive={(a) => a.active} data={list.data?.rows ?? []} columns={columns} getRowId={(a) => String(a.id)} loading={list.isLoading}
                 emptyMessage="No applications match." footer={list.isError ? `Could not load: ${(list.error as Error).message}` : pg.footer} footerRight={pg.footerRight} />
    </Page>
  );
}

function ProductRecord() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const r = useGet<{ product: Product; extra: Record<string, string | null> }>(Number.isFinite(id) ? `/credit/products/${id}` : undefined);
  const p = r.data?.product;
  const apps = useGet<Paged<Application>>(Number.isFinite(id) ? `/credit/applications?product=${id}&limit=500` : undefined);
  const columns = useApplicationColumns();
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/products`}>Back to products</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/products`} backLabel="Products" title={p?.name ?? 'Loading…'}
        status={p && <StatusChip label={p.active ? 'Active' : 'Inactive'} tone={p.active ? 'good' : 'neutral'} />}
        facts={p && <>{label(TYPE, p.type)} · offered by <AppLink base={links.organizations} id={p.providerId}>{p.provider ?? '–'}</AppLink>
          {p.scheme ? <> · scheme <AppLink base={links.schemes} id={p.schemeId}>{p.scheme}</AppLink></> : null}</>}
        figures={<>
          <Figure label="Interest" value={p ? (p.interestRate !== undefined && p.interestRate !== null ? `${p.interestRate}%` : '–') : '…'} mono />
          <Figure label="Duration" value={p ? String(p.duration ?? '–') : '…'} />
          <Figure label="Repayments" value={p ? String(p.payments ?? '–') : '…'} />
          <Figure label="Applications" value={p ? fmtCount(p.applications) : '…'} />
          <Figure label="Amount" value={p ? formatMoneyShort(p.amount) : '…'} mono />
        </>} />
      <RecordTabs base={`${base}/products/${id}`} tabs={[{ path: '', label: 'Applications' }, { path: 'details', label: 'Details' }]} />
      <Routes>
        <Route index element={<DataTable label="Applications" isActive={(a) => a.active} data={apps.data?.rows ?? []} columns={columns} getRowId={(a) => String(a.id)}
                                          loading={apps.isLoading} footer={`${apps.data?.total ?? 0} applications${(apps.data?.total ?? 0) > 500 ? ' (latest 500)' : ''}`}
                                          emptyMessage="No applications for this product." />} />
        <Route path="details" element={p && r.data ? <DetailList items={[
          ['Product', p.name ?? '–'], ['Short name', p.shortName ?? '–'], ['Kind', label(TYPE, p.type)], ['Lender', p.provider ?? '–'],
          ['Interest rate', p.interestRate !== undefined && p.interestRate !== null ? `${p.interestRate}%` : '–', true], ['Duration', String(p.duration ?? '–')],
          ['Number of repayments', String(p.payments ?? '–')], ['Scheme', p.scheme ?? '–'], ["Lender's product code", r.data.extra.providerProductId ?? '–', true],
          ['Agrofin product', r.data.extra.agroFinProductId ?? '–', true], ['Added', formatDate(p.created)], ['Status', p.active ? 'Active' : 'Inactive'],
        ]} /> : null} />
      </Routes>
    </Page>
  );
}

function Approvals() {
  return (
    <Page>
      <PageHeader title="Credit" description="Approving and disbursing credit still happens in the legacy Credit page, shown here." beside={<Views />} />
      <LegacyEmbed url="/restricted/fsm/products/sub_fsm_products.jsp" title="Credit approvals (legacy page)" />
    </Page>
  );
}

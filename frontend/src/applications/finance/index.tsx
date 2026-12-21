import { Anchor, Button, Group, SegmentedControl, Select, Text, TextInput } from '@mantine/core';
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { api } from '@/api/client';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper, type ColumnDef } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link, Route, Routes, useNavigate, useParams } from 'react-router-dom';
import { BarList, ChartPanel, MonthBars } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { FilterBar, Page, PageHeader, ViewSwitch } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatDateTime, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { AppLink, fmtCount, fmtNumber, pager, query, subText, useBase, useGet, useLinks, useListState, type Page as Paged } from '../common';

/**
 * Finance. Addresses inside /app/<module>/finance: (none) dashboard · purchases · delivery-notes[/<id>] · invoices[/<id>]
 * · vouchers[/<id>] · approvals (the queue of vouchers waiting for an approval, an authorisation or a payment).
 */
export function FinanceApp() {
  return (
    <Routes>
      <Route index element={<Dashboard />} />
      <Route path="purchases" element={<Purchases />} />
      <Route path="delivery-notes" element={<Notes />} />
      <Route path="delivery-notes/:id/*" element={<NoteRecordPage />} />
      <Route path="invoices" element={<Invoices />} />
      <Route path="invoices/:id/*" element={<InvoiceRecordPage />} />
      <Route path="vouchers" element={<Vouchers />} />
      <Route path="vouchers/:id/*" element={<VoucherRecordPage />} />
      <Route path="approvals" element={<Approvals />} />
    </Routes>
  );
}

// ---------- labels ----------

const PURCHASE_STATUS: Record<string, string> = {
  GENERATED: 'Generated', PENDING_COLLECTION: 'Pending collection', SCHEDULED_FOR_COLLECTION: 'Collection scheduled', COLLECTED: 'Collected',
  DELIVERED: 'Pending valuation', VALUATED: 'Valuated', INVOICED: 'Invoiced', INVOICE_PROCESSING_COMMENCED: 'Invoice processing', PAID: 'Paid',
  REJECTED: 'Rejected', VOIDED: 'Voided', UNKNOWN: 'Unknown',
};
/** Order of the produce pipeline, from purchase to payment. */
const PIPELINE = ['GENERATED', 'PENDING_COLLECTION', 'SCHEDULED_FOR_COLLECTION', 'COLLECTED', 'DELIVERED', 'VALUATED', 'INVOICED',
  'INVOICE_PROCESSING_COMMENCED', 'PAID', 'REJECTED', 'VOIDED', 'UNKNOWN'];
const NOTE_STATUS: Record<string, string> = {
  GENERATED: 'Generated', ISSUED: 'Issued', RECEIVED: 'Received', PENDING_PRICING: 'Pending pricing', PRICED: 'Priced',
  PENDING_INVOICING: 'Pending invoicing', INVOICED: 'Invoiced', VOUCHER_PENDING_PAYMENT: 'Pending payment', INVOICE_PAID: 'Invoice paid',
  VOIDED: 'Voided', REJECTED: 'Rejected', UNKNOWN: 'Unknown',
};
const INVOICE_STATUS: Record<string, string> = {
  GENERATED: 'Generated', ISSUED: 'Issued', RECEIVED: 'Received', VOUCHER_PENDING_PAYMENT: 'Pending payment', INVOICE_PAID: 'Invoice paid',
  VOIDED: 'Voided', UNKNOWN: 'Unknown',
};
const CONTROL: Record<string, string> = {
  GENERATED: 'Generated', PENDING_APPROVAL: 'Pending approval', APPROVAL_GRANTED: 'Approved', APPROVAL_DENIED: 'Approval denied',
  PENDING_AUTHORIZATION: 'Pending authorisation', AUTHORIZATION_GRANTED: 'Authorised', AUTHORIZATION_DENIED: 'Authorisation denied',
  PROCESSED: 'Processed', CANCELLED: 'Cancelled', UNKNOWN: 'Unknown',
};
const VOUCHER_TYPE: Record<string, string> = {
  INPUT_PAYMENT_VOUCHER: 'Input payment', COMMODITY_PAYMENT_VOUCHER: 'Commodity payment', SERVICE_PAYMENT_VOUCHER: 'Service payment', UNKNOWN: 'Unknown',
};
const label = (map: Record<string, string>, code?: string) => (code ? map[code] ?? humanize(code) : '–');
const options = (map: Record<string, string>) => Object.entries(map).filter(([k]) => k !== 'UNKNOWN').map(([value, l]) => ({ value, label: l }));
const unit = (u?: string) => (!u ? '' : /^weight_kg$/i.test(u) ? 'kg' : /^unknown$/i.test(u) ? '' : humanize(u).toLowerCase());

// ---------- views ----------

const DESCRIPTION = 'Produce bought from farmers, delivery notes, invoices and payment vouchers, from purchase to payment';

function Views() {
  const base = useBase();
  return (
    <ViewSwitch label="Finance views" views={[
      { label: 'Dashboard', to: base }, { label: 'Purchases', to: `${base}/purchases` }, { label: 'Delivery notes', to: `${base}/delivery-notes` },
      { label: 'Invoices', to: `${base}/invoices` }, { label: 'Vouchers', to: `${base}/vouchers` }, { label: 'Approvals', to: `${base}/approvals` },
    ]} />
  );
}

interface Stage { key: string; count: number; value: number }
interface Summary {
  produceBought: number; owedToFarmers: number; unpaidPurchases: number; deliveryNotes: number; deliveredValue: number; invoices: number;
  invoicedValue: number; vouchers: number; voucherValue: number; disbursed: number; purchasePipeline: Stage[]; deliveryNoteStatus: Stage[];
  invoiceStatus: Stage[]; voucherStatus: Stage[]; voucherTypes: Stage[]; boughtByMonth: { month: string; value: number }[];
}

function Dashboard() {
  const base = useBase();
  const s = useGet<Summary>('/finance/summary');
  const d = s.data;
  const pipeline = useMemo(() => [...(d?.purchasePipeline ?? [])].sort((a, b) => PIPELINE.indexOf(a.key) - PIPELINE.indexOf(b.key)), [d]);
  return (
    <Page>
      <PageHeader title="Finance" description={DESCRIPTION} beside={<Views />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Produce bought" value={d ? formatMoneyShort(d.produceBought) : '…'} mono to={`${base}/purchases`} />
        <FigureTile label="Owed to farmers" value={d ? formatMoneyShort(d.owedToFarmers) : '…'} note={d ? `${fmtCount(d.unpaidPurchases)} purchases not yet paid` : undefined} mono
                    to={`${base}/purchases?stage=unpaid`} />
        <FigureTile label="Delivery notes" value={fmtCount(d?.deliveryNotes)} note={d ? `${formatMoneyShort(d.deliveredValue)} assessed` : undefined} to={`${base}/delivery-notes`} />
        <FigureTile label="Invoices" value={fmtCount(d?.invoices)} note={d ? formatMoneyShort(d.invoicedValue) : undefined} to={`${base}/invoices`} />
        <FigureTile label="Payment vouchers" value={fmtCount(d?.vouchers)} note={d ? `${formatMoneyShort(d.disbursed)} of ${formatMoneyShort(d.voucherValue)} paid out` : undefined}
                    to={`${base}/vouchers`} />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Produce purchases by stage (value)">
          <BarList bars={pipeline.map((p) => ({ label: `${label(PURCHASE_STATUS, p.key)} · ${fmtCount(p.count)}`, count: p.value, to: `${base}/purchases?status=${p.key}` }))}
                   max={12} format={formatMoneyShort} empty="No produce purchases." />
        </ChartPanel>
        <ChartPanel title="Payment vouchers by approval">
          <BarList bars={d?.voucherStatus.map((p) => ({ label: label(CONTROL, p.key), count: p.count, to: `${base}/vouchers?control=${p.key}` }))} max={10} empty="No payment vouchers." />
        </ChartPanel>
        <ChartPanel title="Delivery notes by status">
          <BarList bars={d?.deliveryNoteStatus.map((p) => ({ label: label(NOTE_STATUS, p.key), count: p.count, to: `${base}/delivery-notes?status=${p.key}` }))} max={10} empty="No delivery notes." />
        </ChartPanel>
        <ChartPanel title="Invoices by status">
          <BarList bars={d?.invoiceStatus.map((p) => ({ label: label(INVOICE_STATUS, p.key), count: p.count, to: `${base}/invoices?status=${p.key}` }))} max={10} empty="No invoices." />
        </ChartPanel>
        <ChartPanel title="Vouchers by type (value)">
          <BarList bars={d?.voucherTypes.map((p) => ({ label: label(VOUCHER_TYPE, p.key), count: p.value, to: `${base}/vouchers?type=${p.key}` }))} max={5}
                   format={formatMoneyShort} empty="No payment vouchers." />
        </ChartPanel>
        <ChartPanel title="Produce bought by month">
          <MonthBars months={12} format={formatMoneyShort} empty="No produce bought in the last 12 months."
                     points={d?.boughtByMonth.map((m) => ({ month: m.month, value: m.value }))} />
        </ChartPanel>
      </div>
    </Page>
  );
}

/** One searchable, filterable, paged list. */
function ListView<T>({ title, path, filterKeys, filters, placeholder, columns, getRowId, onRowClick, empty, defaults }: {
  title: string; path: string; filterKeys: string[]; defaults?: Record<string, string>;
  filters: (values: Record<string, string>, update: (c: Record<string, string | null>) => void) => React.ReactNode;
  placeholder: string; columns: ColumnDef<T, any>[]; getRowId: (r: T) => string; onRowClick?: (r: T) => void; empty: string; // eslint-disable-line @typescript-eslint/no-explicit-any
}) {
  const { values, search, page, typed, setTyped, update } = useListState(filterKeys);
  const list = useGet<Paged<T>>(`${path}?${query({ search, ...defaults, ...Object.fromEntries(Object.entries(values).filter(([, x]) => x)), offset: page * 100, limit: 100 })}`);
  const pg = pager(list.data?.total ?? 0, page, 100, (p) => update({ page: p ? String(p) : null }));
  return (
    <Page>
      <PageHeader title="Finance" description={DESCRIPTION} beside={<Views />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder={placeholder} leftSection={<IconSearch size={15} />} w={250}
                   aria-label={`Search ${title.toLowerCase()}`} rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        {filters(values, (c) => update({ ...c, page: null }))}
      </FilterBar>
      <DataTable label={title} data={list.data?.rows ?? []} columns={columns} getRowId={getRowId} loading={list.isLoading} onRowClick={onRowClick}
                 emptyMessage={empty} footer={list.isError ? `Could not load: ${(list.error as Error).message}` : pg.footer} footerRight={pg.footerRight} />
    </Page>
  );
}

interface Purchase {
  id: number; number?: string; time?: string; farmerId?: number; farmer?: string; buyerId?: number; buyer?: string; locationId?: number; location?: string;
  commodityId?: number; commodity?: string; quantity: number; uom?: string; price?: number; value: number; status?: string; deliveryNoteId?: number;
  deliveryNumber?: string; contractId?: number;
}
const pCol = createColumnHelper<Purchase>();

function usePurchaseColumns(withNote = true) {
  const links = useLinks();
  const base = useBase();
  return useMemo(() => [
    pCol.accessor('time', { header: 'Date', meta: { width: '10%', nowrap: true }, cell: (c) => <span title={formatDateTime(c.getValue())}>{formatDate(c.getValue())}</span> }),
    pCol.accessor((p) => p.number ?? `#${p.id}`, { id: 'number', header: 'Number', meta: { width: '13%', mono: true, nowrap: true } }),
    pCol.accessor((p) => p.farmer || '–', { id: 'farmer', header: 'Farmer', meta: { width: '15%' }, cell: (c) => <AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink> }),
    pCol.accessor((p) => p.buyer ?? '–', {
      id: 'buyer', header: 'Buyer · delivered to', meta: { width: '21%' },
      cell: (c) => <div style={{ minWidth: 0 }}><AppLink base={links.organizations} id={c.row.original.buyerId}>{c.getValue()}</AppLink><div style={subText}>{c.row.original.location ?? ''}</div></div>,
    }),
    pCol.accessor((p) => `${p.commodity ?? '–'}`, {
      id: 'commodity', header: 'Commodity · quantity', meta: { width: '15%' },
      cell: (c) => <div style={{ minWidth: 0 }}><AppLink base={links.commodities} id={c.row.original.commodityId}>{c.getValue()}</AppLink>
        <div style={subText}>{`${fmtNumber(c.row.original.quantity)} ${unit(c.row.original.uom)}`.trim()}</div></div>,
    }),
    pCol.accessor('value', { header: 'Value (K)', meta: { width: '10%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    pCol.accessor((p) => label(PURCHASE_STATUS, p.status), {
      id: 'status', header: withNote ? 'Status · delivery note' : 'Status', meta: { width: '15%' },
      cell: (c) => <div style={{ minWidth: 0 }}>{c.getValue()}{withNote && c.row.original.deliveryNoteId
        ? <div style={subText}><AppLink base={`${base}/delivery-notes`} id={c.row.original.deliveryNoteId}>{c.row.original.deliveryNumber ?? 'Delivery note'}</AppLink></div> : null}</div>,
    }),
  ], [links.farmers, links.organizations, links.commodities, base, withNote]);
}

function Purchases() {
  const columns = usePurchaseColumns();
  return (
    <ListView<Purchase> title="Produce purchases" path="/finance/purchases" filterKeys={['status', 'stage']} placeholder="Number, farmer, buyer, outlet or commodity"
      columns={columns} getRowId={(p) => String(p.id)} empty="No purchases match."
      filters={(v, update) => <>
        <Select placeholder="Any status" value={v.status || null} clearable w={190} aria-label="Status" data={options(PURCHASE_STATUS)} onChange={(x) => update({ status: x })} />
        <Select placeholder="Paid or not" value={v.stage || null} clearable w={170} aria-label="Payment" data={[{ value: 'unpaid', label: 'Not yet paid' }]} onChange={(x) => update({ stage: x })} />
      </>} />
  );
}

interface DeliveryNote {
  id: number; number?: string; date?: string; agent?: string; agentNrc?: string; contractId?: number; contractNumber?: string; sourceLocationId?: number;
  source?: string; destinationLocationId?: number; destination?: string; product?: string; volume?: number; receivedVolume?: number; assessedValue?: number;
  status?: string; invoiceId?: number; invoiceNumber?: string; paymentReference?: string; created?: string;
}
const nCol = createColumnHelper<DeliveryNote>();

function useNoteColumns() {
  return useMemo(() => [
    nCol.accessor((n) => n.date ?? n.created, { id: 'date', header: 'Date', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    nCol.accessor((n) => n.number ?? `#${n.id}`, { id: 'number', header: 'Delivery note', meta: { width: '14%', mono: true, nowrap: true }, cell: (c) => <b>{c.getValue()}</b> }),
    nCol.accessor((n) => n.product ?? '–', { id: 'product', header: 'Product', meta: { width: '14%' } }),
    nCol.accessor((n) => n.source ?? '–', {
      id: 'route', header: 'From → to', meta: { width: '24%' },
      cell: (c) => <div style={{ minWidth: 0 }}>{c.getValue()}<div style={subText}>→ {c.row.original.destination ?? '–'}</div></div>,
    }),
    nCol.accessor('volume', { header: 'Volume', meta: { width: '10%', align: 'right', mono: true }, cell: (c) => fmtNumber(c.getValue()) }),
    nCol.accessor('assessedValue', { header: 'Value (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    nCol.accessor((n) => label(NOTE_STATUS, n.status), { id: 'status', header: 'Status', meta: { width: '14%' } }),
  ], []);
}

function Notes() {
  const columns = useNoteColumns();
  const navigate = useNavigate();
  const base = useBase();
  return (
    <ListView<DeliveryNote> title="Delivery notes" path="/finance/delivery-notes" filterKeys={['status']} placeholder="Number, agent, contract, invoice or location"
      columns={columns} getRowId={(n) => String(n.id)} onRowClick={(n) => navigate(`${base}/delivery-notes/${n.id}`)} empty="No delivery notes match."
      filters={(v, update) => <Select placeholder="Any status" value={v.status || null} clearable w={190} aria-label="Status" data={options(NOTE_STATUS)} onChange={(x) => update({ status: x })} />} />
  );
}

function NoteRecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const r = useGet<{ note: DeliveryNote; purchases: Purchase[] }>(Number.isFinite(id) ? `/finance/delivery-notes/${id}` : undefined);
  const n = r.data?.note;
  const columns = usePurchaseColumns(false);
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/delivery-notes`}>Back to delivery notes</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/delivery-notes`} backLabel="Delivery notes" title={n?.number ?? (n ? `Delivery note ${n.id}` : 'Loading…')}
        status={n && <StatusChip label={label(NOTE_STATUS, n.status)} tone={n.status === 'INVOICE_PAID' ? 'good' : 'neutral'} />}
        facts={n && <>{n.product ?? '–'} · {n.source ?? '–'} → {n.destination ?? '–'} · contract <AppLink base={links.contracts} id={n.contractId}>{n.contractNumber ?? '–'}</AppLink></>}
        figures={<>
          <Figure label="Volume" value={n ? fmtNumber(n.volume) : '…'} mono />
          <Figure label="Received" value={n ? fmtNumber(n.receivedVolume) : '…'} mono />
          <Figure label="Assessed value" value={n ? formatMoney(n.assessedValue) : '…'} mono />
          <Figure label="Purchases" value={r.data ? String(r.data.purchases.length) : '…'} />
        </>} />
      <RecordTabs base={`${base}/delivery-notes/${id}`} tabs={[{ path: '', label: 'Purchases' }, { path: 'details', label: 'Details' }]} />
      <Routes>
        <Route index element={<DataTable label="Purchases on this delivery note" data={r.data?.purchases ?? []} columns={columns} getRowId={(p) => String(p.id)}
                                          loading={r.isLoading} footer={`${r.data?.purchases.length ?? 0} purchases`} emptyMessage="No purchases are linked to this delivery note." />} />
        <Route path="details" element={n ? <DetailList items={[
          ['Delivery note', n.number ?? '–', true], ['Delivery date', formatDate(n.date)], ['Agent', n.agent || '–'], ['Agent NRC', n.agentNrc || '–', true],
          ['Product', n.product ?? '–'], ['From', n.source ?? '–'], ['To', n.destination ?? '–'], ['Volume', fmtNumber(n.volume), true],
          ['Received volume', fmtNumber(n.receivedVolume), true], ['Assessed value', formatMoney(n.assessedValue), true],
          ['Invoice', n.invoiceId ? <AppLink base={`${base}/invoices`} id={n.invoiceId}>{n.invoiceNumber ?? 'Invoice'}</AppLink> : '–'],
          ['Payment reference', n.paymentReference || '–', true], ['Status', label(NOTE_STATUS, n.status)], ['Created', formatDate(n.created)],
        ]} /> : null} />
      </Routes>
    </Page>
  );
}

interface Invoice {
  id: number; number?: string; value?: number; contractId?: number; contractNumber?: string; clientId?: number; client?: string; contractorId?: number;
  contractor?: string; type?: string; status?: string; deliveryNotes: number; created?: string;
}
const iCol = createColumnHelper<Invoice>();

function Invoices() {
  const navigate = useNavigate();
  const base = useBase();
  const columns = useMemo(() => [
    iCol.accessor('created', { header: 'Date', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    iCol.accessor((i) => i.number ?? `#${i.id}`, { id: 'number', header: 'Invoice', meta: { width: '15%', mono: true, nowrap: true }, cell: (c) => <b>{c.getValue()}</b> }),
    iCol.accessor((i) => i.contractor ?? '–', {
      id: 'parties', header: 'Contractor → client', meta: { width: '30%', nowrap: true },
      cell: (c) => <div style={{ minWidth: 0 }}><div style={subText}>{c.getValue()}</div><div style={subText}>→ {c.row.original.client ?? '–'}</div></div>,
    }),
    iCol.accessor((i) => i.contractNumber ?? '–', { id: 'contract', header: 'Contract', meta: { width: '14%', mono: true, nowrap: true } }),
    iCol.accessor('deliveryNotes', { header: 'Notes', meta: { width: '6%', align: 'right' } }),
    iCol.accessor('value', { header: 'Value (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    iCol.accessor((i) => label(INVOICE_STATUS, i.status), { id: 'status', header: 'Status', meta: { width: '12%', nowrap: true } }),
  ], []);
  return (
    <ListView<Invoice> title="Invoices" path="/finance/invoices" filterKeys={['status']} placeholder="Invoice, contract, client or contractor"
      columns={columns} getRowId={(i) => String(i.id)} onRowClick={(i) => navigate(`${base}/invoices/${i.id}`)} empty="No invoices match."
      filters={(v, update) => <Select placeholder="Any status" value={v.status || null} clearable w={190} aria-label="Status" data={options(INVOICE_STATUS)} onChange={(x) => update({ status: x })} />} />
  );
}

function InvoiceRecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const navigate = useNavigate();
  const r = useGet<{ invoice: Invoice; deliveryNotes: DeliveryNote[] }>(Number.isFinite(id) ? `/finance/invoices/${id}` : undefined);
  const iv = r.data?.invoice;
  const noteColumns = useNoteColumns();
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/invoices`}>Back to invoices</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/invoices`} backLabel="Invoices" title={iv?.number ?? (iv ? `Invoice ${iv.id}` : 'Loading…')}
        status={iv && <StatusChip label={label(INVOICE_STATUS, iv.status)} tone={iv.status === 'INVOICE_PAID' ? 'good' : 'neutral'} />}
        facts={iv && <><AppLink base={links.organizations} id={iv.contractorId}>{iv.contractor ?? '–'}</AppLink> → <AppLink base={links.organizations} id={iv.clientId}>{iv.client ?? '–'}</AppLink>
          {' '}· contract <AppLink base={links.contracts} id={iv.contractId}>{iv.contractNumber ?? '–'}</AppLink></>}
        figures={<>
          <Figure label="Value" value={iv ? formatMoney(iv.value) : '…'} mono />
          <Figure label="Delivery notes" value={iv ? String(iv.deliveryNotes) : '…'} />
          <Figure label="Type" value={iv ? humanize(iv.type) : '…'} />
          <Figure label="Issued" value={iv ? formatDate(iv.created) : '…'} />
        </>} />
      <DataTable label="Delivery notes on this invoice" data={r.data?.deliveryNotes ?? []} columns={noteColumns} getRowId={(n) => String(n.id)} loading={r.isLoading}
                 onRowClick={(n) => navigate(`${base}/delivery-notes/${n.id}`)} footer={`${r.data?.deliveryNotes.length ?? 0} delivery notes`}
                 emptyMessage="No delivery notes are linked to this invoice." />
    </Page>
  );
}

interface Voucher {
  id: number; code?: string; type?: string; payeeId?: number; payeeType?: string; payee?: string; value?: number; disbursed?: number;
  paymentStatus?: string; control?: string; scheduleId?: number; scheduleCode?: string; created?: string;
}
const vCol = createColumnHelper<Voucher>();

function useVoucherColumns() {
  const links = useLinks();
  return useMemo(() => [
    vCol.accessor('created', { header: 'Date', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    vCol.accessor((v) => v.code ?? `#${v.id}`, { id: 'code', header: 'Voucher', meta: { width: '15%', mono: true, nowrap: true }, cell: (c) => <b>{c.getValue()}</b> }),
    vCol.accessor((v) => label(VOUCHER_TYPE, v.type), { id: 'type', header: 'Type', meta: { width: '14%', nowrap: true } }),
    vCol.accessor((v) => v.payee ?? '–', {
      id: 'payee', header: 'Payee', meta: { width: '22%' },
      cell: (c) => <AppLink base={c.row.original.payeeType === 'PERSON' ? links.farmers : links.organizations} id={c.row.original.payeeId}>{c.getValue()}</AppLink>,
    }),
    vCol.accessor('value', { header: 'Value (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    vCol.accessor('disbursed', { header: 'Paid (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    vCol.accessor((v) => label(CONTROL, v.control), { id: 'control', header: 'Approval', meta: { width: '14%' } }),
  ], [links.farmers, links.organizations]);
}

function Vouchers() {
  const columns = useVoucherColumns();
  const navigate = useNavigate();
  const base = useBase();
  return (
    <ListView<Voucher> title="Payment vouchers" path="/finance/vouchers" filterKeys={['control', 'type']} placeholder="Voucher, payee or schedule"
      columns={columns} getRowId={(v) => String(v.id)} onRowClick={(v) => navigate(`${base}/vouchers/${v.id}`)} empty="No payment vouchers match."
      filters={(v, update) => <>
        <Select placeholder="Any approval" value={v.control || null} clearable w={190} aria-label="Approval status" data={options(CONTROL)} onChange={(x) => update({ control: x })} />
        <Select placeholder="Any type" value={v.type || null} clearable w={170} aria-label="Voucher type" data={options(VOUCHER_TYPE)} onChange={(x) => update({ type: x })} />
      </>} />
  );
}

interface Schedule { id: number; code?: string; branch?: string; type?: string; disbursementDate?: string; status?: string; control?: string; reviewed?: string; approved?: string }

function VoucherRecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const navigate = useNavigate();
  const r = useGet<{ voucher: Voucher; schedule?: Schedule; sameSchedule: Voucher[] }>(Number.isFinite(id) ? `/finance/vouchers/${id}` : undefined);
  const v = r.data?.voucher;
  const sc = r.data?.schedule;
  const columns = useVoucherColumns();
  const control = useGet<VoucherControl>(Number.isFinite(id) ? `/finance/vouchers/${id}/control` : undefined);
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/vouchers`}>Back to vouchers</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/vouchers`} backLabel="Payment vouchers" title={v?.code ?? (v ? `Voucher ${v.id}` : 'Loading…')}
        status={v && <StatusChip label={label(CONTROL, v.control)} tone={v.control === 'PROCESSED' || v.control === 'AUTHORIZATION_GRANTED' ? 'good' : 'neutral'} />}
        facts={v && <>{label(VOUCHER_TYPE, v.type)} · to <AppLink base={v.payeeType === 'PERSON' ? links.farmers : links.organizations} id={v.payeeId}>{v.payee ?? '–'}</AppLink></>}
        actions={v && control.data && <VoucherSteps id={id} value={Number(v.value ?? 0)} c={control.data} />}
        figures={<>
          <Figure label="Value" value={v ? formatMoney(v.value) : '…'} mono />
          <Figure label="Paid out" value={v ? formatMoney(v.disbursed) : '…'} mono />
          <Figure label="Payment status" value={v ? humanize(v.paymentStatus) : '…'} />
          <Figure label="Schedule" value={v ? v.scheduleCode ?? '–' : '…'} mono />
        </>} />
      <RecordTabs base={`${base}/vouchers/${id}`} tabs={[{ path: '', label: 'Details' }, { path: 'schedule', label: 'Same schedule' }]} />
      <Routes>
        <Route index element={v ? <DetailList items={[
          ['Voucher', v.code ?? '–', true], ['Type', label(VOUCHER_TYPE, v.type)], ['Payee', v.payee ?? '–'], ['Payee type', humanize(v.payeeType)],
          ['Value', formatMoney(v.value), true], ['Paid out', formatMoney(v.disbursed), true], ['Payment status', humanize(v.paymentStatus)],
          ['Approval', label(CONTROL, v.control)], ['Created', `${formatDateTime(v.created)}${control.data?.createdBy ? ` by ${control.data.createdBy}` : ''}`],
          ['Approved by', control.data?.approvedBy ? `${control.data.approvedBy}, ${formatDateTime(control.data.approved)}` : v.control === 'GENERATED' ? '–' : 'Not recorded (before December 2026)'],
          ['Authorised by', control.data?.authorizedBy ? `${control.data.authorizedBy}, ${formatDateTime(control.data.authorized)}` : '–'],
          ['Your next step', control.data ? (control.data.allowed.length ? control.data.allowed.map((a) => STEP_LABEL[a] ?? a).join(', ') : control.data.reason ?? 'None') : '…'],
          ['Schedule', sc?.code ?? '–', true], ['Paying branch', sc?.branch ?? '–'], ['Disbursement date', formatDate(sc?.disbursementDate)],
          ['Schedule status', humanize(sc?.status)], ['Schedule approval', label(CONTROL, sc?.control)], ['Reviewed', formatDate(sc?.reviewed)],
          ['Approved', formatDate(sc?.approved)],
        ]} /> : null} />
        <Route path="schedule" element={<DataTable label="Other vouchers on the same schedule" data={r.data?.sameSchedule ?? []} columns={columns}
                                                    getRowId={(x) => String(x.id)} loading={r.isLoading} onRowClick={(x) => navigate(`${base}/vouchers/${x.id}`)}
                                                    footer={`${r.data?.sameSchedule.length ?? 0} other vouchers`} emptyMessage="No other vouchers on this payment schedule." />} />
      </Routes>
    </Page>
  );
}

interface VoucherControl {
  voucherId: number; paymentStatus?: string; control?: string; createdById?: number; createdBy?: string; created?: string;
  approvedById?: number; approvedBy?: string; approved?: string; authorizedById?: number; authorizedBy?: string; authorized?: string;
  allowed: string[]; reason?: string;
}

const STEP_LABEL: Record<string, string> = {
  approve: 'Approve', authorise: 'Authorise payment', 'payment-sent': 'Payment sent', 'payment-confirmed': 'Confirm paid',
};
const STEP_CONFIRM: Record<string, string> = {
  approve: 'Approve this voucher? Another person (an administrator) will then authorise payment.',
  authorise: 'Authorise payment of this voucher? It then goes to be paid.',
  'payment-sent': 'Record that payment of this voucher has been sent from the bank or wallet?',
  'payment-confirmed': 'Record that this payment has been confirmed and reconciled? The voucher will be closed as paid.',
};

/** The steps the signed-in user may take on a voucher, each confirmed before it is sent. */
function VoucherSteps({ id, value, c }: { id: number; value: number; c: VoucherControl }) {
  const qc = useQueryClient();
  const step = useMutation({ mutationFn: (s: string) => api.post(`/finance/vouchers/${id}/${s}`), onSuccess: () => qc.invalidateQueries() });
  if (!c.allowed.length) return null;
  return (
    <Group gap={6}>
      {step.isError && <Text fz={12} c="red.8" maw={320}>{(step.error as Error).message}</Text>}
      {c.allowed.map((s) => (
        <Button key={s} size="compact-sm" color="navy.8" loading={step.isPending}
                onClick={() => { if (window.confirm(`${STEP_CONFIRM[s] ?? s}\n\nAmount: ${formatMoney(value)}`)) step.mutate(s); }}>
          {STEP_LABEL[s] ?? s}
        </Button>
      ))}
    </Group>
  );
}

/** Vouchers waiting for the next step: approval, authorisation, or payment. Each voucher shows who may act and why. */
function Approvals() {
  const columns = useVoucherColumns();
  const navigate = useNavigate();
  const base = useBase();
  return (
    <ListView<Voucher> title="Approvals" path="/finance/vouchers" filterKeys={['control']} placeholder="Voucher, payee or schedule"
      columns={columns} getRowId={(v) => String(v.id)} onRowClick={(v) => navigate(`${base}/vouchers/${v.id}`)}
      empty="Nothing is waiting at this step."
      filters={(v, update) => (
        <SegmentedControl size="xs" value={v.control || 'GENERATED'} onChange={(x) => update({ control: x })}
          data={[{ label: 'To approve', value: 'GENERATED' }, { label: 'To authorise', value: 'APPROVAL_GRANTED' }, { label: 'To pay', value: 'AUTHORIZATION_GRANTED' }]} />
      )}
      defaults={{ control: 'GENERATED' }} />
  );
}

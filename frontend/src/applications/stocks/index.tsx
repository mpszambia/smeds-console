import { Anchor, Select, Text, TextInput } from '@mantine/core';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper, type ColumnDef } from '@tanstack/react-table';
import { useMemo, type ReactNode } from 'react';
import { Link, Route, Routes, useNavigate, useParams } from 'react-router-dom';
import { BarList, ChartPanel } from '@/components/Charts';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { LegacyEmbed } from '@/components/LegacyEmbed';
import { FilterBar, Page, PageHeader, ViewSwitch } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { AppLink, fmtCount, fmtNumber, pager, query, subText, useBase, useGet, useLinks, useListState, type Page as Paged } from '../common';

/**
 * Stocks (Commodity Trading). Addresses inside /app/<module>/stocks: (none) dashboard · stock · movements[/<id>]
 * · loading-orders · purchases · workbench (the legacy Stocks page, where transfers and loading orders are created).
 */
export function StocksApp() {
  return (
    <Routes>
      <Route index element={<Dashboard />} />
      <Route path="stock" element={<Positions />} />
      <Route path="movements" element={<Movements />} />
      <Route path="movements/:id/*" element={<MovementRecordPage />} />
      <Route path="loading-orders" element={<LoadingOrders />} />
      <Route path="purchases" element={<Purchases />} />
      <Route path="workbench" element={<Workbench />} />
    </Routes>
  );
}

const MOVEMENT_STATUS: Record<string, string> = {
  CREATED: 'Created', LO_GENERATED: 'Loading order generated', LO_ISSUED: 'Loading order issued', LO_RECEIVED: 'Loading order received',
  PENDING_COLLECTION: 'Pending collection', COLLECTED: 'Collected', DISPATCHED: 'Dispatched', IN_TRANSIT: 'In transit', DELIVERED: 'Delivered',
  FULFILLED: 'Fulfilled', CANCELLED: 'Cancelled', UNKNOWN: 'Unknown',
};
const MOVEMENT_TYPE: Record<string, string> = {
  ADDITION: 'Stock addition', RECEIPT: 'Stock receipt', INTER_DEPOT: 'Inter-depot transfer', CONSIGNMENT_TRANSFER: 'Consignment transfer',
  CONTRACT_FULFILLMENT: 'Contract shipment', UNKNOWN: 'Unknown',
};
const PURCHASE_TYPE: Record<string, string> = { ASSET_YIELD: 'Yield purchase', ASSET_CROPPING: 'Cropping purchase', UNKNOWN: 'Unknown' };
const label = (map: Record<string, string>, code?: string) => (code ? map[code] ?? humanize(code) : '–');
const unit = (u?: string) => (!u ? '' : /^weight_kg$/i.test(u) ? 'kg' : /^unknown$/i.test(u) ? '' : humanize(u).toLowerCase());
const qty = (q?: number, u?: string) => `${fmtNumber(q)} ${unit(u)}`.trim();

const DESCRIPTION = 'Stock held by location, movements between depots and to buyers, loading orders and produce purchases';

function Views() {
  const base = useBase();
  return (
    <ViewSwitch label="Stocks views" views={[
      { label: 'Dashboard', to: base }, { label: 'Stock', to: `${base}/stock` }, { label: 'Movements', to: `${base}/movements` },
      { label: 'Loading orders', to: `${base}/loading-orders` }, { label: 'Purchases', to: `${base}/purchases` }, { label: 'Workbench', to: `${base}/workbench` },
    ]} />
  );
}

interface Amount { label: string; value: number; key?: string }
interface Stage { key: string; count: number; quantity: number }
interface Summary {
  locationsHolding: number; positions: number; commodityStock: number; movements: number; inTransit: number; inTransitQty: number;
  loadingOrders: number; openLoadingOrders: number; purchases: number; purchasesValue: number; stockByCommodity: Amount[];
  stockByOrganization: Amount[]; movementsByStatus: Stage[]; movementsByType: Stage[]; purchasesByType: Stage[];
}

function Dashboard() {
  const base = useBase();
  const links = useLinks();
  const s = useGet<Summary>('/stocks/summary');
  const d = s.data;
  return (
    <Page>
      <PageHeader title="Stocks" description={DESCRIPTION} beside={<Views />} />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Commodity stock" value={d ? fmtNumber(d.commodityStock) : '…'} note={d ? `at ${fmtCount(d.locationsHolding)} locations` : undefined} mono to={`${base}/stock`} />
        <FigureTile label="Movements" value={fmtCount(d?.movements)} to={`${base}/movements`} />
        <FigureTile label="In transit" value={fmtCount(d?.inTransit)} note={d ? `${fmtNumber(d.inTransitQty)} units on the move` : undefined} to={`${base}/movements?stage=transit`} />
        <FigureTile label="Loading orders" value={fmtCount(d?.loadingOrders)} note={d ? `${fmtCount(d.openLoadingOrders)} still open` : undefined} to={`${base}/loading-orders`} />
        <FigureTile label="Produce bought" value={d ? formatMoneyShort(d.purchasesValue) : '…'} note={d ? `${fmtCount(d.purchases)} purchases` : undefined} mono to={`${base}/purchases`} />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Stock by commodity">
          <BarList bars={d?.stockByCommodity.map((a) => ({ label: a.label, count: a.value, to: links.commodities && a.key ? `${links.commodities}/${a.key}/stock` : undefined }))}
                   max={8} otherNoun="commodities" format={fmtNumber} empty="No commodity stock recorded." />
        </ChartPanel>
        <ChartPanel title="Stock by organisation">
          <BarList bars={d?.stockByOrganization.map((a) => ({ label: a.label, count: a.value, to: links.organizations && a.key ? `${links.organizations}/${a.key}` : undefined }))}
                   max={8} otherNoun="organisations" format={fmtNumber} empty="No commodity stock recorded." />
        </ChartPanel>
        <ChartPanel title="Movements by status">
          <BarList bars={d?.movementsByStatus.map((m) => ({ label: label(MOVEMENT_STATUS, m.key), count: m.count, to: `${base}/movements?status=${m.key}` }))} max={10} empty="No stock movements." />
        </ChartPanel>
        <ChartPanel title="Movements by type">
          <BarList bars={d?.movementsByType.map((m) => ({ label: label(MOVEMENT_TYPE, m.key), count: m.count, to: `${base}/movements?type=${m.key}` }))} max={6} empty="No stock movements." />
        </ChartPanel>
        <ChartPanel title="Purchases by kind">
          <BarList bars={d?.purchasesByType.map((m) => ({ label: label(PURCHASE_TYPE, m.key), count: m.count, to: `${base}/purchases?purchaseType=${m.key}` }))} max={4} empty="No produce purchases." />
        </ChartPanel>
      </div>
    </Page>
  );
}

function ListView<T>({ title, path, filterKeys, filters, placeholder, columns, getRowId, onRowClick, empty }: {
  title: string; path: string; filterKeys: string[];
  filters?: (values: Record<string, string>, update: (c: Record<string, string | null>) => void) => ReactNode;
  placeholder: string; columns: ColumnDef<T, any>[]; getRowId: (r: T) => string; onRowClick?: (r: T) => void; empty: string; // eslint-disable-line @typescript-eslint/no-explicit-any
}) {
  const { values, search, page, typed, setTyped, update } = useListState(filterKeys);
  const list = useGet<Paged<T>>(`${path}?${query({ search, ...values, offset: page * 100, limit: 100 })}`);
  const pg = pager(list.data?.total ?? 0, page, 100, (p) => update({ page: p ? String(p) : null }));
  return (
    <Page>
      <PageHeader title="Stocks" description={DESCRIPTION} beside={<Views />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder={placeholder} leftSection={<IconSearch size={15} />} w={250}
                   aria-label={`Search ${title.toLowerCase()}`} rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        {filters?.(values, (c) => update({ ...c, page: null }))}
      </FilterBar>
      <DataTable label={title} data={list.data?.rows ?? []} columns={columns} getRowId={getRowId} loading={list.isLoading} onRowClick={onRowClick}
                 emptyMessage={empty} footer={list.isError ? `Could not load: ${(list.error as Error).message}` : pg.footer} footerRight={pg.footerRight} />
    </Page>
  );
}

function useOptions() {
  return useGet<{ movementStatus: { key: string }[]; movementType: { key: string }[]; loadingStatus: { key: string }[] }>('/stocks/options');
}

interface Position { locationId: number; location?: string; organizationId?: number; organization?: string; district?: string; productType?: string; productId: number; product?: string; quantity: number; updated?: string }
const posCol = createColumnHelper<Position>();

function Positions() {
  const links = useLinks();
  const columns = useMemo(() => [
    posCol.accessor((p) => p.product ?? `Product ${p.productId}`, {
      id: 'product', header: 'Product', meta: { width: '24%' },
      cell: (c) => <div style={{ minWidth: 0 }}><AppLink base={c.row.original.productType === 'COMMODITY' ? links.commodities : undefined} id={c.row.original.productId} strong>{c.getValue()}</AppLink>
        <div style={subText}>{humanize(c.row.original.productType)}</div></div>,
    }),
    posCol.accessor((p) => p.location ?? '–', {
      id: 'loc', header: 'Location · organisation', meta: { width: '38%' },
      cell: (c) => <div style={{ minWidth: 0 }}><AppLink base={links.locations} id={c.row.original.locationId}>{c.getValue()}</AppLink><div style={subText}>{c.row.original.organization ?? ''}</div></div>,
    }),
    posCol.accessor((p) => p.district ?? '–', { id: 'district', header: 'District', meta: { width: '14%' } }),
    posCol.accessor('quantity', { header: 'Quantity', meta: { width: '12%', align: 'right', mono: true }, cell: (c) => fmtNumber(c.getValue()) }),
    posCol.accessor('updated', { header: 'Last change', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [links.commodities, links.locations]);
  return (
    <ListView<Position> title="Stock held" path="/stocks/positions" filterKeys={['productType']} placeholder="Product, location or organisation"
      columns={columns} getRowId={(p) => `${p.locationId}-${p.productType}-${p.productId}`} empty="No stock recorded."
      filters={(v, update) => <Select placeholder="Commodities and inputs" value={v.productType || null} clearable w={200} aria-label="Product type"
                                      data={[{ value: 'COMMODITY', label: 'Commodities only' }, { value: 'INPUT', label: 'Inputs only' }]} onChange={(x) => update({ productType: x })} />} />
  );
}

interface Movement {
  id: number; number?: string; type?: string; status?: string; control?: string; organizationId?: number; organization?: string; contractId?: number;
  contractNumber?: string; productType?: string; product?: string; quantity?: number; uom?: string; unitCost?: number; originId?: number; origin?: string;
  destinationId?: number; destination?: string; loadingOrders: number; created?: string; reviewed?: string; approved?: string;
}
const mCol = createColumnHelper<Movement>();

function Movements() {
  const navigate = useNavigate();
  const base = useBase();
  const opts = useOptions();
  const columns = useMemo(() => [
    mCol.accessor('created', { header: 'Date', meta: { width: '10%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    mCol.accessor((m) => m.number ?? `#${m.id}`, {
      id: 'number', header: 'Movement · type', meta: { width: '20%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b style={{ fontVariantNumeric: 'tabular-nums' }}>{c.getValue()}</b><div style={subText}>{label(MOVEMENT_TYPE, c.row.original.type)}</div></div>,
    }),
    mCol.accessor((m) => m.product ?? '–', { id: 'product', header: 'Product', meta: { width: '14%' } }),
    mCol.accessor((m) => m.origin ?? '–', {
      id: 'route', header: 'From → to', meta: { width: '26%' },
      cell: (c) => <div style={{ minWidth: 0 }}><div style={subText}>{c.getValue()}</div><div style={subText}>→ {c.row.original.destination ?? '–'}</div></div>,
    }),
    mCol.accessor((m) => qty(m.quantity, m.uom), { id: 'qty', header: 'Quantity', meta: { width: '12%', align: 'right', mono: true, nowrap: true } }),
    mCol.accessor((m) => label(MOVEMENT_STATUS, m.status), { id: 'status', header: 'Status', meta: { width: '16%' } }),
  ], []);
  return (
    <ListView<Movement> title="Stock movements" path="/stocks/movements" filterKeys={['type', 'status', 'stage']} placeholder="Number, contract, location or product"
      columns={columns} getRowId={(m) => String(m.id)} onRowClick={(m) => navigate(`${base}/movements/${m.id}`)} empty="No stock movements match."
      filters={(v, update) => <>
        <Select placeholder="Any type" value={v.type || null} clearable w={190} aria-label="Movement type"
                data={(opts.data?.movementType ?? []).map((o) => ({ value: o.key, label: label(MOVEMENT_TYPE, o.key) }))} onChange={(x) => update({ type: x })} />
        <Select placeholder="Any status" value={v.status || null} clearable w={200} aria-label="Status"
                data={(opts.data?.movementStatus ?? []).map((o) => ({ value: o.key, label: label(MOVEMENT_STATUS, o.key) }))} onChange={(x) => update({ status: x })} />
        <Select placeholder="Any stage" value={v.stage || null} clearable w={140} aria-label="Stage" data={[{ value: 'transit', label: 'In transit' }]} onChange={(x) => update({ stage: x })} />
      </>} />
  );
}

interface LoadingOrder {
  id: number; number?: string; transporterId?: number; transporter?: string; vehicleId?: number; driver?: string; driverNrc?: string; toLoad?: number;
  loaded?: number; contractId?: number; contractNumber?: string; movementId?: number; movementNumber?: string; status?: string;
}
const loCol = createColumnHelper<LoadingOrder>();

function useLoadingColumns() {
  const base = useBase();
  const links = useLinks();
  return useMemo(() => [
    loCol.accessor((l) => l.number ?? `#${l.id}`, { id: 'number', header: 'Loading order', meta: { width: '16%', mono: true, nowrap: true }, cell: (c) => <b>{c.getValue()}</b> }),
    loCol.accessor((l) => l.transporter ?? '–', {
      id: 'transporter', header: 'Transporter · driver', meta: { width: '26%' },
      cell: (c) => <div style={{ minWidth: 0 }}><AppLink base={links.organizations} id={c.row.original.transporterId}>{c.getValue()}</AppLink>
        <div style={subText}>{[c.row.original.driver, c.row.original.driverNrc].filter(Boolean).join(' · ')}</div></div>,
    }),
    loCol.accessor((l) => l.movementNumber ?? '–', { id: 'movement', header: 'Movement', meta: { width: '16%', mono: true, nowrap: true },
      cell: (c) => <AppLink base={`${base}/movements`} id={c.row.original.movementId}>{c.getValue()}</AppLink> }),
    loCol.accessor('toLoad', { header: 'To load', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => fmtNumber(c.getValue()) }),
    loCol.accessor('loaded', { header: 'Loaded', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => fmtNumber(c.getValue()) }),
    loCol.accessor((l) => label(MOVEMENT_STATUS, l.status), { id: 'status', header: 'Status', meta: { width: '18%' } }),
  ], [base, links.organizations]);
}

function LoadingOrders() {
  const opts = useOptions();
  const columns = useLoadingColumns();
  return (
    <ListView<LoadingOrder> title="Loading orders" path="/stocks/loading-orders" filterKeys={['status']} placeholder="Number, driver, transporter or contract"
      columns={columns} getRowId={(l) => String(l.id)} empty="No loading orders match."
      filters={(v, update) => <Select placeholder="Any status" value={v.status || null} clearable w={200} aria-label="Status"
                                      data={(opts.data?.loadingStatus ?? []).map((o) => ({ value: o.key, label: label(MOVEMENT_STATUS, o.key) }))} onChange={(x) => update({ status: x })} />} />
  );
}

function MovementRecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const r = useGet<{ movement: Movement; loadingOrders: LoadingOrder[] }>(Number.isFinite(id) ? `/stocks/movements/${id}` : undefined);
  const m = r.data?.movement;
  const loColumns = useLoadingColumns();
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/movements`}>Back to movements</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/movements`} backLabel="Movements" title={m?.number ?? (m ? `Movement ${m.id}` : 'Loading…')}
        status={m && <StatusChip label={label(MOVEMENT_STATUS, m.status)} tone={m.status === 'DELIVERED' || m.status === 'FULFILLED' ? 'good' : 'neutral'} />}
        facts={m && <>{label(MOVEMENT_TYPE, m.type)} · {m.origin ?? '–'} → {m.destination ?? '–'}{m.contractNumber ? <> · contract <AppLink base={links.contracts} id={m.contractId}>{m.contractNumber}</AppLink></> : null}</>}
        figures={<>
          <Figure label="Product" value={m ? m.product ?? '–' : '…'} />
          <Figure label="Quantity" value={m ? qty(m.quantity, m.uom) : '…'} mono />
          <Figure label="Unit cost" value={m ? (m.unitCost ? formatMoney(m.unitCost) : '–') : '…'} mono />
          <Figure label="Loading orders" value={m ? String(m.loadingOrders) : '…'} />
        </>} />
      <RecordTabs base={`${base}/movements/${id}`} tabs={[{ path: '', label: 'Loading orders' }, { path: 'details', label: 'Details' }]} />
      <Routes>
        <Route index element={<DataTable label="Loading orders" data={r.data?.loadingOrders ?? []} columns={loColumns} getRowId={(l) => String(l.id)} loading={r.isLoading}
                                          footer={`${r.data?.loadingOrders.length ?? 0} loading orders`} emptyMessage="No loading orders for this movement." />} />
        <Route path="details" element={m ? <DetailList items={[
          ['Movement', m.number ?? '–', true], ['Type', label(MOVEMENT_TYPE, m.type)], ['Status', label(MOVEMENT_STATUS, m.status)], ['Approval', humanize(m.control)],
          ['Organisation', m.organization ?? '–'], ['Product', m.product ?? '–'], ['Quantity', qty(m.quantity, m.uom), true],
          ['Unit cost', m.unitCost ? formatMoney(m.unitCost) : '–', true],
          ['From', m.origin ? <AppLink base={links.locations} id={m.originId}>{m.origin}</AppLink> : '–'],
          ['To', m.destination ? <AppLink base={links.locations} id={m.destinationId}>{m.destination}</AppLink> : '–'],
          ['Contract', m.contractNumber ?? '–', true], ['Created', formatDate(m.created)], ['Reviewed', formatDate(m.reviewed)], ['Approved', formatDate(m.approved)],
        ]} /> : null} />
      </Routes>
    </Page>
  );
}

interface Purchase { id: number; number?: string; time?: string; purchaseType?: string; farmerId?: number; farmer?: string; locationId?: number; location?: string; commodityId?: number; commodity?: string; quantity: number; uom?: string; value: number; status?: string }
const pCol = createColumnHelper<Purchase>();

function Purchases() {
  const links = useLinks();
  const columns = useMemo(() => [
    pCol.accessor('time', { header: 'Date', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    pCol.accessor((p) => p.number ?? `#${p.id}`, {
      id: 'number', header: 'Purchase · kind', meta: { width: '18%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b style={{ fontVariantNumeric: 'tabular-nums' }}>{c.getValue()}</b><div style={subText}>{label(PURCHASE_TYPE, c.row.original.purchaseType)}</div></div>,
    }),
    pCol.accessor((p) => p.farmer || '–', { id: 'farmer', header: 'Farmer', meta: { width: '18%' }, cell: (c) => <AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink> }),
    pCol.accessor((p) => p.location ?? '–', { id: 'loc', header: 'Delivered to', meta: { width: '17%' } }),
    pCol.accessor((p) => p.commodity ?? '–', {
      id: 'commodity', header: 'Commodity · quantity', meta: { width: '16%' },
      cell: (c) => <div style={{ minWidth: 0 }}>{c.getValue()}<div style={subText}>{qty(c.row.original.quantity, c.row.original.uom)}</div></div>,
    }),
    pCol.accessor('value', { header: 'Value (K)', meta: { width: '10%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    pCol.accessor((p) => humanize(p.status), { id: 'status', header: 'Status', meta: { width: '10%' } }),
  ], [links.farmers]);
  return (
    <ListView<Purchase> title="Produce purchases" path="/stocks/purchases" filterKeys={['purchaseType']} placeholder="Number, farmer, location or commodity"
      columns={columns} getRowId={(p) => String(p.id)} empty="No produce purchases match."
      filters={(v, update) => <Select placeholder="Any kind" value={v.purchaseType || null} clearable w={180} aria-label="Kind of purchase"
                                      data={[{ value: 'ASSET_YIELD', label: 'Yield purchases' }, { value: 'ASSET_CROPPING', label: 'Cropping purchases' }]}
                                      onChange={(x) => update({ purchaseType: x })} />} />
  );
}

function Workbench() {
  return (
    <Page>
      <PageHeader title="Stocks" description="Creating transfers, loading orders and shipments still happens in the legacy Stocks page, shown here." beside={<Views />} />
      <LegacyEmbed url="/restricted/ctm/stock-management/sub_stock_management.jsp" title="Stocks workbench (legacy page)" />
    </Page>
  );
}

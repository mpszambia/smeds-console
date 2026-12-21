import { Anchor, Select, Text, TextInput } from '@mantine/core';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper, type ColumnDef } from '@tanstack/react-table';
import { createContext, useContext, useMemo, type ReactNode } from 'react';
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
  return <StockModeApp mode={MODES.stocks} />;
}

/** Supply Chain (Input Supply): the same views for inputs, plus input orders. */
export function SupplyChainApp() {
  return <StockModeApp mode={MODES.supply} />;
}

/** Logistics (Commodity Trading): vehicles, loading orders and stock in transit. */
export function LogisticsApp() {
  return <StockModeApp mode={MODES.logistics} />;
}

interface Mode {
  key: 'stocks' | 'supply' | 'logistics';
  title: string;
  description: string;
  productType?: 'COMMODITY' | 'INPUT';
  views: { label: string; path: string }[];
  workbench: string;
}

const MODES: Record<Mode['key'], Mode> = {
  stocks: {
    key: 'stocks', title: 'Stocks', productType: 'COMMODITY',
    description: 'Commodity stock held by location, movements between depots and to buyers, loading orders and produce purchases',
    views: [{ label: 'Dashboard', path: '' }, { label: 'Stock', path: 'stock' }, { label: 'Movements', path: 'movements' },
      { label: 'Loading orders', path: 'loading-orders' }, { label: 'Purchases', path: 'purchases' }, { label: 'Workbench', path: 'workbench' }],
    workbench: '/restricted/ctm/stock-management/sub_stock_management.jsp',
  },
  supply: {
    key: 'supply', title: 'Supply Chain', productType: 'INPUT',
    description: 'Input stock held by suppliers, distributors and outlets, input orders and stock movements between them',
    views: [{ label: 'Dashboard', path: '' }, { label: 'Stock', path: 'stock' }, { label: 'Orders', path: 'orders' },
      { label: 'Movements', path: 'movements' }, { label: 'Workbench', path: 'workbench' }],
    workbench: '/restricted/ism/supply-chain/supply_chain.jsp',
  },
  logistics: {
    key: 'logistics', title: 'Logistics',
    description: 'Vehicles, loading orders and stock in transit',
    views: [{ label: 'Dashboard', path: '' }, { label: 'Vehicles', path: 'vehicles' }, { label: 'Loading orders', path: 'loading-orders' },
      { label: 'In transit', path: 'in-transit' }, { label: 'Workbench', path: 'workbench' }],
    workbench: '/restricted/ctm/logistics/sub_logistics.jsp',
  },
};

const ModeContext = createContext<Mode>(MODES.stocks);
const useMode = () => useContext(ModeContext);

function StockModeApp({ mode }: { mode: Mode }) {
  return (
    <ModeContext.Provider value={mode}>
      <Routes>
        <Route index element={mode.key === 'logistics' ? <LogisticsDashboard /> : <Dashboard />} />
        <Route path="stock" element={<Positions />} />
        <Route path="movements" element={<Movements />} />
        <Route path="in-transit" element={<Movements transit />} />
        <Route path="movements/:id/*" element={<MovementRecordPage />} />
        <Route path="loading-orders" element={<LoadingOrders />} />
        <Route path="purchases" element={<Purchases />} />
        <Route path="orders" element={<Orders />} />
        <Route path="orders/:id/*" element={<OrderRecordPage />} />
        <Route path="vehicles" element={<Vehicles />} />
        <Route path="workbench" element={<Workbench />} />
      </Routes>
    </ModeContext.Provider>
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
const unit = (u?: string) => (!u ? '' : /^weight_kg$/i.test(u) ? 'kg' : /^weight_tons?$/i.test(u) ? 'tonnes' : /^unknown$/i.test(u) ? ''
  : /^units?$/i.test(u) ? 'units' : humanize(u).toLowerCase());
const qty = (q?: number, u?: string) => `${fmtNumber(q)} ${unit(u)}`.trim();

function Views() {
  const base = useBase();
  const mode = useMode();
  return <ViewSwitch label={`${mode.title} views`} views={mode.views.map((v) => ({ label: v.label, to: v.path ? `${base}/${v.path}` : base }))} />;
}

function Header({ description }: { description?: string }) {
  const mode = useMode();
  return <PageHeader title={mode.title} description={description ?? mode.description} beside={<Views />} />;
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
  const mode = useMode();
  const s = useGet<Summary>(`/stocks/summary?productType=${mode.productType ?? 'COMMODITY'}`);
  const d = s.data;
  const inputs = mode.productType === 'INPUT';
  const productBase = inputs ? links.inputs : links.commodities;
  return (
    <Page>
      <Header />
      {s.isError && <Text c="red">Could not load the dashboard: {(s.error as Error).message}</Text>}
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label={inputs ? 'Input stock' : 'Commodity stock'} value={d ? fmtNumber(d.commodityStock) : '…'} note={d ? `at ${fmtCount(d.locationsHolding)} locations` : undefined} mono to={`${base}/stock`} />
        <FigureTile label="Movements" value={fmtCount(d?.movements)} to={`${base}/movements`} />
        <FigureTile label="In transit" value={fmtCount(d?.inTransit)} note={d ? `${fmtNumber(d.inTransitQty)} units on the move` : undefined} to={`${base}/movements?stage=transit`} />
        {!inputs && <FigureTile label="Loading orders" value={fmtCount(d?.loadingOrders)} note={d ? `${fmtCount(d.openLoadingOrders)} still open` : undefined} to={`${base}/loading-orders`} />}
        {!inputs && <FigureTile label="Produce bought" value={d ? formatMoneyShort(d.purchasesValue) : '…'} note={d ? `${fmtCount(d.purchases)} purchases` : undefined} mono to={`${base}/purchases`} />}
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title={inputs ? 'Stock by input' : 'Stock by commodity'}>
          <BarList bars={d?.stockByCommodity.map((a) => ({ label: a.label, count: a.value, to: productBase && a.key ? `${productBase}/${a.key}/stock` : undefined }))}
                   max={8} otherNoun={inputs ? 'inputs' : 'commodities'} format={fmtNumber} empty="No stock recorded." />
        </ChartPanel>
        <ChartPanel title="Stock by organisation">
          <BarList bars={d?.stockByOrganization.map((a) => ({ label: a.label, count: a.value, to: links.organizations && a.key ? `${links.organizations}/${a.key}` : undefined }))}
                   max={8} otherNoun="organisations" format={fmtNumber} empty="No stock recorded." />
        </ChartPanel>
        <ChartPanel title="Movements by status">
          <BarList bars={d?.movementsByStatus.map((m) => ({ label: label(MOVEMENT_STATUS, m.key), count: m.count, to: `${base}/movements?status=${m.key}` }))} max={10} empty="No stock movements." />
        </ChartPanel>
        <ChartPanel title="Movements by type">
          <BarList bars={d?.movementsByType.map((m) => ({ label: label(MOVEMENT_TYPE, m.key), count: m.count, to: `${base}/movements?type=${m.key}` }))} max={6} empty="No stock movements." />
        </ChartPanel>
        {!inputs && <ChartPanel title="Purchases by kind">
          <BarList bars={d?.purchasesByType.map((m) => ({ label: label(PURCHASE_TYPE, m.key), count: m.count, to: `${base}/purchases?purchaseType=${m.key}` }))} max={4} empty="No produce purchases." />
        </ChartPanel>}
      </div>
    </Page>
  );
}

function ListView<T>({ title, path, filterKeys, filters, placeholder, columns, getRowId, onRowClick, empty, fixed }: {
  title: string; path: string; filterKeys: string[]; fixed?: Record<string, string | undefined>;
  filters?: (values: Record<string, string>, update: (c: Record<string, string | null>) => void) => ReactNode;
  placeholder: string; columns: ColumnDef<T, any>[]; getRowId: (r: T) => string; onRowClick?: (r: T) => void; empty: string; // eslint-disable-line @typescript-eslint/no-explicit-any
}) {
  const { values, search, page, typed, setTyped, update } = useListState(filterKeys);
  const list = useGet<Paged<T>>(`${path}?${query({ search, ...values, ...fixed, offset: page * 100, limit: 100 })}`);
  const pg = pager(list.data?.total ?? 0, page, 100, (p) => update({ page: p ? String(p) : null }));
  return (
    <Page>
      <Header />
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
  const mode = useMode();
  const columns = useMemo(() => [
    posCol.accessor((p) => p.product ?? `Product ${p.productId}`, {
      id: 'product', header: 'Product', meta: { width: '24%' },
      cell: (c) => <div style={{ minWidth: 0 }}><AppLink base={c.row.original.productType === 'COMMODITY' ? links.commodities : links.inputs} id={c.row.original.productId} strong>{c.getValue()}</AppLink>
        <div style={subText}>{humanize(c.row.original.productType)}</div></div>,
    }),
    posCol.accessor((p) => p.location ?? '–', {
      id: 'loc', header: 'Location · organisation', meta: { width: '38%' },
      cell: (c) => <div style={{ minWidth: 0 }}><AppLink base={links.locations} id={c.row.original.locationId}>{c.getValue()}</AppLink><div style={subText}>{c.row.original.organization ?? ''}</div></div>,
    }),
    posCol.accessor((p) => p.district ?? '–', { id: 'district', header: 'District', meta: { width: '14%' } }),
    posCol.accessor('quantity', { header: 'Quantity', meta: { width: '12%', align: 'right', mono: true }, cell: (c) => fmtNumber(c.getValue()) }),
    posCol.accessor('updated', { header: 'Last change', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [links.commodities, links.inputs, links.locations]);
  return (
    <ListView<Position> title="Stock held" path="/stocks/positions" filterKeys={[]} fixed={{ productType: mode.productType }} placeholder="Product, location or organisation"
      columns={columns} getRowId={(p) => `${p.locationId}-${p.productType}-${p.productId}`} empty="No stock recorded." />
  );
}

interface Movement {
  id: number; number?: string; type?: string; status?: string; control?: string; organizationId?: number; organization?: string; contractId?: number;
  contractNumber?: string; productType?: string; product?: string; quantity?: number; uom?: string; unitCost?: number; originId?: number; origin?: string;
  destinationId?: number; destination?: string; loadingOrders: number; created?: string; reviewed?: string; approved?: string;
}
const mCol = createColumnHelper<Movement>();

function Movements({ transit }: { transit?: boolean }) {
  const navigate = useNavigate();
  const base = useBase();
  const mode = useMode();
  const opts = useOptions();
  const columns = useMemo(() => [
    mCol.accessor('created', { header: 'Date', meta: { width: '10%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    mCol.accessor((m) => m.number ?? `#${m.id}`, {
      id: 'number', header: 'Movement · type', meta: { width: '20%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b style={{ fontVariantNumeric: 'tabular-nums', whiteSpace: 'nowrap' }}>{c.getValue()}</b><div style={subText}>{label(MOVEMENT_TYPE, c.row.original.type)}</div></div>,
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
    <ListView<Movement> title={transit ? 'Stock in transit' : 'Stock movements'} path="/stocks/movements" filterKeys={transit ? ['type'] : ['type', 'status', 'stage']}
      fixed={{ productType: mode.productType, stage: transit ? 'transit' : undefined }} placeholder="Number, contract, location or product"
      columns={columns} getRowId={(m) => String(m.id)} onRowClick={(m) => navigate(`${base}/movements/${m.id}`)} empty="No stock movements match."
      filters={(v, update) => <>
        <Select placeholder="Any type" value={v.type || null} clearable w={190} aria-label="Movement type"
                data={(opts.data?.movementType ?? []).map((o) => ({ value: o.key, label: label(MOVEMENT_TYPE, o.key) }))} onChange={(x) => update({ type: x })} />
        {!transit && <Select placeholder="Any status" value={v.status || null} clearable w={200} aria-label="Status"
                data={(opts.data?.movementStatus ?? []).map((o) => ({ value: o.key, label: label(MOVEMENT_STATUS, o.key) }))} onChange={(x) => update({ status: x })} />}
        {!transit && <Select placeholder="Any stage" value={v.stage || null} clearable w={140} aria-label="Stage" data={[{ value: 'transit', label: 'In transit' }]} onChange={(x) => update({ stage: x })} />}
      </>} />
  );
}

interface LoadingOrder {
  id: number; number?: string; transporterId?: number; transporter?: string; vehicleId?: number; plate?: string; driver?: string; driverNrc?: string; toLoad?: number;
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
        <div style={subText}>{[c.row.original.plate, c.row.original.driver].filter(Boolean).join(' · ')}</div></div>,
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
    <ListView<LoadingOrder> title="Loading orders" path="/stocks/loading-orders" filterKeys={['status', 'vehicle']} placeholder="Number, driver, transporter or contract"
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
  const mode = useMode();
  return (
    <Page>
      <Header description={`Creating and changing ${mode.title.toLowerCase()} records still happens in the legacy page, shown here.`} />
      <LegacyEmbed url={mode.workbench} title={`${mode.title} workbench (legacy page)`} />
    </Page>
  );
}

// ---------- Supply Chain: input orders ----------

const ORDER_STATUS: Record<string, string> = {
  GENERATED: 'Generated', NEW: 'New', REQUEST_PLACED: 'Request placed', IN_PROCESS: 'In process', REQUEST_APPROVED: 'Request approved',
  STOCK_MOVEMENT_PLACED: 'Stock movement placed', COMPLETED: 'Completed', FAILED: 'Failed', UNKNOWN: 'Unknown',
};

interface Order {
  id: number; number?: string; status?: string; control?: string; contractId?: number; contractNumber?: string; sourceId?: number; source?: string;
  destinationId?: number; destination?: string; movementId?: number; movementNumber?: string; items: number; value: number; orderedBy?: string;
  device?: string; created?: string;
}
const oCol = createColumnHelper<Order>();

function Orders() {
  const navigate = useNavigate();
  const base = useBase();
  const columns = useMemo(() => [
    oCol.accessor('created', { header: 'Date', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    oCol.accessor((o) => o.number ?? `#${o.id}`, { id: 'number', header: 'Order', meta: { width: '16%', mono: true, nowrap: true }, cell: (c) => <b>{c.getValue()}</b> }),
    oCol.accessor((o) => o.source ?? '–', {
      id: 'route', header: 'From → to', meta: { width: '33%' },
      cell: (c) => <div style={{ minWidth: 0 }}><div style={subText}>{c.getValue()}</div><div style={subText}>→ {c.row.original.destination ?? '–'}</div></div>,
    }),
    oCol.accessor('items', { header: 'Items', meta: { width: '8%', align: 'right' } }),
    oCol.accessor('value', { header: 'Value (K)', meta: { width: '13%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    oCol.accessor((o) => label(ORDER_STATUS, o.status), { id: 'status', header: 'Status', meta: { width: '17%' } }),
  ], []);
  return (
    <ListView<Order> title="Input orders" path="/stocks/orders" filterKeys={['status']} placeholder="Order, location or contract"
      columns={columns} getRowId={(o) => String(o.id)} onRowClick={(o) => navigate(`${base}/orders/${o.id}`)} empty="No input orders match."
      filters={(v, update) => <Select placeholder="Any status" value={v.status || null} clearable w={200} aria-label="Status"
                                      data={Object.entries(ORDER_STATUS).filter(([k]) => k !== 'UNKNOWN').map(([value, l]) => ({ value, label: l }))}
                                      onChange={(x) => update({ status: x })} />} />
  );
}

interface OrderItem { id: number; product?: string; productType?: string; quantity?: number; price?: number; value?: number; status?: string }
const oiCol = createColumnHelper<OrderItem>();

function OrderRecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const links = useLinks();
  const r = useGet<{ order: Order; items: OrderItem[] }>(Number.isFinite(id) ? `/stocks/orders/${id}` : undefined);
  const o = r.data?.order;
  const columns = useMemo(() => [
    oiCol.accessor((i) => i.product ?? '–', { id: 'product', header: 'Product', meta: { width: '40%' }, cell: (c) => <b>{c.getValue()}</b> }),
    oiCol.accessor('quantity', { header: 'Quantity', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => fmtNumber(c.getValue()) }),
    oiCol.accessor('price', { header: 'Price (K)', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    oiCol.accessor('value', { header: 'Value (K)', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    oiCol.accessor((i) => humanize(i.status), { id: 'status', header: 'Status', meta: { width: '16%' } }),
  ], []);
  if (r.isError) return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/orders`}>Back to orders</Anchor></Text></Page>;
  return (
    <Page>
      <RecordHeader backTo={`${base}/orders`} backLabel="Orders" title={o?.number ?? (o ? `Order ${o.id}` : 'Loading…')}
        status={o && <StatusChip label={label(ORDER_STATUS, o.status)} tone={o.status === 'COMPLETED' ? 'good' : 'neutral'} />}
        facts={o && <><AppLink base={links.locations} id={o.sourceId}>{o.source ?? '–'}</AppLink> → <AppLink base={links.locations} id={o.destinationId}>{o.destination ?? '–'}</AppLink>
          {o.movementId ? <> · movement <AppLink base={`${base}/movements`} id={o.movementId}>{o.movementNumber ?? 'movement'}</AppLink></> : null}</>}
        figures={<>
          <Figure label="Items" value={o ? String(o.items) : '…'} />
          <Figure label="Value" value={o ? formatMoney(o.value) : '…'} mono />
          <Figure label="Ordered by" value={o ? o.orderedBy || '–' : '…'} />
          <Figure label="Ordered" value={o ? formatDate(o.created) : '…'} />
        </>} />
      <DataTable label="Order items" data={r.data?.items ?? []} columns={columns} getRowId={(i) => String(i.id)} loading={r.isLoading}
                 footer={`${r.data?.items.length ?? 0} items`} emptyMessage="This order has no items." />
    </Page>
  );
}

// ---------- Logistics ----------

interface Vehicle {
  id: number; plate?: string; type?: string; contact?: string; description?: string; tare?: number; gross?: number; committed: boolean;
  organizationId?: number; organization?: string; loadingOrders: number; openLoadingOrders: number; registered?: string;
}
const vCol = createColumnHelper<Vehicle>();

function useVehicleColumns() {
  const links = useLinks();
  return useMemo(() => [
    vCol.accessor((v) => v.plate ?? `Vehicle ${v.id}`, {
      id: 'plate', header: 'Vehicle · type', meta: { width: '20%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b style={{ fontVariantNumeric: 'tabular-nums' }}>{c.getValue()}</b><div style={subText}>{humanize(c.row.original.type)}</div></div>,
    }),
    vCol.accessor((v) => v.organization ?? '–', { id: 'org', header: 'Owner', meta: { width: '28%' }, cell: (c) => <AppLink base={links.organizations} id={c.row.original.organizationId}>{c.getValue()}</AppLink> }),
    vCol.accessor((v) => v.contact ?? '–', { id: 'contact', header: 'Contact', meta: { width: '16%' } }),
    vCol.accessor('gross', { header: 'Gross weight', meta: { width: '12%', align: 'right', mono: true }, cell: (c) => fmtNumber(c.getValue()) }),
    vCol.accessor('loadingOrders', { header: 'Loading orders', meta: { width: '12%', align: 'right' } }),
    vCol.accessor('openLoadingOrders', { header: 'Open', meta: { width: '8%', align: 'right' } }),
  ], [links.organizations]);
}

function Vehicles() {
  const q = useGet<Vehicle[]>('/stocks/vehicles');
  const navigate = useNavigate();
  const base = useBase();
  const columns = useVehicleColumns();
  return (
    <Page>
      <Header />
      <DataTable label="Registered vehicles" isActive={(v) => v.openLoadingOrders > 0 || v.committed} data={q.data ?? []} columns={columns} getRowId={(v) => String(v.id)}
                 loading={q.isLoading} onRowClick={(v) => navigate(`${base}/loading-orders?vehicle=${v.id}`)}
                 footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} vehicles · green: committed or with an open loading order · click a vehicle for its loading orders`}
                 emptyMessage="No vehicles registered." />
    </Page>
  );
}

function LogisticsDashboard() {
  const base = useBase();
  const vehicles = useGet<Vehicle[]>('/stocks/vehicles');
  const s = useGet<Summary>('/stocks/summary?productType=ALL');
  const d = s.data;
  const v = vehicles.data ?? [];
  const byOwner = useMemo(() => {
    const m = new Map<string, number>();
    v.forEach((x) => m.set(x.organization ?? 'Unknown owner', (m.get(x.organization ?? 'Unknown owner') ?? 0) + 1));
    return [...m.entries()].sort((a, b) => b[1] - a[1]).map(([label, count]) => ({ label, count }));
  }, [v]);
  return (
    <Page>
      <Header />
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(128px, 1fr))', gap: 12 }}>
        <FigureTile label="Vehicles" value={vehicles.data ? fmtCount(v.length) : '…'} note={vehicles.data ? `${fmtCount(v.filter((x) => x.openLoadingOrders > 0).length)} with open loading orders` : undefined} to={`${base}/vehicles`} />
        <FigureTile label="Loading orders" value={fmtCount(d?.loadingOrders)} note={d ? `${fmtCount(d.openLoadingOrders)} still open` : undefined} to={`${base}/loading-orders`} />
        <FigureTile label="In transit" value={fmtCount(d?.inTransit)} note={d ? `${fmtNumber(d.inTransitQty)} units on the move` : undefined} to={`${base}/in-transit`} />
      </div>
      <div style={{ flex: '0 0 auto', display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))', gap: 12 }}>
        <ChartPanel title="Vehicles by owner">
          <BarList bars={vehicles.data ? byOwner : undefined} max={8} otherNoun="owners" empty="No vehicles registered." />
        </ChartPanel>
        <ChartPanel title="Movements by status">
          <BarList bars={d?.movementsByStatus.map((m) => ({ label: label(MOVEMENT_STATUS, m.key), count: m.count }))} max={10} empty="No stock movements." />
        </ChartPanel>
      </div>
    </Page>
  );
}

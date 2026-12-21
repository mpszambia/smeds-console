import { Anchor, Paper, Text } from '@mantine/core';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo } from 'react';
import { Link, NavLink, Route, Routes, useParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { Page, PageHeader } from '@/components/Page';
import { StatusChip } from '@/components/StatusChip';
import { formatDate, formatMoney, formatMoneyShort } from '@/lib/format';
import { useFarmers, useProducts, usePurchases, useRetailer, type Farmer, type Outlet, type Product, type Purchase, type RetailerRecord } from './api';
import { ActiveChip, mono, useBase } from './shared';

const TABS = [
  { path: '', label: 'Details' },
  { path: 'farmers', label: 'Beneficiaries' },
  { path: 'products', label: 'Products' },
  { path: 'purchases', label: 'Commodity purchases' },
];

/** One SME retailer: summary header, figures, and a tab per view (each with its own address). */
export function RecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const r = useRetailer(Number.isFinite(id) ? id : undefined);
  const d = r.data;

  if (r.isError) {
    return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  }
  const main = d?.outlets[0];

  return (
    <Page>
      <Paper withBorder p="sm" px="md" style={{ flex: '0 0 auto', display: 'flex', flexDirection: 'column', gap: 10 }}>
        <PageHeader
          back={<Anchor component={Link} to={`${base}/list`} fz={13} c="dimmed">‹ SME Retailers</Anchor>}
          title={d?.name ?? 'Loading…'}
          beside={d && <ActiveChip active={d.active} />}
        />
        {d && (
          <Text fz={12.5} c="dimmed" mt={-6}>
            {d.code && <span style={mono}>{d.code} · </span>}SME retailer
            {main ? ` · ${[main.town, main.district].filter(Boolean).join(', ')}` : ''}
            {d.contact ? ` · Contact: ${d.contact}` : ''}
          </Text>
        )}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, minmax(0, 1fr))', gap: 10 }}>
          <Figure label="Beneficiaries served" value={d ? String(d.figures.farmersServed) : '…'} />
          <Figure label="Products sold" value={d ? String(d.figures.productsSold) : '…'} />
          <Figure label="Sales, all time" value={d ? formatMoneyShort(d.figures.salesValue) : '…'} mono />
          <Figure label="Last sale" value={d ? formatDate(d.figures.lastSale) : '…'} />
        </div>
      </Paper>

      <nav aria-label="Record views" style={{ flex: '0 0 auto', display: 'flex', gap: 4, borderBottom: '1px solid #DDE2E5' }}>
        {TABS.map((t) => (
          <NavLink key={t.path} to={`${base}/${id}${t.path ? `/${t.path}` : ''}`} end
                   style={({ isActive }) => ({ padding: '7px 14px', textDecoration: 'none', fontSize: 14,
                     color: isActive ? '#A3101E' : '#5B6770', fontWeight: isActive ? 600 : 400,
                     borderBottom: `2px solid ${isActive ? '#D40924' : 'transparent'}` })}>
            {t.label}
          </NavLink>
        ))}
      </nav>

      <Routes>
        <Route index element={d ? <Details d={d} /> : null} />
        <Route path="farmers" element={<Farmers id={id} />} />
        <Route path="products" element={<Products id={id} />} />
        <Route path="purchases" element={<Purchases id={id} />} />
      </Routes>
    </Page>
  );
}

function Figure({ label, value, mono: m }: { label: string; value: string; mono?: boolean }) {
  return (
    <div style={{ background: '#F8FAFB', borderRadius: 8, padding: '5px 10px', minWidth: 0 }}>
      <Text fz={12} c="dimmed" truncate>{label}</Text>
      <Text fz={16} fw={700} lh={1.3} truncate style={m ? mono : undefined}>{value}</Text>
    </div>
  );
}

const outletCol = createColumnHelper<Outlet>();

function Details({ d }: { d: RetailerRecord }) {
  const columns = useMemo(() => [
    outletCol.accessor('name', { header: 'Outlet', meta: { width: '28%' }, cell: (c) => <b>{c.getValue()}</b> }),
    outletCol.accessor((o) => (o.type ?? '').replace(/_/g, ' ').toLowerCase().replace(/^\w/, (x) => x.toUpperCase()) || '–', { id: 'type', header: 'Type', meta: { width: '16%' } }),
    outletCol.accessor((o) => o.town ?? '–', { id: 'town', header: 'Town', meta: { width: '16%' } }),
    outletCol.accessor((o) => o.district ?? '–', { id: 'district', header: 'District', meta: { width: '16%' } }),
    outletCol.accessor((o) => o.street ?? '–', { id: 'street', header: 'Street', meta: { width: '14%' } }),
  ], []);
  return (
    <>
      <Paper withBorder p="sm" px="md" style={{ flex: '0 0 auto' }}>
        <dl style={{ margin: 0, display: 'grid', gridTemplateColumns: '170px 1fr 170px 1fr', gap: '6px 16px', fontSize: 13.5 }}>
          <dt style={{ color: '#5B6770' }}>Point of contact</dt><dd style={{ margin: 0 }}>{d.contact ?? '–'}</dd>
          <dt style={{ color: '#5B6770' }}>Phone</dt><dd style={{ margin: 0, ...mono }}>{d.contactPhone ?? '–'}</dd>
          <dt style={{ color: '#5B6770' }}>Email</dt><dd style={{ margin: 0 }}>{d.contactEmail ?? '–'}</dd>
          <dt style={{ color: '#5B6770' }}>Company registration</dt><dd style={{ margin: 0, ...mono }}>{d.companyRegistration ?? '–'}</dd>
          <dt style={{ color: '#5B6770' }}>Onboarded</dt><dd style={{ margin: 0 }}>{formatDate(d.onboarded)}</dd>
          <dt style={{ color: '#5B6770' }}>Short name</dt><dd style={{ margin: 0 }}>{d.shortName ?? '–'}</dd>
        </dl>
      </Paper>
      <DataTable label="Outlets" isActive={(r) => r.active} data={d.outlets} columns={columns} getRowId={(o) => String(o.id)}
                 footer={`${d.outlets.length} outlet${d.outlets.length === 1 ? '' : 's'}`} emptyMessage="No outlets registered." />
    </>
  );
}

const farmerCol = createColumnHelper<Farmer>();

function Farmers({ id }: { id: number }) {
  const q = useFarmers(id);
  const columns = useMemo(() => [
    farmerCol.accessor('name', { header: 'Beneficiary', meta: { width: '26%' }, cell: (c) => <b>{c.getValue()}</b> }),
    farmerCol.accessor((f) => f.nrc ?? '–', { id: 'nrc', header: 'NRC', meta: { width: '14%', mono: true } }),
    farmerCol.accessor((f) => f.town ?? '–', { id: 'town', header: 'Town', meta: { width: '16%' } }),
    farmerCol.accessor('purchases', { header: 'Purchases', meta: { width: '11%', align: 'right' } }),
    farmerCol.accessor('value', { header: 'Value (K)', meta: { width: '16%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    farmerCol.accessor('lastPurchase', { header: 'Last purchase', meta: { width: '17%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  return (
    <DataTable label="Beneficiaries served" data={q.data ?? []} columns={columns} getRowId={(f) => String(f.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} beneficiaries have bought at this retailer's outlets`}
               emptyMessage="No beneficiary has bought at this retailer's outlets yet." />
  );
}

const productCol = createColumnHelper<Product>();

const purchaseCol = createColumnHelper<Purchase>();
const PURCHASE_TYPE: Record<string, string> = { ASSET_YIELD: 'Yield purchase', ASSET_CROPPING: 'Cropping purchase' };

function Purchases({ id }: { id: number }) {
  const q = usePurchases(id);
  const columns = useMemo(() => [
    purchaseCol.accessor((p) => p.number ?? String(p.id), { id: 'number', header: 'Purchase · date', meta: { width: '18%' },
      cell: (c) => <div style={{ minWidth: 0 }}><b style={mono}>{c.getValue()}</b><div style={{ fontSize: 11.5, color: '#5B6770' }}>{formatDate(c.row.original.time)}</div></div> }),
    purchaseCol.accessor((p) => p.farmer || '–', { id: 'farmer', header: 'Beneficiary · NRC', meta: { width: '24%' },
      cell: (c) => <div style={{ minWidth: 0 }}>{c.getValue()}<div style={{ fontSize: 11.5, color: '#5B6770' }}>{c.row.original.nrc ?? ''}</div></div> }),
    purchaseCol.accessor((p) => p.commodity ?? '–', { id: 'commodity', header: 'Commodity', meta: { width: '14%' } }),
    purchaseCol.accessor((p) => p.location ?? '–', { id: 'location', header: 'Outlet', meta: { width: '16%' } }),
    purchaseCol.accessor((p) => p.quantity, { id: 'qty', header: 'Quantity', meta: { width: '12%', align: 'right' },
      cell: (c) => (c.getValue() == null ? '–' : `${Number(c.getValue()).toLocaleString('en-GB')} ${c.row.original.uom ?? ''}`.trim()) }),
    purchaseCol.accessor((p) => p.value, { id: 'value', header: 'Value (K)', meta: { width: '12%', align: 'right', mono: true },
      cell: (c) => (c.getValue() == null ? '–' : formatMoney(c.getValue() as number, false)) }),
  ], []);
  return (
    <DataTable label="Commodity purchases" data={q.data ?? []} columns={columns} getRowId={(p) => String(p.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}`
                 : `${q.data?.length ?? 0} purchases at this retailer's outlets${(q.data?.length ?? 0) >= 1000 ? ' (latest 1,000)' : ''}${
                   q.data?.some((p) => p.purchaseType) ? ` · ${[...new Set(q.data.map((p) => PURCHASE_TYPE[p.purchaseType ?? ''] ?? '').filter(Boolean))].join(', ')}` : ''}`}
               emptyMessage="No produce bought at this retailer's outlets." />
  );
}

function Products({ id }: { id: number }) {
  const q = useProducts(id);
  const columns = useMemo(() => [
    productCol.accessor('name', { header: 'Product', meta: { width: '34%' }, cell: (c) => <b>{c.getValue()}</b> }),
    productCol.accessor((p) => p.productType ?? '–', { id: 'type', header: 'Type', meta: { width: '14%' }, cell: (c) => <StatusChip label={c.getValue()} tone="neutral" /> }),
    productCol.accessor('quantity', { header: 'Quantity sold', meta: { width: '14%', align: 'right' }, cell: (c) => Number(c.getValue()).toLocaleString('en-GB') }),
    productCol.accessor('value', { header: 'Value (K)', meta: { width: '18%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    productCol.accessor('lastSold', { header: 'Last sold', meta: { width: '20%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  return (
    <DataTable label="Products sold" data={q.data ?? []} columns={columns} getRowId={(p) => `${p.productType}-${p.productId}`} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} products sold at this retailer's outlets`}
               emptyMessage="No sales recorded at this retailer's outlets yet." />
  );
}


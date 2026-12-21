import { Anchor, Button, Group, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo, useState, type ReactNode } from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { ActionIcon, Button as MButton } from '@mantine/core';
import { IconPencil } from '@tabler/icons-react';
import { FormDialog } from '@/components/FormDialog';
import { FilterBar, Page } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { formatDate, formatDateTime, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import { useAppPath } from '@/shell/appLinks';
import {
  useCommodity, useContracts, usePurchases, useSchemes, useStock, useTraders,
  type CommodityRecord, type ContractLink, type Purchase, type SchemeLink, type StockRow, type Trader,
} from './api';
import { ActiveChip, PURCHASE_STATUS, priceRange, quantity, useBase } from './shared';

/** A link into another application, or plain text when the user doesn't have that application. */
function AppLink({ base, id, children }: { base?: string; id?: number; children: ReactNode }) {
  if (!base || id === undefined || id === null) return <>{children}</>;
  return <Anchor component={Link} to={`${base}/${id}`} c="dark.8" underline="hover">{children}</Anchor>;
}

function useLinks() {
  const module = useParams().module;
  return {
    organizations: useAppPath('organizations', module),
    locations: useAppPath('locations', module),
    farmers: useAppPath('farmers', module),
    contracts: useAppPath('contracts', module),
    schemes: useAppPath('schemes', module),
  };
}

/** One commodity: header, then its views. */
export function RecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const r = useCommodity(Number.isFinite(id) ? id : undefined);
  const d = r.data;

  if (r.isError) {
    return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  }

  const tabs = [
    { path: '', label: 'Details' },
    { path: 'traders', label: 'Traders' },
    { path: 'stock', label: 'Stock' },
    { path: 'purchases', label: 'Purchases' },
    { path: 'contracts', label: 'Contracts' },
    { path: 'schemes', label: 'Schemes' },
  ];

  return (
    <Page>
      <RecordHeader
        backTo={`${base}/list`} backLabel="Commodities"
        title={d?.name ?? 'Loading…'}
        status={d && <ActiveChip active={d.active} />}
        actions={d && <FormDialog mode="edit" title={`Edit ${d.name}`} path={`/commodities/${id}`}
                                  fields={[{ name: 'commodityName', label: 'Name', required: true }, { name: 'commodityCode', label: 'Code', required: true }, { name: 'commodityDescription', label: 'Description', kind: 'textarea' },
                                           { name: 'batchedInspection', label: 'Inspected in batches', kind: 'switch' }, { name: 'active', label: 'Active', kind: 'switch' }]}
                                  initial={{ commodityName: d.name, commodityCode: d.code ?? '', commodityDescription: d.description ?? '', batchedInspection: d.batchedInspection, active: d.active }} />}
        facts={d && <>{d.code ? <>Code {d.code} · </> : null}Catalogue price {priceRange(d.minPrice, d.maxPrice)} · since {formatDate(d.created)}</>}
        figures={<>
          <Figure label="Traders" value={d ? String(d.figures.traders) : '…'} />
          <Figure label="Stock" value={d ? quantity(d.figures.stock) : '…'} mono />
          <Figure label="Produce bought" value={d ? formatMoneyShort(d.figures.valueBought) : '…'} mono />
          <Figure label="Beneficiaries selling" value={d ? d.figures.farmers.toLocaleString('en-GB') : '…'} />
          <Figure label="Last purchase" value={d ? formatDate(d.figures.lastPurchase) : '…'} />
        </>}
      />
      <RecordTabs base={`${base}/${id}`} tabs={tabs} />

      <Routes>
        <Route index element={d ? <Details d={d} /> : null} />
        <Route path="traders" element={<Traders id={id} />} />
        <Route path="stock" element={<Stock id={id} />} />
        <Route path="purchases" element={<Purchases id={id} />} />
        <Route path="contracts" element={<Contracts id={id} />} />
        <Route path="schemes" element={<Schemes id={id} />} />
      </Routes>
    </Page>
  );
}

function Details({ d }: { d: CommodityRecord }) {
  return (
    <DetailList items={[
      ['Commodity', d.name],
      ['Description', d.description || '–'],
      ['Catalogue price', priceRange(d.minPrice, d.maxPrice), true],
      ['Traders listing it', String(d.figures.traders)],
      ['Stock held', quantity(d.figures.stock), true],
      ['Purchases', d.figures.purchases.toLocaleString('en-GB')],
      ['Quantity bought', quantity(d.figures.quantityBought, d.figures.uom), true],
      ['Value bought', formatMoney(d.figures.valueBought), true],
      ['Contracts', String(d.figures.contracts)],
      ['Schemes', String(d.figures.schemes)],
      ['Inspection', d.batchedInspection ? 'In batches' : 'Each delivery'],
      ['Added', formatDate(d.created)],
      ['Status', d.active ? 'Active' : 'Inactive'],
    ]} />
  );
}

const traderCol = createColumnHelper<Trader>();

function Traders({ id }: { id: number }) {
  const q = useTraders(id);
  const links = useLinks();
  const columns = useMemo(() => [
    traderCol.accessor((t) => t.organization ?? '–', {
      id: 'org', header: 'Trader', meta: { width: '34%' },
      cell: (c) => <b><AppLink base={links.organizations} id={c.row.original.organizationId}>{c.getValue()}</AppLink></b>,
    }),
    traderCol.accessor((t) => humanize(t.organizationType), { id: 'type', header: 'Organisation type', meta: { width: '18%' } }),
    traderCol.accessor('price', { header: 'Catalogue price (K)', meta: { width: '16%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    traderCol.accessor('stock', { header: 'Stock held', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => quantity(c.getValue()) }),
    traderCol.accessor('listed', { header: 'Listed', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    traderCol.display({
      id: 'edit', header: '', meta: { width: '5%' },
      cell: (c) => <FormDialog mode="edit" title={`Listing: ${c.row.original.organization ?? ''}`} path={`/commodities/catalog/${c.row.original.id}`}
                               fields={[{ name: 'catalogPrice', label: 'Catalogue price', kind: 'money', required: true }, { name: 'active', label: 'Listed (active)', kind: 'switch' }]}
                               initial={{ catalogPrice: c.row.original.price ?? '', active: c.row.original.active }}
                               trigger={(open) => <ActionIcon variant="subtle" color="gray" size="sm" onClick={(e) => { e.stopPropagation(); open(); }} aria-label="Change listing"><IconPencil size={14} /></ActionIcon>} />,
    }),
  ], [links.organizations]);
  return (
    <>
    <FilterBar>
      <FormDialog mode="create" title="List for a trader" path={`/commodities/${id}/traders`} submitLabel="List"
                  fields={[{ name: 'organizationId', label: 'Trader', kind: 'select', options: 'organizations', required: true },
                           { name: 'price', label: 'Catalogue price', kind: 'money', required: true }]}
                  trigger={(open) => <MButton size="compact-sm" variant="light" color="navy.8" onClick={open}>List for a trader</MButton>} />
    </FilterBar>
    <DataTable label="Traders" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(t) => String(t.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} traders · stock is held at the trader's own locations`}
               emptyMessage="No trader lists this commodity in the catalogue." />
    </>
  );
}

const stockCol = createColumnHelper<StockRow>();

function Stock({ id }: { id: number }) {
  const q = useStock(id);
  const links = useLinks();
  const total = (q.data ?? []).reduce((s, r) => s + Number(r.quantity), 0);
  const columns = useMemo(() => [
    stockCol.accessor((s) => s.location ?? `Location ${s.locationId}`, {
      id: 'loc', header: 'Location', meta: { width: '28%' },
      cell: (c) => <b><AppLink base={links.locations} id={c.row.original.locationId}>{c.getValue()}</AppLink></b>,
    }),
    stockCol.accessor((s) => s.organization ?? '–', {
      id: 'org', header: 'Organisation', meta: { width: '26%' },
      cell: (c) => <AppLink base={links.organizations} id={c.row.original.organizationId}>{c.getValue()}</AppLink>,
    }),
    stockCol.accessor((s) => s.district ?? s.town ?? '–', { id: 'district', header: 'District', meta: { width: '16%' } }),
    stockCol.accessor('quantity', { header: 'Quantity', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => quantity(c.getValue()) }),
    stockCol.accessor('updated', { header: 'Last change', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [links.locations, links.organizations]);
  return (
    <DataTable label="Stock by location" data={q.data ?? []} columns={columns} getRowId={(s) => String(s.locationId)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} locations · ${quantity(total)} in total`}
               emptyMessage="No stock of this commodity is recorded at any location." />
  );
}

const purchaseCol = createColumnHelper<Purchase>();

function Purchases({ id }: { id: number }) {
  const [typed, setTyped] = useState('');
  const [search] = useDebouncedValue(typed, 350);
  const [page, setPage] = useState(0);
  const q = usePurchases(id, search, page * 100);
  const links = useLinks();
  const columns = useMemo(() => [
    purchaseCol.accessor('time', { header: 'Date', meta: { width: '11%', nowrap: true }, cell: (c) => <span title={formatDateTime(c.getValue())}>{formatDate(c.getValue())}</span> }),
    purchaseCol.accessor((p) => p.number ?? '–', { id: 'number', header: 'Number', meta: { width: '14%', mono: true, nowrap: true } }),
    purchaseCol.accessor((p) => p.farmer || '–', {
      id: 'farmer', header: 'Beneficiary', meta: { width: '15%' },
      cell: (c) => <AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink>,
    }),
    purchaseCol.accessor((p) => p.buyer ?? '–', {
      id: 'buyer', header: 'Buyer · delivered to', meta: { width: '28%' },
      cell: (c) => (
        <div>
          <AppLink base={links.organizations} id={c.row.original.buyerId}>{c.getValue()}</AppLink>
          {c.row.original.location && (
            <div style={{ fontSize: 11.5, color: '#5B6770' }}>
              <AppLink base={links.locations} id={c.row.original.locationId}>{c.row.original.location}</AppLink>
            </div>
          )}
        </div>
      ),
    }),
    purchaseCol.accessor((p) => quantity(p.quantity, p.uom), { id: 'qty', header: 'Quantity', meta: { width: '9%', align: 'right', mono: true, nowrap: true } }),
    purchaseCol.accessor('value', { header: 'Value (K)', meta: { width: '9%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    purchaseCol.accessor((p) => (p.status ? PURCHASE_STATUS[p.status] ?? humanize(p.status) : '–'), { id: 'status', header: 'Status', meta: { width: '12%' } }),
  ], [links.farmers, links.organizations, links.locations]);
  const total = q.data?.total ?? 0;
  const to = Math.min(total, (page + 1) * 100);
  return (
    <>
      <FilterBar>
        <TextInput value={typed} onChange={(e) => { setTyped(e.currentTarget.value); setPage(0); }} placeholder="Number, beneficiary, buyer or location"
                   leftSection={<IconSearch size={15} />} w={290} aria-label="Search purchases" />
      </FilterBar>
      <DataTable label="Purchases" data={q.data?.rows ?? []} columns={columns} getRowId={(p) => String(p.id)} loading={q.isLoading}
                 emptyMessage={search ? 'No purchases match.' : 'No purchases of this commodity yet.'}
                 footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `Rows ${total ? page * 100 + 1 : 0}–${to} of ${total.toLocaleString('en-GB')}`}
                 footerRight={
                   <Group gap={4}>
                     <Button size="compact-xs" variant="subtle" disabled={page === 0} onClick={() => setPage(page - 1)}>‹ Previous</Button>
                     <Button size="compact-xs" variant="subtle" disabled={to >= total} onClick={() => setPage(page + 1)}>Next ›</Button>
                   </Group>
                 } />
    </>
  );
}

const contractCol = createColumnHelper<ContractLink>();

function Contracts({ id }: { id: number }) {
  const q = useContracts(id);
  const links = useLinks();
  const columns = useMemo(() => [
    contractCol.accessor((c) => c.number ?? `Contract ${c.contractId}`, {
      id: 'number', header: 'Contract', meta: { width: '16%', mono: true },
      cell: (c) => <b><AppLink base={links.contracts} id={c.row.original.contractId}>{c.getValue()}</AppLink></b>,
    }),
    contractCol.accessor((c) => humanize(c.contractType), { id: 'type', header: 'Contract type', meta: { width: '17%' } }),
    contractCol.accessor((c) => c.contractor ?? '–', {
      id: 'contractor', header: 'Contractor', meta: { width: '20%' },
      cell: (c) => <AppLink base={links.organizations} id={c.row.original.contractorId}>{c.getValue()}</AppLink>,
    }),
    contractCol.accessor((c) => c.client ?? '–', {
      id: 'client', header: 'Client', meta: { width: '20%' },
      cell: (c) => <AppLink base={links.organizations} id={c.row.original.clientId}>{c.getValue()}</AppLink>,
    }),
    contractCol.accessor('price', { header: 'Price (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    contractCol.accessor((c) => humanize(c.status), { id: 'status', header: 'Status', meta: { width: '12%' } }),
  ], [links.contracts, links.organizations]);
  return (
    <DataTable label="Contracts" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(c) => String(c.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} contracts`}
               emptyMessage="No contracts you can see include this commodity." />
  );
}

const schemeCol = createColumnHelper<SchemeLink>();

function Schemes({ id }: { id: number }) {
  const q = useSchemes(id);
  const links = useLinks();
  const columns = useMemo(() => [
    schemeCol.accessor((s) => s.scheme ?? `Scheme ${s.schemeId}`, {
      id: 'scheme', header: 'Scheme', meta: { width: '34%' },
      cell: (c) => <b><AppLink base={links.schemes} id={c.row.original.schemeId}>{c.getValue()}</AppLink></b>,
    }),
    schemeCol.accessor((s) => s.owner ?? '–', { id: 'owner', header: 'Owner', meta: { width: '30%' } }),
    schemeCol.accessor('price', { header: 'Purchase price (K)', meta: { width: '16%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    schemeCol.accessor('added', { header: 'Added', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [links.schemes]);
  return (
    <DataTable label="Schemes" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(s) => String(s.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} schemes`}
               emptyMessage="No schemes you can see buy this commodity." />
  );
}

import { Anchor, Button, Group, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useMemo, useState } from 'react';
import { Link, Route, Routes, useParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { ActionIcon, Button as MButton } from '@mantine/core';
import { IconPencil } from '@tabler/icons-react';
import { FormDialog } from '@/components/FormDialog';
import { FilterBar, Page } from '@/components/Page';
import { DetailList, Figure, RecordHeader, RecordTabs } from '@/components/Record';
import { formatDate, formatDateTime, formatMoney, formatMoneyShort, humanize } from '@/lib/format';
import {
  useContracts, useDistributors, useInput, useSales, useSchemes, useStock,
  type ContractLink, type Distributor, type InputRecord, type Sale, type SchemeLink, type StockRow,
} from './api';
import { ActiveChip, AppLink, priceRange, quantity, unitLabel, useBase, useLinks } from './shared';

/** One input: header, then its views. */
export function RecordPage() {
  const base = useBase();
  const id = Number(useParams().id);
  const r = useInput(Number.isFinite(id) ? id : undefined);
  const d = r.data;
  const i = d?.input;
  const links = useLinks();

  if (r.isError) {
    return <Page><Text c="dimmed">{(r.error as Error).message}. <Anchor component={Link} to={`${base}/list`}>Back to the list</Anchor></Text></Page>;
  }

  const tabs = [
    { path: '', label: 'Details' },
    { path: 'distributors', label: 'Distributors' },
    { path: 'stock', label: 'Stock' },
    { path: 'sales', label: 'Sales' },
    { path: 'contracts', label: 'Contracts' },
    { path: 'schemes', label: 'Schemes' },
  ];

  return (
    <Page>
      <RecordHeader
        backTo={`${base}/list`} backLabel="Inputs"
        title={i?.name ?? 'Loading…'}
        status={i && <ActiveChip active={i.active} />}
        actions={i && <FormDialog mode="edit" title={`Edit ${i.name}`} path={`/inputs/${id}`}
                                  fields={[{ name: 'inputName', label: 'Name', required: true }, { name: 'inputDescription', label: 'Description', kind: 'textarea' },
                                           { name: 'inputType', label: 'Type', kind: 'select', options: 'inputTypes', required: true },
                                           { name: 'unitPrice', label: "Supplier's price", kind: 'money' },
                                           { name: 'uom', label: 'Unit', kind: 'select', options: [{ value: 'UNIT', label: 'Units' }, { value: 'WEIGHT_KG', label: 'Kilograms' }, { value: 'LITRES', label: 'Litres' }, { value: 'BAGS', label: 'Bags' }, { value: 'TONNES', label: 'Tonnes' }] },
                                           { name: 'vendorProductId', label: "Supplier's product code" }, { name: 'active', label: 'Active', kind: 'switch' }]}
                                  initial={{ inputName: i.name, inputDescription: i.description ?? '', inputType: i.typeId ? String(i.typeId) : '', unitPrice: i.unitPrice ?? '',
                                             uom: i.uom ?? '', vendorProductId: d?.vendorProductId ?? '', active: i.active }} />}
        facts={i && <>{i.type ?? 'No type'} · supplied by <AppLink base={links.organizations} id={i.supplierId}>{i.supplier ?? '–'}</AppLink> · since {formatDate(i.created)}</>}
        figures={<>
          <Figure label="Distributors" value={d ? String(d.figures.distributors) : '…'} />
          <Figure label="Stock" value={d ? quantity(d.figures.stock) : '…'} mono />
          <Figure label="Sold" value={d ? formatMoneyShort(d.figures.valueSold) : '…'} mono />
          <Figure label="Beneficiaries buying" value={d ? d.figures.farmers.toLocaleString('en-GB') : '…'} />
          <Figure label="Last sale" value={d ? formatDate(d.figures.lastSale) : '…'} />
        </>}
      />
      <RecordTabs base={`${base}/${id}`} tabs={tabs} />

      <Routes>
        <Route index element={d ? <Details d={d} /> : null} />
        <Route path="distributors" element={<Distributors id={id} />} />
        <Route path="stock" element={<Stock id={id} uom={i?.uom} />} />
        <Route path="sales" element={<Sales id={id} uom={i?.uom} />} />
        <Route path="contracts" element={<Contracts id={id} />} />
        <Route path="schemes" element={<Schemes id={id} uom={i?.uom} />} />
      </Routes>
    </Page>
  );
}

function Details({ d }: { d: InputRecord }) {
  const i = d.input;
  return (
    <DetailList items={[
      ['Input', i.name],
      ['Description', i.description || '–'],
      ['Type', i.type ?? '–'],
      ['Supplier', i.supplier ?? '–'],
      ['Supplier price', i.unitPrice ? formatMoney(i.unitPrice) : '–', true],
      ['Unit', unitLabel(i.uom) || '–'],
      ['Supplier product code', d.vendorProductId || '–', true],
      ['Catalogue price', priceRange(i.minPrice, i.maxPrice), true],
      ['Distributors', String(d.figures.distributors)],
      ['Stock held', quantity(d.figures.stock, i.uom), true],
      ['Sales', d.figures.sales.toLocaleString('en-GB')],
      ['Quantity sold', quantity(d.figures.quantitySold, i.uom), true],
      ['Value sold', formatMoney(d.figures.valueSold), true],
      ['Retailers selling it', String(d.figures.retailers)],
      ['Contracts', String(d.figures.contracts)],
      ['Schemes', String(d.figures.schemes)],
      ['Added', formatDate(i.created)],
      ['Status', i.active ? 'Active' : 'Inactive'],
    ]} />
  );
}

const distCol = createColumnHelper<Distributor>();

function Distributors({ id }: { id: number }) {
  const q = useDistributors(id);
  const links = useLinks();
  const columns = useMemo(() => [
    distCol.accessor((t) => t.organization ?? '–', {
      id: 'org', header: 'Distributor', meta: { width: '34%' },
      cell: (c) => <b><AppLink base={links.organizations} id={c.row.original.organizationId}>{c.getValue()}</AppLink></b>,
    }),
    distCol.accessor((t) => humanize(t.organizationType), { id: 'type', header: 'Organisation type', meta: { width: '18%' } }),
    distCol.accessor('price', { header: 'Catalogue price (K)', meta: { width: '16%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    distCol.accessor('stock', { header: 'Stock held', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => quantity(c.getValue()) }),
    distCol.accessor('listed', { header: 'Listed', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    distCol.display({
      id: 'edit', header: '', meta: { width: '5%' },
      cell: (c) => <FormDialog mode="edit" title={`Listing: ${c.row.original.organization ?? ''}`} path={`/inputs/catalog/${c.row.original.id}`}
                               fields={[{ name: 'catalogPrice', label: 'Catalogue price', kind: 'money', required: true }, { name: 'active', label: 'Listed (active)', kind: 'switch' }]}
                               initial={{ catalogPrice: c.row.original.price ?? '', active: c.row.original.active }}
                               trigger={(open) => <ActionIcon variant="subtle" color="gray" size="sm" onClick={(e) => { e.stopPropagation(); open(); }} aria-label="Change listing"><IconPencil size={14} /></ActionIcon>} />,
    }),
  ], [links.organizations]);
  return (
    <>
    <FilterBar>
      <FormDialog mode="create" title="List for a distributor" path={`/inputs/${id}/distributors`} submitLabel="List"
                  fields={[{ name: 'organizationId', label: 'Distributor', kind: 'select', options: 'organizations', required: true },
                           { name: 'price', label: 'Catalogue price', kind: 'money', required: true }]}
                  trigger={(open) => <MButton size="compact-sm" variant="light" color="navy.8" onClick={open}>List for a distributor</MButton>} />
    </FilterBar>
    <DataTable label="Distributors" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(t) => String(t.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} distributors · stock is held at the distributor's own locations`}
               emptyMessage="No distributor lists this input in the catalogue." />
    </>
  );
}

const stockCol = createColumnHelper<StockRow>();

function Stock({ id, uom }: { id: number; uom?: string }) {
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
    stockCol.accessor('quantity', { header: 'Quantity', meta: { width: '14%', align: 'right', mono: true, nowrap: true }, cell: (c) => quantity(c.getValue(), uom) }),
    stockCol.accessor('updated', { header: 'Last change', meta: { width: '14%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [links.locations, links.organizations, uom]);
  return (
    <DataTable label="Stock by location" data={q.data ?? []} columns={columns} getRowId={(s) => String(s.locationId)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} locations · ${quantity(total, uom)} in total`}
               emptyMessage="No stock of this input is recorded at any location." />
  );
}

const saleCol = createColumnHelper<Sale>();

function Sales({ id, uom }: { id: number; uom?: string }) {
  const [typed, setTyped] = useState('');
  const [search] = useDebouncedValue(typed, 350);
  const [page, setPage] = useState(0);
  const q = useSales(id, search, page * 100);
  const links = useLinks();
  const columns = useMemo(() => [
    saleCol.accessor('time', { header: 'Date', meta: { width: '11%', nowrap: true }, cell: (c) => <span title={formatDateTime(c.getValue())}>{formatDate(c.getValue())}</span> }),
    saleCol.accessor('transactionId', { header: 'Sale', meta: { width: '9%', mono: true } }),
    saleCol.accessor((p) => p.farmer || '–', {
      id: 'farmer', header: 'Beneficiary', meta: { width: '19%' },
      cell: (c) => <AppLink base={links.farmers} id={c.row.original.farmerId}>{c.getValue()}</AppLink>,
    }),
    saleCol.accessor((p) => p.retailer ?? '–', {
      id: 'retailer', header: 'Retailer · outlet', meta: { width: '27%' },
      cell: (c) => (
        <div>
          <AppLink base={links.organizations} id={c.row.original.retailerId}>{c.getValue()}</AppLink>
          {c.row.original.location && (
            <div style={{ fontSize: 11.5, color: '#5B6770' }}>
              <AppLink base={links.locations} id={c.row.original.locationId}>{c.row.original.location}</AppLink>
            </div>
          )}
        </div>
      ),
    }),
    saleCol.accessor((p) => quantity(p.quantity, uom), { id: 'qty', header: 'Quantity', meta: { width: '10%', align: 'right', mono: true, nowrap: true } }),
    saleCol.accessor('value', { header: 'Value (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    saleCol.accessor((p) => humanize(p.status), { id: 'status', header: 'Status', meta: { width: '13%' } }),
  ], [links.farmers, links.organizations, links.locations, uom]);
  const total = q.data?.total ?? 0;
  const to = Math.min(total, (page + 1) * 100);
  return (
    <>
      <FilterBar>
        <TextInput value={typed} onChange={(e) => { setTyped(e.currentTarget.value); setPage(0); }} placeholder="Beneficiary, retailer, outlet or sale number"
                   leftSection={<IconSearch size={15} />} w={300} aria-label="Search sales" />
      </FilterBar>
      <DataTable label="Sales" data={q.data?.rows ?? []} columns={columns} getRowId={(p) => String(p.id)} loading={q.isLoading}
                 emptyMessage={search ? 'No sales match.' : 'No sales of this input yet.'}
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
      id: 'number', header: 'Contract', meta: { width: '16%', mono: true, nowrap: true },
      cell: (c) => <b><AppLink base={links.contracts} id={c.row.original.contractId}>{c.getValue()}</AppLink></b>,
    }),
    contractCol.accessor((c) => humanize(c.contractType), { id: 'type', header: 'Contract type', meta: { width: '17%' } }),
    contractCol.accessor((c) => c.contractor ?? '–', {
      id: 'contractor', header: 'Contractor', meta: { width: '21%' },
      cell: (c) => <AppLink base={links.organizations} id={c.row.original.contractorId}>{c.getValue()}</AppLink>,
    }),
    contractCol.accessor((c) => c.client ?? '–', {
      id: 'client', header: 'Client', meta: { width: '21%' },
      cell: (c) => <AppLink base={links.organizations} id={c.row.original.clientId}>{c.getValue()}</AppLink>,
    }),
    contractCol.accessor('price', { header: 'Price (K)', meta: { width: '11%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    contractCol.accessor((c) => humanize(c.status), { id: 'status', header: 'Status', meta: { width: '12%' } }),
  ], [links.contracts, links.organizations]);
  return (
    <DataTable label="Contracts" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(c) => String(c.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} contracts`}
               emptyMessage="No contracts you can see include this input." />
  );
}

const schemeCol = createColumnHelper<SchemeLink>();

function Schemes({ id, uom }: { id: number; uom?: string }) {
  const q = useSchemes(id);
  const links = useLinks();
  const columns = useMemo(() => [
    schemeCol.accessor((s) => s.scheme ?? `Scheme ${s.schemeId}`, {
      id: 'scheme', header: 'Scheme', meta: { width: '30%' },
      cell: (c) => <b><AppLink base={links.schemes} id={c.row.original.schemeId}>{c.getValue()}</AppLink></b>,
    }),
    schemeCol.accessor((s) => s.owner ?? '–', { id: 'owner', header: 'Owner', meta: { width: '26%' } }),
    schemeCol.accessor((s) => quantity(s.allocation, uom), { id: 'alloc', header: 'Allocation per beneficiary', meta: { width: '16%', align: 'right', mono: true, nowrap: true } }),
    schemeCol.accessor('cost', { header: 'Scheme cost (K)', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    schemeCol.accessor('added', { header: 'Added', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], [links.schemes, uom]);
  return (
    <DataTable label="Schemes" isActive={(r) => r.active} data={q.data ?? []} columns={columns} getRowId={(s) => String(s.id)} loading={q.isLoading}
               footer={q.isError ? `Could not load: ${(q.error as Error).message}` : `${q.data?.length ?? 0} schemes`}
               emptyMessage="No schemes you can see include this input." />
  );
}

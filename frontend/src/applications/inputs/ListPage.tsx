import { Button, Group, Paper, Select, SegmentedControl, Stack, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useEffect, useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { FormDialog } from '@/components/FormDialog';
import { useNavigate } from 'react-router-dom';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { Figure } from '@/components/Record';
import { formatDate, formatMoney, formatMoneyShort } from '@/lib/format';
import { useInput, useInputList, useOptions, type InputRow } from './api';
import { ActiveChip, AppViews, priceRange, quantity, useBase } from './shared';

const PAGE_SIZE = 100;
const col = createColumnHelper<InputRow>();

const TRADING = [
  { value: 'sold', label: 'Sold to beneficiaries' },
  { value: 'listed', label: 'Listed by a distributor' },
  { value: 'unused', label: 'Not traded yet' },
];
const SORTS = [
  { value: 'name', label: 'Name' },
  { value: 'sold', label: 'Value sold' },
  { value: 'distributors', label: 'Most distributors' },
  { value: 'recent', label: 'Latest sale' },
];

/** Inputs › List. Search, filters, sort, page and the selected input are in the address. */
export function ListPage() {
  const navigate = useNavigate();
  const listBase = useBase();
  const [params, setParams] = useSearchParams();
  const search = params.get('q') ?? '';
  const type = params.get('type') ?? '';
  const supplier = params.get('supplier') ?? '';
  const trading = params.get('trading') ?? '';
  const sort = params.get('sort') ?? 'name';
  const status = params.get('status') ?? 'all';
  const page = Math.max(0, Number(params.get('page') ?? 0));
  const selected = params.get('selected') ? Number(params.get('selected')) : undefined;

  const [typed, setTyped] = useState(search);
  const [debounced] = useDebouncedValue(typed, 300);
  useEffect(() => {
    if (debounced !== search) update({ q: debounced || null, page: null });
  }, [debounced]); // eslint-disable-line react-hooks/exhaustive-deps

  function update(changes: Record<string, string | null>) {
    const next = new URLSearchParams(params);
    for (const [k, v] of Object.entries(changes)) {
      if (v === null || v === '') next.delete(k);
      else next.set(k, v);
    }
    setParams(next, { replace: true });
  }

  const list = useInputList({
    search: search || undefined, type: type || undefined, supplier: supplier || undefined, trading: trading || undefined, sort,
    status: status === 'all' ? undefined : status, offset: page * PAGE_SIZE, limit: PAGE_SIZE,
  });
  const options = useOptions();

  const columns = useMemo(() => [
    col.accessor('name', {
      header: 'Input · type · supplier', meta: { width: '33%' },
      cell: (c) => {
        const sub = [c.row.original.type, c.row.original.supplier].filter(Boolean).join(' · ');
        return <div style={{ minWidth: 0 }}><b>{c.getValue()}</b>{sub
          ? <div title={sub} style={{ fontSize: 11.5, color: '#5B6770', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{sub}</div> : null}</div>;
      },
    }),
    col.accessor((r) => (r.minPrice ? priceRange(r.minPrice, r.maxPrice) : r.unitPrice ? formatMoney(r.unitPrice) : '–'),
      { id: 'price', header: 'Price', meta: { width: '14%', align: 'right', mono: true, nowrap: true } }),
    col.accessor('stock', { header: 'Stock', meta: { width: '8%', align: 'right', mono: true }, cell: (c) => quantity(c.getValue()) }),
    col.accessor('sales', { header: 'Sales', meta: { width: '8%', align: 'right' }, cell: (c) => c.getValue().toLocaleString('en-GB') }),
    col.accessor('valueSold', { header: 'Sold (K)', meta: { width: '14%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    col.accessor('lastSale', { header: 'Last sale', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  const narrowColumns = useMemo(() => columns.filter((c) => !['price', 'stock'].includes(c.id ?? '')), [columns]);

  const total = list.data?.total ?? 0;
  const from = total === 0 ? 0 : page * PAGE_SIZE + 1;
  const to = Math.min(total, (page + 1) * PAGE_SIZE);
  const filtered = !!(search || type || supplier || trading || status !== 'all');

  return (
    <Page>
      <PageHeader title="Inputs" description="Seed, fertiliser and other products: suppliers, distributors, stock held and sales to beneficiaries" beside={<AppViews />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Name, type or supplier"
                   leftSection={<IconSearch size={15} />} w={210} aria-label="Search inputs"
                   rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any type" value={type || null} clearable searchable w={160} aria-label="Type of input"
                data={(options.data?.types ?? []).map((o) => ({ value: String(o.id), label: o.name }))}
                onChange={(v) => update({ type: v, page: null })} />
        <Select placeholder="Any supplier" value={supplier || null} clearable searchable w={190} aria-label="Supplier"
                data={(options.data?.suppliers ?? []).map((o) => ({ value: String(o.id), label: o.name }))}
                onChange={(v) => update({ supplier: v, page: null })} />
        <Select placeholder="Any trading" value={trading || null} clearable w={180} aria-label="Trading" data={TRADING}
                onChange={(v) => update({ trading: v, page: null })} />
        <Select value={sort} w={160} aria-label="Sort by" data={SORTS} allowDeselect={false}
                leftSection={<Text fz={11} c="dimmed" pl={4}>Sort</Text>} leftSectionWidth={38}
                onChange={(v) => update({ sort: v === 'name' ? null : v, page: null })} />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
        <div style={{ marginLeft: 'auto' }}>
          <FormDialog mode="create" title="Add an input" path="/inputs" submitLabel="Add input" initial={{ uom: 'UNIT' }}
                      fields={[{ name: 'name', label: 'Name', required: true }, { name: 'description', label: 'Description', kind: 'textarea' },
                               { name: 'typeId', label: 'Type', kind: 'select', options: 'inputTypes', required: true },
                               { name: 'supplierId', label: 'Supplier', kind: 'select', options: 'organizations', required: true },
                               { name: 'unitPrice', label: "Supplier's price", kind: 'money' },
                               { name: 'uom', label: 'Unit', kind: 'select', options: [{ value: 'UNIT', label: 'Units' }, { value: 'WEIGHT_KG', label: 'Kilograms' }, { value: 'LITRES', label: 'Litres' }, { value: 'BAGS', label: 'Bags' }, { value: 'TONNES', label: 'Tonnes' }] },
                               { name: 'vendorProductId', label: "Supplier's product code" }]}
                      onSaved={(r) => navigate(`${listBase}/${(r as { id: number }).id}`)}
                      trigger={(open) => <Button size="compact-sm" color="navy.8" onClick={open}>Add input</Button>} />
        </div>
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="Inputs" isActive={(r) => r.active} data={list.data?.rows ?? []} columns={selected !== undefined ? narrowColumns : columns}
                   getRowId={(r) => String(r.id)} loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined}
                   onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage={filtered ? 'No inputs match these filters.' : 'No inputs yet.'}
                   footer={list.isError ? `Could not load: ${(list.error as Error).message}` : `Rows ${from}–${to} of ${total}`}
                   footerRight={
                     <Group gap={4}>
                       <Button size="compact-xs" variant="subtle" disabled={page === 0} onClick={() => update({ page: page > 1 ? String(page - 1) : null })}>‹ Previous</Button>
                       <Button size="compact-xs" variant="subtle" disabled={to >= total} onClick={() => update({ page: String(page + 1) })}>Next ›</Button>
                     </Group>
                   } />
        {selected !== undefined && <QuickView id={selected} onClose={() => update({ selected: null })} />}
      </div>
    </Page>
  );
}

function QuickView({ id, onClose }: { id: number; onClose: () => void }) {
  const base = useBase();
  const r = useInput(id);
  const d = r.data;
  const i = d?.input;
  return (
    <Paper withBorder p="md" w={320} style={{ flex: '0 0 320px', overflowY: 'auto' }} aria-label="Quick view">
      {r.isLoading && <Text c="dimmed">Loading…</Text>}
      {r.isError && <Text c="red">{(r.error as Error).message}</Text>}
      {d && i && (
        <Stack gap="sm">
          <Group justify="space-between" align="flex-start" wrap="nowrap">
            <div style={{ minWidth: 0 }}>
              <Text fw={700} fz={16}>{i.name}</Text>
              <Text fz={12} c="dimmed">{[i.type, i.supplier].filter(Boolean).join(' · ')}</Text>
            </div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <Group gap={6}><ActiveChip active={i.active} /></Group>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            <Figure label="Distributors" value={String(d.figures.distributors)} />
            <Figure label="Stock" value={quantity(d.figures.stock)} mono />
            <Figure label="Sold" value={formatMoneyShort(d.figures.valueSold)} mono />
            <Figure label="Beneficiaries" value={d.figures.farmers.toLocaleString('en-GB')} />
          </div>
          <Text fz={13}><Text span c="dimmed">Supplier price </Text>{i.unitPrice ? formatMoney(i.unitPrice) : '–'}</Text>
          <Text fz={13}><Text span c="dimmed">Catalogue price </Text>{priceRange(i.minPrice, i.maxPrice)}</Text>
          <Text fz={13}><Text span c="dimmed">Last sale </Text>{formatDate(d.figures.lastSale)}</Text>
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}

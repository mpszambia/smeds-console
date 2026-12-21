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
import { useCommodity, useCommodityList, type CommodityRow } from './api';
import { ActiveChip, AppViews, priceRange, quantity, useBase } from './shared';

const PAGE_SIZE = 100;
const col = createColumnHelper<CommodityRow>();

const TRADING = [
  { value: 'bought', label: 'Bought from beneficiaries' },
  { value: 'listed', label: 'Listed by a trader' },
  { value: 'unused', label: 'Not traded yet' },
];
const SORTS = [
  { value: 'name', label: 'Name' },
  { value: 'bought', label: 'Value bought' },
  { value: 'traders', label: 'Most traders' },
  { value: 'recent', label: 'Latest purchase' },
];

/** Commodities › List. Search, filters, sort, page and the selected commodity are in the address. */
export function ListPage() {
  const navigate = useNavigate();
  const listBase = useBase();
  const [params, setParams] = useSearchParams();
  const search = params.get('q') ?? '';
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

  const list = useCommodityList({
    search: search || undefined, trading: trading || undefined, sort,
    status: status === 'all' ? undefined : status, offset: page * PAGE_SIZE, limit: PAGE_SIZE,
  });

  const columns = useMemo(() => [
    col.accessor('name', {
      header: 'Commodity', meta: { width: '27%' },
      cell: (c) => {
        const desc = c.row.original.description;
        return <div style={{ minWidth: 0 }}><b>{c.getValue()}</b>{desc && desc !== c.getValue()
          ? <div title={desc} style={{ fontSize: 11.5, color: '#5B6770', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{desc}</div> : null}</div>;
      },
    }),
    col.accessor('traders', { header: 'Traders', meta: { width: '8%', align: 'right' } }),
    col.accessor((r) => priceRange(r.minPrice, r.maxPrice), { id: 'price', header: 'Catalogue price', meta: { width: '17%', align: 'right', mono: true, nowrap: true } }),
    col.accessor('stock', { header: 'Stock', meta: { width: '9%', align: 'right', mono: true }, cell: (c) => quantity(c.getValue()) }),
    col.accessor('purchases', { header: 'Purchases', meta: { width: '9%', align: 'right' }, cell: (c) => c.getValue().toLocaleString('en-GB') }),
    col.accessor('valueBought', { header: 'Bought (K)', meta: { width: '13%', align: 'right', mono: true }, cell: (c) => formatMoney(c.getValue(), false) }),
    col.accessor('lastPurchase', { header: 'Last purchase', meta: { width: '13%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  const narrowColumns = useMemo(() => columns.filter((c) => !['price', 'stock'].includes(c.id ?? '')), [columns]);

  const total = list.data?.total ?? 0;
  const from = total === 0 ? 0 : page * PAGE_SIZE + 1;
  const to = Math.min(total, (page + 1) * PAGE_SIZE);
  const filtered = !!(search || trading || status !== 'all');

  return (
    <Page>
      <PageHeader title="Commodities" description="Produce traded on the platform: who lists it, stock held and what is bought from beneficiaries" beside={<AppViews />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Name or description"
                   leftSection={<IconSearch size={15} />} w={230} aria-label="Search commodities"
                   rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any trading" value={trading || null} clearable w={190} aria-label="Trading" data={TRADING}
                onChange={(v) => update({ trading: v, page: null })} />
        <Select value={sort} w={160} aria-label="Sort by" data={SORTS} allowDeselect={false}
                leftSection={<Text fz={11} c="dimmed" pl={4}>Sort</Text>} leftSectionWidth={38}
                onChange={(v) => update({ sort: v === 'name' ? null : v, page: null })} />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
        <div style={{ marginLeft: 'auto' }}>
          <FormDialog mode="create" title="Add a commodity" path="/commodities" submitLabel="Add commodity"
                      fields={[{ name: 'name', label: 'Name', required: true }, { name: 'code', label: 'Code', required: true, description: 'Short code, e.g. MZE for White Maize' }, { name: 'description', label: 'Description', kind: 'textarea' }]}
                      onSaved={(r) => navigate(`${listBase}/${(r as { id: number }).id}`)}
                      trigger={(open) => <Button size="compact-sm" color="navy.8" onClick={open}>Add commodity</Button>} />
        </div>
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="Commodities" isActive={(r) => r.active} data={list.data?.rows ?? []} columns={selected !== undefined ? narrowColumns : columns}
                   getRowId={(r) => String(r.id)} loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined}
                   onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage={filtered ? 'No commodities match these filters.' : 'No commodities yet.'}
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
  const r = useCommodity(id);
  const d = r.data;
  return (
    <Paper withBorder p="md" w={320} style={{ flex: '0 0 320px', overflowY: 'auto' }} aria-label="Quick view">
      {r.isLoading && <Text c="dimmed">Loading…</Text>}
      {r.isError && <Text c="red">{(r.error as Error).message}</Text>}
      {d && (
        <Stack gap="sm">
          <Group justify="space-between" align="flex-start" wrap="nowrap">
            <div style={{ minWidth: 0 }}>
              <Text fw={700} fz={16}>{d.name}</Text>
              {d.description && d.description !== d.name && <Text fz={12} c="dimmed">{d.description}</Text>}
            </div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <Group gap={6}><ActiveChip active={d.active} /></Group>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            <Figure label="Traders" value={String(d.figures.traders)} />
            <Figure label="Stock" value={quantity(d.figures.stock)} mono />
            <Figure label="Produce bought" value={formatMoneyShort(d.figures.valueBought)} mono />
            <Figure label="Beneficiaries selling" value={d.figures.farmers.toLocaleString('en-GB')} />
          </div>
          <Text fz={13}><Text span c="dimmed">Catalogue price </Text>{priceRange(d.minPrice, d.maxPrice)}</Text>
          <Text fz={13}><Text span c="dimmed">Quantity bought </Text>{quantity(d.figures.quantityBought, d.figures.uom)}</Text>
          <Text fz={13}><Text span c="dimmed">Last purchase </Text>{formatDate(d.figures.lastPurchase)}</Text>
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}

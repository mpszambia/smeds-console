import { Button, TextInput } from '@mantine/core';
import { IconSearch } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useState } from 'react';
import { DataTable } from '@/components/DataTable';
import { FigureTile } from '@/components/FigureTile';
import { FilterBar, Page, PageHeader, ViewSwitch } from '@/components/Page';
import { StatusChip, type StatusTone } from '@/components/StatusChip';
import { formatMoney } from '@/lib/format';
import { BRAND_GRADIENT } from '@/theme/theme';

/** Step 0.2 check: the shared components with sample data (address /app/_preview). Not linked from the menu. */
interface Row { id: string; name: string; code: string; district: string; contact: string; products: number; balance: number; status: string }

const TONE: Record<string, StatusTone> = { Active: 'good', Pending: 'pending', Inactive: 'neutral' };
const SAMPLE: Row[] = Array.from({ length: 40 }, (_, i) => ({
  id: String(400 + i),
  name: ['Chongwe Agro Supplies', 'Kabwe Inputs Depot', 'Mazabuka Agro Hub', 'Mkushi Grain and Input', 'Chipata Agro Point'][i % 5] + (i >= 5 ? ` ${Math.floor(i / 5) + 1}` : ''),
  code: `SR-0${400 + i}`,
  district: ['Chongwe', 'Kabwe', 'Mazabuka', 'Mkushi', 'Chipata'][i % 5],
  contact: ['Mary Banda', 'Grace Mwale', 'Esther Chanda', 'Ruth Sakala', 'Moses Tembo'][i % 5],
  products: (i * 7) % 23,
  balance: ((i * 9137) % 104000) + 0.5,
  status: ['Active', 'Active', 'Pending', 'Active', 'Inactive'][i % 5],
}));

const col = createColumnHelper<Row>();
const columns = [
  col.accessor('name', { header: 'SME retailer', meta: { width: '30%' },
    cell: (c) => <div><div style={{ fontWeight: 600 }}>{c.getValue()}</div><div style={{ fontSize: 12, color: '#5B6770', fontFamily: 'var(--mantine-font-family-monospace)' }}>{c.row.original.code}</div></div> }),
  col.accessor('district', { header: 'District', meta: { width: '13%' } }),
  col.accessor('contact', { header: 'Point of contact', meta: { width: '18%' } }),
  col.accessor('products', { header: 'Products', meta: { align: 'right', width: '9%' } }),
  col.accessor('balance', { header: 'Transaction account (K)', meta: { align: 'right', mono: true, width: '18%' }, cell: (c) => formatMoney(c.getValue(), false) }),
  col.accessor('status', { header: 'Status', meta: { width: '12%' }, cell: (c) => <StatusChip label={c.getValue()} tone={TONE[c.getValue()] ?? 'neutral'} /> }),
];

export function ComponentsPreview() {
  const [selected, setSelected] = useState<string>();
  return (
    <Page>
      <PageHeader
        title="Component preview"
        description="Shared components with sample data"
        beside={<ViewSwitch label="Preview views" views={[{ label: 'Dashboard', to: '/_preview/dashboard' }, { label: 'List', to: '/_preview' }]} />}
        actions={<><Button variant="default" size="xs" h={32}>Export</Button><Button size="xs" h={32} style={{ background: BRAND_GRADIENT }}>+ Register SME retailer</Button></>}
      />
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, minmax(0, 1fr))', gap: 12, flex: '0 0 auto' }}>
        <FigureTile label="Registered" value="214" note="sample" />
        <FigureTile label="Active" value="187" note="sample" />
        <FigureTile label="Waiting for approval" value="19" note="sample" />
        <FigureTile label="Transaction accounts" value="K2.41 m" note="sample" mono />
      </div>
      <FilterBar>
        <TextInput placeholder="Name, code or contact" leftSection={<IconSearch size={15} />} w={280} size="sm" aria-label="Search" />
        <Button variant="default" size="xs" h={32}>District: All</Button>
      </FilterBar>
      <DataTable label="Sample list" data={SAMPLE} columns={columns} getRowId={(r) => r.id}
                 onRowClick={(r) => setSelected(r.id)} selectedId={selected}
                 footer={`${SAMPLE.length} sample rows · the table scrolls, the page stays still`} />
    </Page>
  );
}

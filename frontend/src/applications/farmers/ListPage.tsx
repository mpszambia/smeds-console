import { Button, Group, Paper, Select, SegmentedControl, Stack, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useEffect, useMemo, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { FormDialog, type Field } from '@/components/FormDialog';
import { DataTable } from '@/components/DataTable';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { Figure, mono } from '@/components/Record';
import { formatDate, formatMoneyShort } from '@/lib/format';
import { useFarmer, useFarmerList, useOptions, type FarmerRow } from './api';
import { ActiveChip, AppViews, genderLabel, useBase } from './shared';

const PAGE_SIZE = 100;
const col = createColumnHelper<FarmerRow>();

/** Farmers › List. Search, filters, page and the selected farmer are in the address. */
export function ListPage() {
  const [params, setParams] = useSearchParams();
  const navigate = useNavigate();
  const base = useBase();
  const search = params.get('q') ?? '';
  const district = params.get('district') ?? '';
  const gender = params.get('gender') ?? '';
  const status = params.get('status') ?? 'all';
  const verified = params.get('verified') ?? 'all';
  const page = Math.max(0, Number(params.get('page') ?? 0));
  const selected = params.get('selected') ? Number(params.get('selected')) : undefined;

  const [typed, setTyped] = useState(search);
  const [debounced] = useDebouncedValue(typed, 350);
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

  const list = useFarmerList({
    search: search || undefined,
    district: district || undefined,
    gender: gender || undefined,
    status: status === 'all' ? undefined : status,
    verified: verified === 'all' ? undefined : verified,
    offset: page * PAGE_SIZE,
    limit: PAGE_SIZE,
  });
  const options = useOptions();

  const columns = useMemo(() => [
    col.accessor('name', {
      header: 'Beneficiary', meta: { width: '24%' },
      cell: (c) => <div><b>{c.getValue() || `Beneficiary ${c.row.original.id}`}</b>{!c.row.original.verified && <Text span fz={11} c="orange.8" fw={600}> · Pre-registered</Text>}<div style={{ ...mono, fontSize: 11.5, color: '#5B6770' }}>{c.row.original.nrc ?? ''}</div></div>,
    }),
    col.accessor('gender', { header: 'Gender', meta: { width: '9%' }, cell: (c) => genderLabel(c.getValue()) }),
    col.accessor((r) => r.district ?? r.town ?? '–', { id: 'district', header: 'District', meta: { width: '13%' } }),
    col.accessor((r) => r.organization ?? r.registeredAt ?? '–', { id: 'org', header: 'Member organisation', meta: { width: '22%' } }),
    col.accessor((r) => r.phone ?? '–', { id: 'phone', header: 'Mobile', meta: { width: '12%', mono: true, nowrap: true } }),
    col.accessor('registered', { header: 'Registered', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  // With the quick view open, drop the columns it repeats.
  const narrowColumns = useMemo(() => columns.filter((c) => c.id !== 'org' && c.id !== 'phone'), [columns]);

  const total = list.data?.total ?? 0;
  const from = total === 0 ? 0 : page * PAGE_SIZE + 1;
  const to = Math.min(total, (page + 1) * PAGE_SIZE);
  const filtered = !!(search || district || gender || status !== 'all' || verified !== 'all');

  return (
    <Page>
      <PageHeader title="Beneficiaries" description="Beneficiaries registered on SMEDS" beside={<AppViews />}
                  actions={<><Button component={Link} to={`${base}/import`} size="compact-sm" variant="default">Import from Excel</Button><FormDialog mode="create" title="Register a beneficiary" path="/farmers" fields={REGISTER_FIELDS} submitLabel="Register"
                                       initial={{ gender: '' }} onSaved={(r) => navigate(`${base}/${(r as { id: number }).id}`)}
                                       trigger={(open) => <Button size="compact-sm" color="navy.8" onClick={open}>Register beneficiary</Button>} /></>} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Name, NRC or mobile number"
                   leftSection={<IconSearch size={15} />} w={280} aria-label="Search beneficiaries"
                   rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="All districts" data={options.data?.districts ?? []} value={district || null} searchable clearable w={180}
                onChange={(v) => update({ district: v, page: null })} aria-label="District" />
        <Select placeholder="Any gender" value={gender || null} clearable w={130}
                data={(options.data?.genders ?? []).map((g) => ({ value: g, label: genderLabel(g) }))}
                onChange={(v) => update({ gender: v, page: null })} aria-label="Gender" />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
        <SegmentedControl size="xs" value={verified} onChange={(v) => update({ verified: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'Any', value: 'all' }, { label: 'Verified', value: 'yes' }, { label: 'Pre-registered', value: 'no' }]} />
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="Beneficiaries" isActive={(r) => r.active} data={list.data?.rows ?? []} columns={selected !== undefined ? narrowColumns : columns} getRowId={(r) => String(r.id)}
                   loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined}
                   onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage={filtered ? 'No beneficiaries match these filters.' : 'No beneficiaries registered yet.'}
                   footer={list.isError ? `Could not load: ${(list.error as Error).message}`
                     : `Rows ${from.toLocaleString('en-GB')}–${to.toLocaleString('en-GB')} of ${total.toLocaleString('en-GB')}${list.isFetching && !list.isLoading ? ' · updating…' : ''}`}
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

const REGISTER_FIELDS: Field[] = [
  { name: 'firstName', label: 'First name', required: true },
  { name: 'lastName', label: 'Last name', required: true },
  { name: 'nrc', label: 'NRC', required: true, placeholder: '123456/12/1' },
  { name: 'gender', label: 'Gender', kind: 'select', required: true, options: [{ value: 'Male', label: 'Male' }, { value: 'Female', label: 'Female' }] },
  { name: 'dob', label: 'Date of birth', kind: 'date' },
  { name: 'phone', label: 'Mobile number', required: true, placeholder: '0971234567', description: 'Becomes the primary number' },
  { name: 'townId', label: 'Town', kind: 'select', options: 'towns', required: true },
  { name: 'organizationId', label: 'Member of', kind: 'select', options: 'organizations', description: 'Leave empty for your own organisation' },
  { name: 'address', label: 'Address' },
  { name: 'email', label: 'Email' },
];

function QuickView({ id, onClose }: { id: number; onClose: () => void }) {
  const base = useBase();
  const r = useFarmer(id);
  const d = r.data;
  const phone = d?.phones.find((p) => p.active) ?? d?.phones[0];
  const org = d?.organizations.find((o) => o.active) ?? d?.organizations[0];
  return (
    <Paper withBorder p="md" w={320} style={{ flex: '0 0 320px', overflowY: 'auto' }} aria-label="Quick view">
      {r.isLoading && <Text c="dimmed">Loading…</Text>}
      {r.isError && <Text c="red">{(r.error as Error).message}</Text>}
      {d && (
        <Stack gap="sm">
          <Group justify="space-between" align="flex-start" wrap="nowrap">
            <div style={{ minWidth: 0 }}>
              <Text fw={700} fz={16}>{d.name || `Beneficiary ${d.id}`}</Text>
              <Text fz={12} c="dimmed" style={mono}>{[d.nrc, d.district ?? d.town].filter(Boolean).join(' · ')}</Text>
            </div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <div><ActiveChip active={d.active} /></div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            <Figure label="Schemes" value={String(d.figures.schemes)} />
            <Figure label="Cards" value={String(d.figures.cards)} />
            <Figure label="Inputs bought" value={formatMoneyShort(d.figures.purchasesValue)} mono />
            <Figure label="Produce sold" value={formatMoneyShort(d.figures.salesValue)} mono />
          </div>
          <Text fz={13}><Text span c="dimmed">Mobile </Text><span style={mono}>{phone?.number ?? '–'}</span></Text>
          <Text fz={13}><Text span c="dimmed">Member of </Text>{org?.name ?? d.registeredAt ?? '–'}</Text>
          <Text fz={13}><Text span c="dimmed">Last purchase </Text>{formatDate(d.figures.lastPurchase)}</Text>
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}
